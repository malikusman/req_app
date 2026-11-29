# frozen_string_literal: true

module ManagementQuestionnaire
  # Server validation of one answer before it is committed (implementation guide
  # §3 "Before advancing"). Ports the reference checks (reference_checks.py
  # validate_answer) and adds what the schema can't see: status rules, required
  # record fields, the supplied country list, and references to this respondent's
  # own registry.
  #
  # Nothing is corrected or dropped silently: an invalid answer is refused with
  # every reason, and the respondent's text is never touched.
  class AnswerValidator
    MAX_RAW = 8_000
    MAX_OTHER = 500
    MAX_STRUCTURED_BYTES = 64.kilobytes
    CONTENT_STATUSES = %w[answered partial].freeze

    attr_reader :errors

    # input: status, raw_answer, selected_option_ids, other_text_by_option,
    # structured_input_values, clarification_used (string keys).
    # scope_mode: the scope visibility predicates are evaluated against.
    def initialize(catalog:, question_id:, variant:, scope_mode:, input:, registry_refs: {}, clarification_count: 0)
      @catalog = catalog
      @question = catalog.question(question_id)
      @variant = catalog.variant(question_id, variant)
      @scope_mode = scope_mode
      @input = input
      @registry_refs = registry_refs
      @clarification_count = clarification_count
      @errors = []
    end

    def valid?
      @errors = []
      check_status
      check_sizes
      check_choices
      check_other_text
      check_structured_inputs
      check_clarification
      @errors.empty?
    end

    # Whether the respondent gave anything: text, a selection or a structured value.
    def self.content?(input)
      input["raw_answer"].to_s.strip.present? || Array(input["selected_option_ids"]).any? ||
        meaningful?(input["structured_input_values"])
    end

    def self.meaningful?(value)
      case value
      when Hash then value.values.any? { |v| meaningful?(v) }
      when Array then value.any? { |v| meaningful?(v) }
      when String then value.strip.present?
      when nil then false
      else true
      end
    end

    # Labels the respondent saw for each selected option, by ID.
    def selected_labels
      options = all_options
      Array(@input["selected_option_ids"]).to_h { |id| [id, options[id]&.fetch("label")] }
    end

    private

    def status = @input["status"]
    def selected = Array(@input["selected_option_ids"])

    def all_options
      @all_options ||= @variant["choice_groups"].flat_map { |g| g["options"] }.index_by { |o| o["id"] }
    end

    # answered/partial carry content; skipped carries none; unknown and
    # not_applicable may explain themselves. A blank "answered" is refused:
    # the respondent skips instead (implementation guide §3, acceptance D01).
    def check_status
      unless Answer::STATUSES.include?(status)
        @errors << "Choose how to save this answer."
        return
      end
      content = self.class.content?(@input)
      if CONTENT_STATUSES.include?(status) && !content
        @errors << "Write an answer or choose an option, or use Skip."
      elsif status == "skipped" && content
        @errors << "A skipped question can't carry an answer. Clear it or save it instead."
      end
    end

    def check_sizes
      @errors << "That answer is too long." if @input["raw_answer"].to_s.size > MAX_RAW
      if (@input["other_text_by_option"] || {}).values.any? { |v| v.to_s.size > MAX_OTHER }
        @errors << "An Other detail is too long."
      end
      return unless (@input["structured_input_values"] || {}).to_json.bytesize > MAX_STRUCTURED_BYTES

      @errors << "The details entered are too long."
    end

    def check_choices
      unknown = selected - all_options.keys
      @errors << "Unknown option for this question: #{unknown.join(', ')}" if unknown.any?
      @errors << "An option was chosen twice." if selected.uniq.size != selected.size

      @variant["choice_groups"].each do |group|
        chosen = group["options"].select { |o| selected.include?(o["id"]) }
        next if chosen.empty?

        unless visible?(group["visibility"])
          @errors << "#{group['label']} doesn't apply here."
          next
        end
        max = group["selection_mode"] == "single" ? 1 : group["max_selections"]
        @errors << "Choose at most #{max} in #{group['label']}." if max && chosen.size > max
        if chosen.size > 1 && chosen.any? { |o| o["exclusive"] }
          exclusive = chosen.find { |o| o["exclusive"] }
          @errors << "\"#{exclusive['label']}\" can't be combined with other choices in #{group['label']}."
        end
      end
    end

    def check_other_text
      (@input["other_text_by_option"] || {}).each_key do |id|
        option = all_options[id]
        next if option && option["allows_other_text"] && selected.include?(id)

        @errors << "Extra detail was given for an option that isn't selected or doesn't take it."
      end
    end

    def check_structured_inputs
      values = @input["structured_input_values"] || {}
      unless values.is_a?(Hash)
        @errors << "The details entered couldn't be read."
        return
      end
      inputs = @variant["structured_inputs"].index_by { |f| f["id"] }
      values.each do |id, value|
        spec = inputs[id]
        unless spec
          @errors << "Unknown detail for this question: #{id}"
          next
        end
        if !visible(spec) && self.class.meaningful?(value)
          @errors << "#{spec['label']} doesn't apply here."
          next
        end
        check_value(spec, value, spec["label"], spec["source"])
      end
    end

    def visible(spec) = visible?(spec["visibility"])

    # A missing predicate is visible; {"scope_mode": X} and {"selected": option}
    # are evaluated against the answer as it stands (implementation guide §2).
    def visible?(predicate)
      return true if predicate.blank?

      (!predicate.key?("scope_mode") || predicate["scope_mode"] == @scope_mode) &&
        (!predicate.key?("selected") || selected.include?(predicate["selected"]))
    end

    def check_value(spec, value, label, source)
      return if value.nil?

      case spec["type"]
      when "country_select"
        @errors << "#{label}: choose a country from the list, or leave it blank." if value.present? && !@catalog.country_codes.include?(value)
      when "combobox"
        if value.present? && spec["allow_custom"] == false && !Array(spec["options"]).include?(value)
          @errors << "#{label}: choose one of the listed values."
        end
      when "record_list"
        Array(value).each_with_index { |row, i| check_row(spec, row, "#{label} #{i + 1}", source) }
      when "app_ref_or_text", "data_ref_or_text"
        check_ref(value, label, source, spec["type"] == "app_ref_or_text" ? "apps" : "data_sources")
      when "app_ref_list"
        Array(value).each { |ref| check_ref({ "ref_id" => ref }, label, source, "apps") }
      end
    end

    def check_row(spec, row, label, source)
      return unless row.is_a?(Hash) # the schema reports the type

      Array(spec["fields"]).each do |field|
        if field["required"] && self.class.meaningful?(row) && row[field["id"]].to_s.strip.blank?
          @errors << "#{label}: #{field['label']} is needed."
        end
        check_value(field, row[field["id"]], "#{label} #{field['label']}", source)
      end
    end

    # A reference must name an entry in this respondent's own registry (and the
    # registry the input draws from, when the configuration says). Typed names
    # are always allowed: they become new entries only from this evidence.
    def check_ref(value, label, source, default_registry)
      return unless value.is_a?(Hash) && value["ref_id"].present?

      registry = source&.dig("registry")
      registry = default_registry if registry.nil? || registry == "ai_apps"
      entry_registry = @registry_refs[value["ref_id"]]
      return if entry_registry && (registry.nil? || entry_registry == registry || entry_registry == "ai_apps")

      @errors << "#{label}: that item isn't one you named earlier."
    end

    def check_clarification
      return unless @input["clarification_used"] == true

      max = @question.dig("clarification", "max").to_i
      @errors << "No clarification is allowed on this question." if max.zero?
      @errors << "The clarification for this question has been used." if max.positive? && @clarification_count >= max
    end
  end
end
