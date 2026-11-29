# frozen_string_literal: true

module ManagementQuestionnaire
  # What the respondent has typed or chosen but not yet committed. Never
  # evidence, never extracted, never an answer status (implementation guide §3).
  class AnswerDraft < ApplicationRecord
    belongs_to :session, class_name: "ManagementQuestionnaire::Session"

    validates :question_id, presence: true, uniqueness: { scope: :session_id }
  end
end
