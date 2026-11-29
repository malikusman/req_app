# frozen_string_literal: true

module Api
  module V1
    module Company
      # The key user's Management Discovery v3.2 questionnaire
      # (docs/MANAGEMENT_DISCOVERY_V32_ARCHITECTURE.md). Only for an engagement
      # switched to v3.2; the KeyPerson conversation stays as it was for every
      # other engagement. The respondent sees their own session and nothing
      # captured from it.
      class ManagementQuestionnaireController < BaseController
        before_action :require_key_user!
        before_action :load_session!, except: %i[show start]

        rescue_from ManagementQuestionnaire::Start::NotAvailable do |e|
          render json: { error: e.message, code: "not_available" }, status: :conflict
        end
        rescue_from ManagementQuestionnaire::Commit::Invalid do |e|
          render json: { errors: e.errors, code: "invalid_answer" }, status: :unprocessable_entity
        end
        rescue_from ManagementQuestionnaire::Commit::Conflict do |e|
          render json: { error: e.message, code: e.code }, status: :conflict
        end
        rescue_from ManagementQuestionnaire::Navigation::Refused, ManagementQuestionnaire::Drafts::Invalid do |e|
          render json: { error: e.message, code: "refused" }, status: :unprocessable_entity
        end

        # The engine in use, and the session if one has started.
        def show
          session = engagement.management_questionnaire_version.present? && current_session
          render json: {
            engine: engagement.management_questionnaire_version,
            available: ManagementQuestionnaire.enabled_for?(engagement) && engagement.status == "KEY_PERSON_DISCOVERY"
          }.merge(session ? present(session) : { session: nil, question: nil })
        end

        def start
          session = ManagementQuestionnaire::Start.call(key_participant)
          render json: present(session), status: :created
        end

        # PUT draft: { question_id, draft: {...} }
        def draft
          ManagementQuestionnaire::Drafts.save!(session: @session, question_id: params.require(:question_id),
                                                payload: request.request_parameters["draft"] || {})
          head :no_content
        end

        # POST answers: { client_request_id, question_id, status, raw_answer, selected_option_ids,
        # other_text_by_option, structured_input_values, scope_confirmed, confirm_scope_change }
        def commit
          attrs = answer_params
          result = begin
            ManagementQuestionnaire::Commit.call(session: @session, params: attrs)
          rescue ManagementQuestionnaire::Commit::Conflict => e
            raise unless e.code == "scope_change_requires_confirmation" && attrs["confirm_scope_change"] == true

            fresh = ManagementQuestionnaire::ScopeChange.call(session: @session, a03_draft: attrs)
            return render json: present(fresh).merge(scope_changed: true)
          end
          render json: present(result.session.reload).merge(answer_id: result.answer.answer_id,
                                                            revision: result.answer.revision,
                                                            replayed: result.replayed),
                 status: result.replayed ? :ok : :created
        end

        def back
          ManagementQuestionnaire::Navigation.new(@session).back!
          render json: present(@session)
        end

        # POST navigate: { question_id }
        def navigate
          ManagementQuestionnaire::Navigation.new(@session).go_to!(params.require(:question_id).to_s)
          render json: present(@session)
        end

        def pause
          ManagementQuestionnaire::Navigation.new(@session).pause!
          render json: present(@session)
        end

        def resume
          ManagementQuestionnaire::Navigation.new(@session).resume!
          render json: present(@session)
        end

        # Every committed revision of one question, oldest first.
        def revisions
          answers = @session.answers.where(question_id: params.require(:question_id)).order(:revision)
          render json: { revisions: answers.map(&:to_contract) }
        end

        private

        def engagement = @engagement ||= current_company.current_engagement

        def key_participant
          @key_participant ||= engagement.participants.find_by(source: "KEY_USER") or
            raise ManagementQuestionnaire::Start::NotAvailable, "The leadership stage hasn't started yet."
        end

        def current_session
          participant = engagement.participants.find_by(source: "KEY_USER") or return nil
          ManagementQuestionnaire::Session.current.find_by(participant: participant)
        end

        def require_key_user!
          return if engagement && engagement.key_user_id == current_company_user.id

          render json: { error: "Only the engagement's key user has this questionnaire." }, status: :forbidden
        end

        def load_session!
          unless ManagementQuestionnaire.enabled_for?(engagement)
            return render json: { error: "This engagement doesn't use the management questionnaire.", code: "not_available" },
                          status: :conflict
          end
          @session = current_session
          render json: { error: "Start the questionnaire first.", code: "not_started" }, status: :conflict unless @session
        end

        def present(session) = ManagementQuestionnaire::Presenter.new(session).as_json

        # Answers keep their exact JSON shape (nested records, lists, nulls,
        # booleans): they are validated against answer.schema.json and the
        # configuration rather than filtered by strong parameters.
        def answer_params
          raw = request.request_parameters.deep_stringify_keys
          raw.slice("client_request_id", "question_id", "status", "raw_answer", "selected_option_ids",
                    "other_text_by_option", "structured_input_values", "scope_confirmed", "confirm_scope_change",
                    "clarification_used", "channel")
        end
      end
    end
  end
end
