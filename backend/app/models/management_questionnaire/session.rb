# frozen_string_literal: true

module ManagementQuestionnaire
  # One respondent's pass through the fixed A/B questionnaire, pinned to the
  # version it started on. The platform owns the order (Router) and the scope
  # (ScopeGate); the respondent only answers.
  #
  # AB_COMPLETE is a state of this session, never an engagement status.
  class Session < ApplicationRecord
    belongs_to :company
    belongs_to :engagement
    belongs_to :participant, class_name: "EngagementParticipant", foreign_key: :engagement_participant_id,
                             inverse_of: false
    belongs_to :parent_session, class_name: "ManagementQuestionnaire::Session", optional: true
    # Removed with the session (a company's data being deleted). Answers go in one
    # statement because revisions point at each other.
    has_one :snapshot, class_name: "ManagementQuestionnaire::Snapshot", dependent: :destroy
    has_many :drafts, class_name: "ManagementQuestionnaire::AnswerDraft", dependent: :delete_all
    has_many :registry_entries, class_name: "ManagementQuestionnaire::RegistryEntry", dependent: :delete_all
    has_many :answers, class_name: "ManagementQuestionnaire::Answer", dependent: :delete_all

    STATES = %w[A_IN_PROGRESS AWAITING_SCOPE B_IN_PROGRESS AB_COMPLETE SUPERSEDED].freeze
    OPEN_STATES = %w[A_IN_PROGRESS AWAITING_SCOPE B_IN_PROGRESS].freeze
    VARIANTS = %w[COMMON COMPANY DEPARTMENT DEPARTMENT_MULTI].freeze
    SCOPE_STATUSES = %w[unconfirmed confirmed].freeze
    AUTHORITY_STATUSES = %w[not_required pending approved rejected].freeze

    validates :state, inclusion: { in: STATES }
    validates :variant, inclusion: { in: VARIANTS }
    validates :scope_status, inclusion: { in: SCOPE_STATUSES }
    validates :authority_status, inclusion: { in: AUTHORITY_STATUSES }
    validates :scope_mode, inclusion: { in: %w[COMPANY DEPARTMENT] }, allow_nil: true
    validates :questionnaire_version, inclusion: { in: ManagementQuestionnaire::SUPPORTED_VERSIONS }
    validate :company_matches_engagement

    scope :current, -> { where.not(state: "SUPERSEDED") }

    def catalog = Catalog.fetch(questionnaire_version)
    def open? = OPEN_STATES.include?(state)
    def complete? = state == "AB_COMPLETE"
    def paused? = paused_at.present?
    def in_part_b? = %w[B_IN_PROGRESS AB_COMPLETE].include?(state)

    # The latest revision of each question's answer, by question ID.
    def current_answers = answers.current.index_by(&:question_id)

    def current_answer(question_id) = answers.current.find_by(question_id: question_id)

    def move_to!(new_state, reason: nil, **attrs)
      entry = { "from" => state, "to" => new_state, "at" => Time.current.iso8601 }
      entry["reason"] = reason if reason
      update!(attrs.merge(state: new_state, state_history: Array(state_history) + [entry]))
    end

    private

    def company_matches_engagement
      errors.add(:company, "must match the engagement") if engagement && company_id != engagement.company_id
    end
  end
end
