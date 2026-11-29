# frozen_string_literal: true

module ManagementQuestionnaire
  # The A/B answers frozen at AB_COMPLETE: the current revision of every
  # question, with scope and respondent. Read-only once written. Reserved as the
  # future Part C input; nothing sends it anywhere in this release.
  class Snapshot < ApplicationRecord
    belongs_to :session, class_name: "ManagementQuestionnaire::Session"
    belongs_to :company
    belongs_to :engagement
    belongs_to :participant, class_name: "EngagementParticipant", foreign_key: :engagement_participant_id,
                             inverse_of: false
    has_many :profiles, class_name: "ManagementDiscoveryProfile", dependent: :delete_all

    validates :checksum, presence: true

    # Frozen: never updated. (It can still be removed with its session.)
    before_update { raise ActiveRecord::ReadOnlyRecord, "A questionnaire snapshot can't be changed" }
  end
end
