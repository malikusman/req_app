# frozen_string_literal: true

require "digest"

module ManagementQuestionnaire
  # Freezes the A/B answers at AB_COMPLETE (implementation guide §5): the current
  # revision of every question, with version, scope and respondent. A profile row
  # is created "pending"; building it is a later phase. Nothing is sent to any
  # Part C endpoint — there is none.
  class Snapshotter
    def self.call(session) = new(session).call

    # SHA-256 over canonical JSON (keys sorted at every level), so the stored
    # checksum can be recomputed from the jsonb payload, whose key order Postgres
    # doesn't keep.
    def self.checksum(payload) = Digest::SHA256.hexdigest(JSON.generate(canonical(payload)))

    def self.canonical(value)
      case value
      when Hash then value.transform_keys(&:to_s).sort.to_h { |k, v| [k, canonical(v)] }
      when Array then value.map { |v| canonical(v) }
      else value
      end
    end

    def initialize(session)
      @session = session
    end

    def call
      return @session.snapshot if @session.snapshot

      answers = @session.answers.current.to_a
      order = Router.new(@session.catalog).ordered
      contracts = answers.sort_by { |a| order.index(a.question_id) }.map(&:to_contract)
      payload = {
        "questionnaire_id" => @session.questionnaire_id,
        "questionnaire_version" => @session.questionnaire_version,
        "engagement_id" => @session.engagement_id.to_s,
        "respondent_id" => @session.engagement_participant_id.to_s,
        "session_revision" => @session.revision,
        "scope_mode" => @session.scope_mode,
        "scope_ids" => @session.scope_ids,
        "scope_departments" => @session.scope_departments,
        "variant" => @session.variant,
        "answers" => contracts
      }
      snapshot = @session.create_snapshot!(
        company: @session.company, engagement: @session.engagement, participant: @session.participant,
        questionnaire_version: @session.questionnaire_version, scope_mode: @session.scope_mode,
        scope_ids: @session.scope_ids, variant: @session.variant,
        answer_ids: answers.to_h { |a| [a.question_id, a.answer_id] },
        payload: payload, checksum: self.class.checksum(payload), created_at: Time.current
      )
      ManagementDiscoveryProfile.create!(company: @session.company, engagement: @session.engagement, snapshot: snapshot,
                                         questionnaire_version: @session.questionnaire_version, status: "pending")
      snapshot
    end
  end
end
