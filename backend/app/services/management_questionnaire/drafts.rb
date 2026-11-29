# frozen_string_literal: true

module ManagementQuestionnaire
  # Autosaved work in progress for one question. Shape-checked and size-capped
  # only: a draft is never evidence, never validated as an answer, never
  # extracted (implementation guide §3).
  class Drafts
    class Invalid < StandardError; end

    KEYS = %w[raw_answer selected_option_ids other_text_by_option structured_input_values scope_confirmed].freeze
    MAX_BYTES = 96.kilobytes

    def self.save!(session:, question_id:, payload:)
      raise Invalid, "This questionnaire is no longer open." unless session.open?
      raise Invalid, "Unknown question." unless session.catalog.question?(question_id)
      raise Invalid, "Unexpected draft." unless payload.is_a?(Hash)

      clean = payload.slice(*KEYS)
      clean["selected_option_ids"] = Array(clean["selected_option_ids"]).map(&:to_s) if clean.key?("selected_option_ids")
      raise Invalid, "That draft is too large." if clean.to_json.bytesize > MAX_BYTES

      draft = session.drafts.find_or_initialize_by(question_id: question_id)
      draft.update!(payload: clean)
      session.update_columns(last_activity_at: Time.current)
      draft
    end
  end
end
