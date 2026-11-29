# frozen_string_literal: true

module ManagementQuestionnaire
  # Finds or opens the key user's questionnaire session. Only an engagement that
  # was explicitly switched to v3.2 (management_questionnaire_version) and is in
  # its leadership discovery stage has one. Pricing, kickoff and invitations are
  # not involved.
  class Start
    class NotAvailable < StandardError; end

    def self.call(participant) = new(participant).call

    def initialize(participant)
      @participant = participant
      @engagement = participant.engagement
    end

    def call
      version = @engagement.management_questionnaire_version
      raise NotAvailable, "This engagement doesn't use the management questionnaire." unless version.present?
      unless @engagement.status == "KEY_PERSON_DISCOVERY"
        raise NotAvailable, "The management questionnaire opens once onboarding has been handed over."
      end

      @participant.with_lock do
        existing = current_session
        next existing if existing

        catalog = Catalog.fetch(version)
        ManagementQuestionnaire::Session.create!(
          company: @participant.company, engagement: @engagement, participant: @participant,
          questionnaire_id: catalog.questionnaire_id, questionnaire_version: catalog.version,
          cursor_question_id: Router.new(catalog).first_question, language: catalog.config["language"],
          assigned_boundary: self.class.boundary_for(@engagement), started_at: Time.current,
          last_activity_at: Time.current,
          state_history: [{ "from" => nil, "to" => "A_IN_PROGRESS", "at" => Time.current.iso8601 }]
        )
      end
    end

    def current_session
      ManagementQuestionnaire::Session.current.find_by(participant: @participant)
    end

    # The key user's boundary is the engagement as contracted. Invited managers
    # will get a narrower one from engagement administration (a later phase).
    def self.boundary_for(engagement)
      {
        "mode" => engagement.scope_type,
        "department_names" => engagement.scope_type == "DEPARTMENT" ? Array(engagement.departments_in_scope) : [],
        "source" => "engagement_contract"
      }
    end
  end
end
