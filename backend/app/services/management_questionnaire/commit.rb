# frozen_string_literal: true

module ManagementQuestionnaire
  # Commits the respondent's answer to the question at the cursor and moves the
  # session on (implementation guide §3 "Commit answer").
  #
  # - Idempotent: a retry with the same client_request_id returns the revision
  #   already saved and never moves the cursor twice (acceptance D04).
  # - Append-only: a correction is a new revision; the old one is kept and points
  #   at it (D10).
  # - Validated before anything is written: statuses, options, groups, Other text,
  #   structured inputs, registry references, then answer.schema.json.
  # - The platform decides what comes next (Router, ScopeGate); extraction is not
  #   run here (extraction_status "not_run").
  class Commit
    class Invalid < StandardError
      attr_reader :errors

      def initialize(errors)
        @errors = Array(errors)
        super(@errors.join(" "))
      end
    end

    class Conflict < StandardError
      attr_reader :code

      def initialize(code, message)
        @code = code
        super(message)
      end
    end

    Result = Struct.new(:answer, :session, :replayed, keyword_init: true)

    INPUT_CHANNELS = %w[voice].freeze

    def self.call(session:, params:)
      new(session, params).call
    end

    def initialize(session, params)
      @session = session
      @params = params
    end

    def call
      request_id = @params["client_request_id"].to_s.strip
      raise Invalid, ["A request ID is needed so a retry can't save twice."] if request_id.blank? || request_id.size > 100

      replay = @session.answers.find_by(client_request_id: request_id)
      return Result.new(answer: replay, session: @session.reload, replayed: true) if replay

      @session.with_lock do
        # Someone else may have committed this request while we waited.
        replay = @session.answers.find_by(client_request_id: request_id)
        next Result.new(answer: replay, session: @session, replayed: true) if replay

        commit_locked!(request_id)
      end
    rescue ActiveRecord::RecordNotUnique
      replay = @session.answers.find_by(client_request_id: request_id) or raise
      Result.new(answer: replay, session: @session.reload, replayed: true)
    end

    private

    def catalog = @session.catalog
    def router = @router ||= Router.new(catalog)

    def commit_locked!(request_id)
      raise Conflict.new("not_open", "This questionnaire is no longer open.") unless @session.open?

      question_id = @params["question_id"].to_s
      unless question_id == @session.cursor_question_id
        raise Conflict.new("not_current_question", "That isn't the question on screen. Reload to carry on.")
      end

      a03 = question_id == router.scope_gate_question
      variant = a03 || router.part_a?(question_id) ? "COMMON" : @session.variant
      input = normalized_input
      scope_mode = a03 ? ScopeGate.mode_from(input["selected_option_ids"]) : @session.scope_mode
      previous = @session.current_answer(question_id)
      validator = AnswerValidator.new(
        catalog: catalog, question_id: question_id, variant: variant, scope_mode: scope_mode, input: input,
        registry_refs: Registry.new(@session).refs,
        clarification_count: previous&.clarification_used ? 0 : @session.clarification_counts[question_id].to_i
      )
      raise Invalid, validator.errors unless validator.valid?

      gate = a03 ? evaluate_gate(input) : nil
      # Once Part B has started, an A03 that doesn't reopen the same confirmed
      # scope — a different scope, or skipped, undecided or unconfirmed — is a
      # scope change and needs explicit confirmation (implementation guide §1).
      if a03 && @session.in_part_b? && (!gate.open? || scope_changed?)
        raise Conflict.new("scope_change_requires_confirmation",
                           "Changing the scope after Part B started starts a new set of answers. Confirm to go ahead.")
      end
      scope_ids = if a03
                    @scope_ids = gate.open? ? scope_ids_for!(gate) : []
                  else
                    @session.scope_ids
                  end

      answer = @session.answers.new(
        company: @session.company, engagement: @session.engagement, participant: @session.participant,
        question_id: question_id, revision: (previous&.revision || 0) + 1,
        questionnaire_version: @session.questionnaire_version,
        scope_mode: scope_mode, scope_ids: scope_ids, variant: variant,
        status: input["status"], language: @session.language,
        input_channels: input_channels(input),
        raw_answer: input["raw_answer"], selected_option_ids: input["selected_option_ids"],
        selected_option_labels: validator.selected_labels, other_text_by_option: input["other_text_by_option"],
        structured_input_values: input["structured_input_values"],
        fields: {}, field_evidence: [], conflict_ids: [],
        clarification_used: input["clarification_used"] == true, extraction_status: "not_run",
        client_request_id: request_id, saved_at: Time.current
      )
      answer.answer_id = SecureRandom.uuid
      schema_errors = catalog.answer_schema_errors(answer.to_contract)
      raise Invalid, schema_errors.map { |e| "Schema: #{e}" } if schema_errors.any?

      answer.save!
      previous&.update!(superseded_by: answer)
      Registry.new(@session).rebuild!(answer) if Registry.source_question?(question_id)
      count_clarification(question_id) if answer.clarification_used && !previous&.clarification_used
      @session.drafts.where(question_id: question_id).delete_all

      advance!(question_id, gate)
      Result.new(answer: answer, session: @session, replayed: false)
    end

    def normalized_input
      p = @params
      {
        "status" => p["status"].to_s,
        "raw_answer" => p["raw_answer"].is_a?(String) && p["raw_answer"].strip.present? ? p["raw_answer"] : nil,
        "selected_option_ids" => Array(p["selected_option_ids"]).map(&:to_s),
        "other_text_by_option" => hash_of_strings(p["other_text_by_option"]),
        "structured_input_values" => p["structured_input_values"].is_a?(Hash) ? p["structured_input_values"] : {},
        "clarification_used" => p["clarification_used"] == true,
        "channel" => p["channel"].to_s
      }
    end

    def hash_of_strings(value)
      return {} unless value.is_a?(Hash)

      value.to_h { |k, v| [k.to_s, v.to_s] }.reject { |_, v| v.strip.empty? }
    end

    def input_channels(input)
      channels = []
      channels << "voice" if INPUT_CHANNELS.include?(input["channel"])
      channels << "text" if input["raw_answer"].present?
      channels << "selection" if input["selected_option_ids"].any?
      channels << "structured" if AnswerValidator.meaningful?(input["structured_input_values"])
      channels.uniq
    end

    def evaluate_gate(input)
      probe = Struct.new(:status, :selected_option_ids, :structured_input_values)
                    .new(input["status"], input["selected_option_ids"], input["structured_input_values"])
      ScopeGate.evaluate(answer: probe, confirmed: @params["scope_confirmed"] == true,
                         boundary: @session.assigned_boundary, authority_status: authority_for(input))
    end

    # An approval or rejection was for the scope it was asked about. A different
    # request starts again from not_required.
    def authority_for(input)
      request = authority_request(input)
      @session.authority_request == request ? @session.authority_status : "not_required"
    end

    def authority_request(input)
      mode = ScopeGate.mode_from(input["selected_option_ids"])
      names = mode == "DEPARTMENT" ? ScopeGate.department_names_from(input["structured_input_values"]) : []
      { "mode" => mode, "department_names" => names.map { |n| EngagementDepartment.normalize(n) }.sort }
    end

    def scope_changed?
      input = normalized_input
      mode = ScopeGate.mode_from(input["selected_option_ids"])
      names = ScopeGate.department_names_from(input["structured_input_values"]).map { |n| EngagementDepartment.normalize(n) }
      current = Array(@session.scope_departments).map { |d| EngagementDepartment.normalize(d["name"]) }
      mode != @session.scope_mode || (mode == "DEPARTMENT" && names.sort != current.sort)
    end

    # COMPANY → company:<id>; departments → stable EngagementDepartment IDs,
    # found or created by name as "proposed". departments_in_scope isn't touched.
    def scope_ids_for!(gate)
      return ["company:#{@session.company_id}"] if gate.mode == "COMPANY"

      rows = department_rows
      @scope_departments = gate.department_names.each_with_index.map do |name, i|
        dept = EngagementDepartment.find_or_create_by!(engagement: @session.engagement,
                                                       normalized_name: EngagementDepartment.normalize(name)) do |d|
          d.company = @session.company
          d.name = name
          d.parent_unit = rows[i]["parent_unit"].presence
          d.boundary_note = rows[i]["boundary_note"].presence
          d.source = "respondent"
          d.created_by_participant = @session.participant
        end
        { "id" => dept.scope_id, "name" => dept.name }
      end
      @scope_departments.map { |d| d["id"] }
    end

    def department_rows
      Array(normalized_input["structured_input_values"]["selected_functions"]).map { |r| r.is_a?(Hash) ? r : {} }
    end

    def count_clarification(question_id)
      counts = @session.clarification_counts.merge(question_id => @session.clarification_counts[question_id].to_i + 1)
      @session.update!(clarification_counts: counts)
    end

    def advance!(question_id, gate)
      now = Time.current
      @session.assign_attributes(last_activity_at: now, paused_at: nil)
      nxt = router.next_after(question_id)

      if nxt == Router::SCOPE_GATE
        apply_gate!(gate)
      elsif nxt == Router::COMPLETE
        complete!
      else
        @session.update!(cursor_question_id: nxt)
      end
    end

    def apply_gate!(gate)
      input = normalized_input
      request = authority_request(input)
      if gate.open?
        attrs = {
          cursor_question_id: router.first_b, scope_mode: gate.mode, scope_ids: @scope_ids,
          scope_departments: @scope_departments || [], variant: gate.variant, scope_status: "confirmed",
          awaiting_reason: nil, authority_request: request
        }
        attrs[:authority_status] = "not_required" if @session.authority_request != request
        @session.move_to!("B_IN_PROGRESS", **attrs)
      else
        authority = if gate.authority_needed then "pending"
                    elsif gate.awaiting_reason == "authority_rejected" then "rejected"
                    else "not_required"
                    end
        @session.move_to!("AWAITING_SCOPE", reason: gate.awaiting_reason,
                                             cursor_question_id: router.scope_gate_question, awaiting_reason: gate.awaiting_reason,
                                             scope_mode: nil, scope_ids: [], scope_departments: [], variant: "COMMON",
                                             scope_status: "unconfirmed", authority_status: authority,
                                             authority_request: request)
      end
    end

    # AB_COMPLETE needs a committed answer, of any status, for every question.
    # If one is missing (the respondent went back and forward), the cursor goes
    # to the first such question instead.
    def complete!
      answered = @session.answers.current.pluck(:question_id)
      missing = router.ordered.find { |id| !answered.include?(id) }
      return @session.update!(cursor_question_id: missing) if missing

      @session.move_to!(Router::COMPLETE, completed_at: Time.current)
      Snapshotter.call(@session)
    end
  end
end
