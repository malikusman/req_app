# frozen_string_literal: true

# A department with a stable ID, so answers can carry scope_ids rather than names
# (Management Discovery v3.2). A name a respondent confirms in A03 is found or
# created here case-insensitively as "proposed". Nothing here writes
# engagements.departments_in_scope, which the onboarding plan and pricing read.
class EngagementDepartment < ApplicationRecord
  belongs_to :company
  belongs_to :engagement
  belongs_to :created_by_participant, class_name: "EngagementParticipant", optional: true

  STATUSES = %w[proposed confirmed withdrawn].freeze
  SOURCES = %w[respondent consultant onboarding].freeze

  validates :name, presence: true, length: { maximum: 120 }
  validates :status, inclusion: { in: STATUSES }
  validates :source, inclusion: { in: SOURCES }
  validates :normalized_name, uniqueness: { scope: :engagement_id }

  before_validation { self.normalized_name = self.class.normalize(name) }

  def self.normalize(name) = name.to_s.squish.downcase

  def scope_id = "dept:#{id}"
end
