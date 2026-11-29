# frozen_string_literal: true

module ManagementQuestionnaire
  # An app, data source or AI app this respondent named in a committed answer
  # (ManagementQuestionnaire::Registry). Withdrawn, never deleted, when a later
  # revision stops naming it, so earlier references still resolve.
  class RegistryEntry < ApplicationRecord
    belongs_to :session, class_name: "ManagementQuestionnaire::Session"

    REGISTRIES = %w[apps data_sources ai_apps].freeze
    KINDS = %w[selected_option entered_name].freeze
    STATUSES = %w[active withdrawn].freeze

    validates :registry, inclusion: { in: REGISTRIES }
    validates :kind, inclusion: { in: KINDS }
    validates :status, inclusion: { in: STATUSES }
    validates :name, :ref_id, presence: true

    scope :active, -> { where(status: "active") }

    def as_choice = { "ref_id" => ref_id, "name" => name, "source_question_id" => source_question_id }
  end
end
