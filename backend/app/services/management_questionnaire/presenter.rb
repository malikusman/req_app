# frozen_string_literal: true

module ManagementQuestionnaire
  # What the respondent's screen needs: where they are, the exact scoped wording
  # and controls from the pinned configuration, their draft and their last
  # committed answer for this question. Never anything captured or inferred from
  # answers, and never anyone else's session.
  class Presenter
    def initialize(session)
      @session = session
      @catalog = session.catalog
      @router = Router.new(@catalog)
    end

    def as_json
      {
        "session" => session_json,
        "question" => @session.complete? ? nil : question_json(@session.cursor_question_id)
      }
    end

    def session_json
      s = @session
      {
        "id" => s.id,
        "questionnaire_id" => s.questionnaire_id,
        "questionnaire_version" => s.questionnaire_version,
        "revision" => s.revision,
        "state" => s.state,
        "paused" => s.paused?,
        "cursor_question_id" => s.complete? ? nil : s.cursor_question_id,
        "scope" => {
          "mode" => s.scope_mode, "status" => s.scope_status, "variant" => s.variant,
          "departments" => s.scope_departments, "awaiting_reason" => s.awaiting_reason,
          "authority_status" => s.authority_status, "assigned_boundary" => s.assigned_boundary.slice("mode", "department_names")
        },
        "answered_question_ids" => s.answers.current.pluck(:question_id),
        "part_c_enabled" => @catalog.part_c_enabled?,
        "completed_at" => s.completed_at&.iso8601,
        "lock_version" => s.lock_version
      }
    end

    def question_json(question_id)
      question = @catalog.question(question_id)
      variant_name = @router.part_a?(question_id) ? "COMMON" : @session.variant
      variant = @catalog.variant(question_id, variant_name)
      draft = @session.drafts.find_by(question_id: question_id)
      committed = @session.current_answer(question_id)
      registry = Registry.new(@session)
      {
        "id" => question_id,
        "title" => question["title"],
        "section" => question["section"],
        "progress" => @router.progress(question_id),
        "variant" => variant_name,
        "wording" => variant["wording"],
        "form_label" => variant["form_label"],
        "transition_text" => @catalog.transition_text(question_id, variant_name),
        "choice_groups" => variant["choice_groups"],
        "thinking_prompts" => variant["thinking_prompts"],
        "structured_inputs" => variant["structured_inputs"],
        "registry_choices" => @router.part_b?(question_id) ? registry.choices_for(question_id, variant_name) : {},
        "countries" => uses_countries?(variant) ? @catalog.countries : nil,
        "allow_skip" => question["allow_skip"],
        "allow_free_text" => question["allow_free_text"],
        "routing_required" => question["routing_required"],
        "routing" => question_id == @router.scope_gate_question ? scope_routing : nil,
        "clarification_max" => question.dig("clarification", "max"),
        "answer_statuses" => @catalog.answer_statuses,
        "draft" => draft&.payload,
        "committed" => committed && committed_json(committed),
        "can_go_back" => @router.previous(question_id).present?
      }
    end

    private

    def scope_routing
      r = @catalog.routing
      {
        "undecided_action_label" => r["undecided_action_label"],
        "department_subquestion" => r["department_subquestion"],
        "department_name_required" => r["department_name_required"]
      }
    end

    def uses_countries?(variant)
      variant["structured_inputs"].any? do |input|
        input["type"] == "country_select" || Array(input["fields"]).any? { |f| f["type"] == "country_select" }
      end
    end

    def committed_json(answer)
      answer.to_contract.slice("answer_id", "revision", "status", "raw_answer", "selected_option_ids",
                               "other_text_by_option", "structured_input_values", "saved_at")
    end
  end
end
