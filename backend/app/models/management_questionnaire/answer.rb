# frozen_string_literal: true

module ManagementQuestionnaire
  # One committed revision of one answer (answer.schema.json). Append-only: a
  # correction is a new row and the old one points at it through superseded_by.
  # Only the extraction columns (and superseded_by_id) may change later.
  class Answer < ApplicationRecord
    belongs_to :session, class_name: "ManagementQuestionnaire::Session"
    belongs_to :company
    belongs_to :engagement
    belongs_to :participant, class_name: "EngagementParticipant", foreign_key: :engagement_participant_id,
                             inverse_of: false
    belongs_to :superseded_by, class_name: "ManagementQuestionnaire::Answer", optional: true

    STATUSES = %w[answered partial unknown not_applicable skipped].freeze
    EXTRACTION_STATUSES = %w[not_run pending extracted failed needs_review].freeze
    MUTABLE_COLUMNS = %w[fields field_evidence conflict_ids extraction_status superseded_by_id updated_at].freeze

    validates :status, inclusion: { in: STATUSES }
    validates :extraction_status, inclusion: { in: EXTRACTION_STATUSES }
    validates :client_request_id, presence: true
    validate :evidence_is_immutable, on: :update

    scope :current, -> { where(superseded_by_id: nil) }

    # The stored revision as answer.schema.json describes it.
    def to_contract
      {
        "answer_id" => answer_id,
        "revision" => revision,
        "question_id" => question_id,
        "questionnaire_version" => questionnaire_version,
        "engagement_id" => engagement_id.to_s,
        "respondent_id" => engagement_participant_id.to_s,
        "scope_mode" => scope_mode,
        "scope_ids" => scope_ids,
        "variant" => variant,
        "status" => status,
        "language" => language,
        "input_channels" => input_channels,
        "raw_answer" => raw_answer,
        "selected_option_ids" => selected_option_ids,
        "selected_option_labels" => selected_option_labels,
        "other_text_by_option" => other_text_by_option,
        "structured_input_values" => structured_input_values,
        "fields" => fields,
        "field_evidence" => field_evidence,
        "clarification_used" => clarification_used,
        "extraction_status" => extraction_status,
        "conflict_ids" => conflict_ids,
        "saved_at" => saved_at&.iso8601(3)
      }
    end

    private

    def evidence_is_immutable
      changed = changed_attribute_names_to_save - MUTABLE_COLUMNS
      errors.add(:base, "A committed answer can't be changed: #{changed.join(', ')}") if changed.any?
    end
  end
end
