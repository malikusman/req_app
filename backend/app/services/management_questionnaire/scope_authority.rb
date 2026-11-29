# frozen_string_literal: true

module ManagementQuestionnaire
  # Records engagement administration's decision on a scope request that goes
  # beyond the respondent's assigned boundary (implementation guide §1: authority
  # is checked in engagement administration, never by another question).
  #
  # Who may decide is an open business decision, so no endpoint calls this yet.
  # Approval re-runs the scope gate on the committed A03; rejection keeps the
  # session waiting. Nothing here widens a boundary on the respondent's word.
  class ScopeAuthority
    class Refused < StandardError; end

    DECISIONS = %w[approved rejected].freeze

    def self.decide!(session:, decision:, actor:, reason: nil)
      new(session).decide!(decision: decision, actor: actor, reason: reason)
    end

    def initialize(session)
      @session = session
    end

    def decide!(decision:, actor:, reason:)
      raise Refused, "Unknown decision" unless DECISIONS.include?(decision)
      raise Refused, "A decision needs who made it" unless actor.respond_to?(:id)

      @session.with_lock do
        unless @session.state == "AWAITING_SCOPE" && @session.authority_status == "pending"
          raise Refused, "No scope request is waiting for a decision"
        end

        @session.update!(authority_status: decision, authority_decided_by_type: actor.class.name,
                         authority_decided_by_id: actor.id, authority_decided_at: Time.current,
                         authority_reason: reason.to_s.strip.presence)
        reopen_gate! if decision == "approved"
      end
      @session
    end

    private

    # The A03 already committed is evaluated again, now with authority granted.
    # The respondent confirmed it when they committed it.
    def reopen_gate!
      a03 = @session.current_answer(Router.new(@session.catalog).scope_gate_question) or return
      gate = ScopeGate.evaluate(answer: a03, confirmed: true, boundary: @session.assigned_boundary,
                                authority_status: "approved")
      return unless gate.open?

      departments = gate.department_names.map do |name|
        EngagementDepartment.find_or_create_by!(engagement: @session.engagement,
                                                normalized_name: EngagementDepartment.normalize(name)) do |d|
          d.company = @session.company
          d.name = name
          d.source = "respondent"
          d.created_by_participant = @session.participant
        end
      end
      scope = departments.map { |d| { "id" => d.scope_id, "name" => d.name } }
      ids = gate.mode == "COMPANY" ? ["company:#{@session.company_id}"] : scope.map { |d| d["id"] }
      @session.move_to!("B_IN_PROGRESS", reason: "authority_approved",
                                         cursor_question_id: Router.new(@session.catalog).first_b,
                                         scope_mode: gate.mode, scope_ids: ids, scope_departments: scope,
                                         variant: gate.variant, scope_status: "confirmed", awaiting_reason: nil)
    end
  end
end
