# frozen_string_literal: true

# The consultant-facing management discovery profile (profile.schema.json), one
# per frozen snapshot. Phase 1 creates it "pending" at AB_COMPLETE; the builder
# that fills it comes later. A payload, once present, must match the pinned
# version's profile schema.
class ManagementDiscoveryProfile < ApplicationRecord
  belongs_to :company
  belongs_to :engagement
  belongs_to :snapshot, class_name: "ManagementQuestionnaire::Snapshot"
  belongs_to :reviewed_by, class_name: "ConsultantUser", optional: true

  STATUSES = %w[pending ready needs_review failed consultant_reviewed].freeze

  validates :status, inclusion: { in: STATUSES }
  validate :payload_matches_schema, if: -> { payload.present? }

  private

  def payload_matches_schema
    ManagementQuestionnaire::Catalog.fetch(questionnaire_version).profile_schema_errors(payload).first(5).each do |e|
      errors.add(:payload, e)
    end
  end
end
