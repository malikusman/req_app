# frozen_string_literal: true

require "rails_helper"

# The key user's Management Discovery v3.2 API: Part A through to B01, drafts,
# Back, pause/resume, idempotent commits, and who may see what (S03).
RSpec.describe "Company management questionnaire", type: :request do
  let(:company) { create(:company) }
  let(:user) { create(:company_user, company: company) }
  let(:headers) { auth_headers_for(user) }
  let!(:engagement) { mq_engagement(company: company, user: user) }
  let(:path) { "/api/v1/company/management_questionnaire" }

  before { mq_key_participant(engagement) }

  def commit(question_id, **body)
    post "#{path}/answers", params: { client_request_id: SecureRandom.uuid, question_id: question_id,
                                      status: "answered" }.merge(body), headers: headers, as: :json
  end

  it "says which engine the engagement uses before anything starts" do
    get path, headers: headers
    expect(response.parsed_body).to include("engine" => "3.2.0", "available" => true, "session" => nil)
  end

  it "runs Part A from the configuration and enters B01 for a confirmed company-wide scope" do
    post "#{path}/start", headers: headers
    expect(response).to have_http_status(:created)
    body = response.parsed_body
    expect(body["question"]).to include("id" => "A01", "variant" => "COMMON",
                                        "progress" => { "section" => "A", "index" => 1, "total" => 3 })
    expect(body["question"]["wording"]).to eq(mq_catalog.variant("A01", "COMMON")["wording"])

    commit("A01", raw_answer: "Layla Haddad, CEO", selected_option_ids: ["A01.roles.ceo_managing_director"],
                  structured_input_values: { respondent_name: "Layla Haddad", responsibility_areas: %w[Sales Finance] })
    expect(response).to have_http_status(:created)
    expect(response.parsed_body["question"]["id"]).to eq("A02")

    commit("A02", raw_answer: nil, structured_input_values: { organization_name: "Meridian Fit-Out",
                                                              headquarters_country_code: "AE" })
    a03 = response.parsed_body["question"]
    expect(a03["id"]).to eq("A03")
    expect(a03["routing"]["undecided_action_label"]).to eq("Not sure / discuss with Mjadi")
    expect(a03["countries"]).to be_nil

    commit("A03", raw_answer: nil, selected_option_ids: ["A03.mode.company"], scope_confirmed: true)
    body = response.parsed_body
    expect(body["session"]).to include("state" => "B_IN_PROGRESS", "cursor_question_id" => "B01")
    expect(body["session"]["scope"]).to include("mode" => "COMPANY", "variant" => "COMPANY", "status" => "confirmed")
    expect(body["question"]).to include("id" => "B01", "variant" => "COMPANY",
                                        "progress" => { "section" => "B", "index" => 1, "total" => 30 })
    expect(body["question"]["transition_text"]).to start_with("I will now ask you about the business")
  end

  it "keeps a department-level scope at A03 until an actual department name is given (R06)" do
    post "#{path}/start", headers: headers
    commit("A01", raw_answer: "Head of Procurement")
    commit("A02", raw_answer: "Meridian")
    commit("A03", raw_answer: nil, selected_option_ids: ["A03.mode.department"], scope_confirmed: true)
    expect(response.parsed_body["session"]).to include("state" => "AWAITING_SCOPE", "cursor_question_id" => "A03")
    expect(response.parsed_body["session"]["scope"]["awaiting_reason"]).to eq("no_department_name")

    commit("A03", raw_answer: nil, selected_option_ids: %w[A03.mode.department A03.department_suggestions.procurement],
                  structured_input_values: { selected_functions: [{ name: "Procurement", parent_unit: nil }] },
                  scope_confirmed: true)
    body = response.parsed_body
    expect(body["session"]["scope"]).to include("variant" => "DEPARTMENT", "mode" => "DEPARTMENT")
    expect(body["question"]["wording"]).to eq(mq_catalog.variant("B01", "DEPARTMENT")["wording"])
  end

  it "rejects an invalid answer with every reason and keeps the cursor" do
    post "#{path}/start", headers: headers
    commit("A01", raw_answer: "   ")
    expect(response).to have_http_status(:unprocessable_entity)
    expect(response.parsed_body["errors"].join).to include("use Skip")
    commit("A01", selected_option_ids: ["A01.roles.nope"], raw_answer: "x")
    expect(response.parsed_body["errors"].join).to include("Unknown option")
  end

  it "replays a retried commit without saving or moving twice (D04)" do
    post "#{path}/start", headers: headers
    2.times do
      post "#{path}/answers", params: { client_request_id: "same-1", question_id: "A01", status: "skipped" },
                              headers: headers, as: :json
    end
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body).to include("replayed" => true)
    expect(response.parsed_body["session"]["cursor_question_id"]).to eq("A02")
    expect(ManagementQuestionnaire::Answer.where(question_id: "A01").count).to eq(1)
  end

  it "saves a draft, goes Back to the committed answer, and pauses and resumes in place" do
    post "#{path}/start", headers: headers
    commit("A01", raw_answer: "CEO")
    put "#{path}/draft", params: { question_id: "A02", draft: { raw_answer: "Meridian Fit-" } }, headers: headers,
                         as: :json
    expect(response).to have_http_status(:no_content)

    post "#{path}/pause", headers: headers
    expect(response.parsed_body["session"]["paused"]).to be(true)
    get path, headers: headers
    expect(response.parsed_body["question"]["draft"]).to eq("raw_answer" => "Meridian Fit-")
    post "#{path}/resume", headers: headers
    expect(response.parsed_body["session"]).to include("paused" => false, "cursor_question_id" => "A02")

    post "#{path}/back", headers: headers
    expect(response.parsed_body["question"]).to include("id" => "A01")
    expect(response.parsed_body["question"]["committed"]).to include("raw_answer" => "CEO", "revision" => 1)
    expect(response.parsed_body["question"]["can_go_back"]).to be(false)

    commit("A01", raw_answer: "CEO and founder")
    get "#{path}/answers/A01/revisions", headers: headers
    expect(response.parsed_body["revisions"].pluck("revision", "raw_answer")).to eq([[1, "CEO"], [2, "CEO and founder"]])
  end

  it "requires confirmation before changing scope after Part B started (R10)" do
    post "#{path}/start", headers: headers
    commit("A01", status: "skipped")
    commit("A02", status: "skipped")
    commit("A03", raw_answer: nil, selected_option_ids: ["A03.mode.company"], scope_confirmed: true)
    post "#{path}/navigate", params: { question_id: "A03" }, headers: headers, as: :json

    department = { raw_answer: nil, selected_option_ids: ["A03.mode.department"], scope_confirmed: true,
                   structured_input_values: { selected_functions: [{ name: "Finance" }] } }
    commit("A03", **department)
    expect(response).to have_http_status(:conflict)
    expect(response.parsed_body["code"]).to eq("scope_change_requires_confirmation")

    commit("A03", **department, confirm_scope_change: true)
    body = response.parsed_body
    expect(body).to include("scope_changed" => true)
    expect(body["session"]).to include("revision" => 2, "state" => "A_IN_PROGRESS", "cursor_question_id" => "A01")
  end

  describe "who may use it" do
    it "refuses anyone but the engagement's key user" do
      other = create(:company_user, company: company)
      get path, headers: auth_headers_for(other)
      expect(response).to have_http_status(:forbidden)
    end

    it "never shows another company's session (S03)" do
      post "#{path}/start", headers: headers
      commit("A01", raw_answer: "Private answer")

      other_company = create(:company)
      other_user = create(:company_user, company: other_company)
      mq_key_participant(mq_engagement(company: other_company, user: other_user))
      get path, headers: auth_headers_for(other_user)
      expect(response.parsed_body["session"]).to be_nil
      post "#{path}/start", headers: auth_headers_for(other_user)
      expect(response.parsed_body.dig("question", "committed")).to be_nil
      expect(response.body).not_to include("Private answer")
    end

    it "is closed to an engagement that stays on KeyPerson" do
      engagement.update!(management_questionnaire_version: nil)
      post "#{path}/start", headers: headers
      expect(response).to have_http_status(:conflict)
      post "#{path}/answers", params: { question_id: "A01" }, headers: headers, as: :json
      expect(response.parsed_body["code"]).to eq("not_available")
    end
  end
end
