# frozen_string_literal: true

# Shared setup for the Management Discovery v3.2 specs: an engagement switched to
# the questionnaire, its key user's participant row, and answers built from the
# pinned configuration rather than retyped.
module ManagementQuestionnaireHelpers
  def mq_catalog = ManagementQuestionnaire::Catalog.fetch("3.2.0")

  def mq_engagement(company: create(:company), user: nil, scope_type: "COMPANY", departments: [], version: "3.2.0")
    user ||= create(:company_user, company: company)
    create(:engagement, company: company, status: "KEY_PERSON_DISCOVERY", key_user: user, scope_type: scope_type,
                        departments_in_scope: departments, management_questionnaire_version: version)
  end

  def mq_key_participant(engagement)
    engagement.participants.find_by(source: "KEY_USER") ||
      create(:engagement_participant, engagement: engagement, participant_type: "KEY_PERSON", source: "KEY_USER",
                                      company_user: engagement.key_user, name: "Key User")
  end

  def mq_session(engagement = mq_engagement)
    ManagementQuestionnaire::Start.call(mq_key_participant(engagement))
  end

  def mq_commit(session, question_id: session.reload.cursor_question_id, status: "answered", raw: "An example response",
                selected: [], other: {}, structured: {}, **extra)
    params = {
      "client_request_id" => extra.delete(:request_id) || SecureRandom.uuid, "question_id" => question_id,
      "status" => status, "raw_answer" => raw, "selected_option_ids" => selected, "other_text_by_option" => other,
      "structured_input_values" => structured
    }.merge(extra.transform_keys(&:to_s))
    ManagementQuestionnaire::Commit.call(session: session.reload, params: params)
  end

  # A01 and A02 answered, then A03 with the given scope, confirmed.
  def mq_through_part_a(session, mode: "COMPANY", departments: [], confirmed: true)
    mq_commit(session, question_id: "A01")
    mq_commit(session, question_id: "A02")
    mq_commit_a03(session, mode: mode, departments: departments, confirmed: confirmed)
  end

  def mq_commit_a03(session, mode:, departments: [], confirmed: true, **extra)
    selected = [mode == "COMPANY" ? "A03.mode.company" : "A03.mode.department"]
    structured = departments.any? ? { "selected_functions" => departments.map { |n| { "name" => n } } } : {}
    mq_commit(session, question_id: "A03", raw: nil, selected: selected, structured: structured,
                       scope_confirmed: confirmed, **extra)
  end

  # Text-only answers for every remaining Part B question.
  def mq_finish_part_b(session)
    mq_commit(session, status: "skipped", raw: nil) while session.reload.state == "B_IN_PROGRESS"
  end
end

RSpec.configure { |c| c.include ManagementQuestionnaireHelpers }
