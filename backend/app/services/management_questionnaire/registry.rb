# frozen_string_literal: true

require "digest"

module ManagementQuestionnaire
  # The apps, data sources and AI apps this respondent named, so B14, B15, B17
  # and B24 can offer them back as choices (implementation guide §2 `source`).
  #
  # Built only from committed raw input — selected options, Other text, typed
  # lists and record rows — inside the commit's transaction, so the choices are
  # there the moment the next question opens, whether or not extraction has
  # run. A model never adds or removes an entry.
  #
  # Exclusive options ("No dedicated core system", "Not sure", "No known use")
  # name nothing and are left out, as is an "Other" with no text. An entry a
  # later revision no longer names is withdrawn, not deleted, so an answer that
  # referred to it still resolves.
  class Registry
    # question => { registry, groups (choice group IDs), lists (text_list input
    # IDs), records: { input ID => name field } }
    SOURCES = {
      "B11" => { registry: "apps", groups: %w[B11.core_apps], lists: [], records: { "apps" => "name" } },
      "B12" => { registry: "apps", groups: %w[B12.finance B12.crm B12.hr],
                 lists: %w[procurement warehouse production projects industry custom],
                 records: { "apps" => "name" } },
      "B13" => { registry: "apps", groups: %w[B13.everyday], lists: [], records: { "apps" => "name" } },
      "B15" => { registry: "data_sources", groups: %w[B15.sources], lists: [],
                 records: { "data_sources" => "description" } },
      "B18" => { registry: "ai_apps", groups: %w[B18.ai], lists: [], records: { "ai_use" => "app_id" } }
    }.freeze

    def self.source_question?(question_id) = SOURCES.key?(question_id)

    def initialize(session)
      @session = session
    end

    # Rebuild this question's entries from its newly committed answer.
    def rebuild!(answer)
      source = SOURCES[answer.question_id] or return
      variant = @session.catalog.variant(answer.question_id, answer.variant)
      seen = entries_from(answer, variant, source).map do |attrs|
        entry = @session.registry_entries.find_or_initialize_by(ref_id: attrs[:ref_id])
        entry.update!(attrs.merge(status: "active"))
        entry.id
      end
      @session.registry_entries.where(source_question_id: answer.question_id, status: "active")
              .where.not(id: seen).update_all(status: "withdrawn", updated_at: Time.current)
    end

    # ref_id => registry, every entry this respondent has ever had (withdrawn
    # included, so old references still resolve).
    def refs = @session.registry_entries.pluck(:ref_id, :registry).to_h

    # The choices a question offers from earlier answers, by structured input ID.
    def choices_for(question_id, variant_name)
      variant = @session.catalog.variant(question_id, variant_name)
      variant["structured_inputs"].each_with_object({}) do |input, out|
        source = input["source"] or next
        scope = @session.registry_entries.active.where(registry: source["registry"])
        scope = scope.where(source_question_id: source["question_ids"]) if source["question_ids"].present?
        out[input["id"]] = scope.order(:source_question_id, :id).map(&:as_choice)
      end
    end

    private

    def entries_from(answer, variant, source)
      list = []
      groups = variant["choice_groups"].select { |g| source[:groups].include?(g["id"]) }
      groups.each do |group|
        group["options"].each do |option|
          next unless answer.selected_option_ids.include?(option["id"])
          next if option["exclusive"]

          if option["allows_other_text"]
            text = answer.other_text_by_option[option["id"]].to_s.squish
            list << entry(answer, source, "entered_name", text, option["id"], "other_text_by_option/#{option['id']}") if text.present?
          else
            list << entry(answer, source, "selected_option", option["label"], option["id"], "selected_option_ids")
          end
        end
      end
      values = answer.structured_input_values || {}
      source[:lists].each do |input_id|
        Array(values[input_id]).each_with_index do |name, i|
          list << entry(answer, source, "entered_name", name.to_s.squish, nil, "structured_input_values/#{input_id}/#{i}") if name.to_s.strip.present?
        end
      end
      source[:records].each do |input_id, field|
        Array(values[input_id]).each_with_index do |row, i|
          name = record_name(row, field) or next
          list << entry(answer, source, "entered_name", name, nil, "structured_input_values/#{input_id}/#{i}/#{field}")
        end
      end
      list.uniq { |e| e[:ref_id] }
    end

    # A record names an app either directly (text) or as {entered_name}. A row
    # that points at an existing entry ({ref_id}) adds nothing new.
    def record_name(row, field)
      return nil unless row.is_a?(Hash)

      value = row[field]
      name = value.is_a?(Hash) ? value["entered_name"] : value
      name.is_a?(String) && name.strip.present? ? name.squish : nil
    end

    def entry(answer, source, kind, name, option_id, path)
      # Keyed by the question too: the same name given in two answers stays two
      # entries, never merged by name (implementation guide §3.3).
      key = option_id && kind == "selected_option" ? option_id : name.downcase
      {
        registry: source[:registry], kind: kind, name: name, option_id: option_id,
        ref_id: "reg_#{Digest::SHA1.hexdigest([source[:registry], answer.question_id, kind, key].join('|'))[0, 16]}",
        source_question_id: answer.question_id, source_answer_id: answer.answer_id, source_path: path,
        scope_ids: answer.scope_ids
      }
    end
  end
end
