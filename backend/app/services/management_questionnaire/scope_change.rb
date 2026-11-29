# frozen_string_literal: true

module ManagementQuestionnaire
  # A confirmed scope change after Part B started (implementation guide §1,
  # acceptance R10): a new session revision. The old session is SUPERSEDED with
  # every answer kept for audit; nothing is copied into the new scope. The new
  # session starts at A01 with drafts pre-filled from the earlier Part A answers
  # and the new A03 request — drafts are not evidence, so the respondent commits
  # each again.
  class ScopeChange
    def self.call(session:, a03_draft:) = new(session).call(a03_draft)

    def initialize(session)
      @session = session
    end

    def call(a03_draft)
      @session.participant.with_lock do
        @session.reload
        raise Commit::Conflict.new("not_open", "This questionnaire is no longer open.") unless @session.state == "B_IN_PROGRESS"

        prior_a = @session.current_answers.slice("A01", "A02")
        @session.move_to!("SUPERSEDED", reason: "scope_changed", superseded_at: Time.current)
        fresh = ManagementQuestionnaire::Session.create!(
          company: @session.company, engagement: @session.engagement, participant: @session.participant,
          questionnaire_id: @session.questionnaire_id, questionnaire_version: @session.questionnaire_version,
          revision: @session.revision + 1, parent_session: @session, cursor_question_id: "A01",
          language: @session.language, assigned_boundary: @session.assigned_boundary,
          started_at: Time.current, last_activity_at: Time.current,
          state_history: [{ "from" => nil, "to" => "A_IN_PROGRESS", "at" => Time.current.iso8601,
                            "reason" => "scope_changed", "parent_session_id" => @session.id }]
        )
        prior_a.each do |qid, answer|
          fresh.drafts.create!(question_id: qid, payload: draft_from(answer))
        end
        fresh.drafts.create!(question_id: "A03", payload: a03_draft.slice(*Drafts::KEYS).except("scope_confirmed"))
        fresh
      end
    end

    private

    def draft_from(answer)
      {
        "raw_answer" => answer.raw_answer, "selected_option_ids" => answer.selected_option_ids,
        "other_text_by_option" => answer.other_text_by_option,
        "structured_input_values" => answer.structured_input_values
      }
    end
  end
end
