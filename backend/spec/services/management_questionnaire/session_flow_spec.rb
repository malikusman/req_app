# frozen_string_literal: true

require "rails_helper"

# The fixed A/B state machine, persistence and revisions, end to end through the
# services (acceptance R01–R10, D01, D03, D04, D10, P01).
RSpec.describe "Management questionnaire session flow" do
  let(:engagement) { mq_engagement }
  let(:session) { mq_session(engagement) }

  describe "starting" do
    it "pins the version, starts at A01 with no scope, and keeps one open session per respondent" do
      expect(session).to have_attributes(questionnaire_version: "3.2.0", state: "A_IN_PROGRESS",
                                         cursor_question_id: "A01", variant: "COMMON", scope_mode: nil,
                                         assigned_boundary: include("mode" => "COMPANY"))
      expect(mq_session(engagement)).to eq(session)
    end

    it "is refused for an engagement still on KeyPerson or not yet in leadership discovery" do
      legacy = mq_engagement(version: nil)
      expect { mq_session(legacy) }.to raise_error(ManagementQuestionnaire::Start::NotAvailable)
      onboarding = mq_engagement.tap { |e| e.update_columns(status: "ONBOARDING") }
      expect { mq_session(onboarding) }.to raise_error(ManagementQuestionnaire::Start::NotAvailable)
    end
  end

  describe "Part A and the scope gate" do
    it "goes from A03 straight to B01 COMPANY when company-wide is confirmed (R01)" do
      mq_through_part_a(session, mode: "COMPANY")

      expect(session.reload).to have_attributes(state: "B_IN_PROGRESS", cursor_question_id: "B01",
                                                scope_mode: "COMPANY", variant: "COMPANY",
                                                scope_ids: ["company:#{engagement.company_id}"],
                                                scope_status: "confirmed")
      expect(session.state_history.pluck("to")).to eq(%w[A_IN_PROGRESS B_IN_PROGRESS])
    end

    it "enters B01 DEPARTMENT with a stable department ID, whoever the respondent is (R02, R03)" do
      mq_through_part_a(session, mode: "DEPARTMENT", departments: ["Procurement"])

      dept = EngagementDepartment.find_by!(engagement: engagement, normalized_name: "procurement")
      expect(dept).to have_attributes(status: "proposed", source: "respondent")
      expect(session.reload).to have_attributes(variant: "DEPARTMENT", scope_ids: [dept.scope_id],
                                                scope_departments: [{ "id" => dept.scope_id, "name" => "Procurement" }])
      expect(session.current_answer("A03").scope_ids).to eq([dept.scope_id])
      expect(engagement.reload.departments_in_scope).to eq([])
    end

    it "uses the plural variant for several confirmed departments (R04)" do
      mq_through_part_a(session, mode: "DEPARTMENT", departments: %w[Finance Procurement])
      expect(session.reload).to have_attributes(variant: "DEPARTMENT_MULTI", scope_mode: "DEPARTMENT")
      expect(session.scope_ids.size).to eq(2)
    end

    it "waits in AWAITING_SCOPE, never B and never COMPANY, when A03 is skipped, undecided or incomplete (R05, R06)" do
      mq_commit(session, question_id: "A01")
      mq_commit(session, question_id: "A02")
      mq_commit(session, question_id: "A03", status: "skipped", raw: nil)
      expect(session.reload).to have_attributes(state: "AWAITING_SCOPE", awaiting_reason: "skipped",
                                                cursor_question_id: "A03", scope_mode: nil, variant: "COMMON")

      mq_commit(session, question_id: "A03", status: "unknown", raw: "Not sure, I'd like to discuss with Mjadi")
      expect(session.reload.awaiting_reason).to eq("undecided")

      mq_commit_a03(session, mode: "DEPARTMENT")
      expect(session.reload).to have_attributes(state: "AWAITING_SCOPE", awaiting_reason: "no_department_name")

      mq_commit_a03(session, mode: "COMPANY", confirmed: false)
      expect(session.reload.awaiting_reason).to eq("unconfirmed")

      mq_commit_a03(session, mode: "COMPANY")
      expect(session.reload).to have_attributes(state: "B_IN_PROGRESS", awaiting_reason: nil)
      expect(session.current_answer("A03").revision).to eq(5)
    end

    context "with a department-scoped engagement (R07, R08)" do
      let(:engagement) { mq_engagement(scope_type: "DEPARTMENT", departments: ["Procurement"]) }

      it "refuses to widen the boundary on the respondent's word, until authority is approved" do
        mq_through_part_a(session, mode: "COMPANY")
        expect(session.reload).to have_attributes(state: "AWAITING_SCOPE", awaiting_reason: "authority_pending",
                                                  authority_status: "pending")

        consultant = create(:consultant_user)
        ManagementQuestionnaire::ScopeAuthority.decide!(session: session, decision: "approved", actor: consultant,
                                                        reason: "Sponsor confirmed company-wide")
        expect(session.reload).to have_attributes(state: "B_IN_PROGRESS", scope_mode: "COMPANY",
                                                  authority_status: "approved", authority_decided_by_id: consultant.id)
      end

      it "keeps a rejected request waiting" do
        mq_through_part_a(session, mode: "DEPARTMENT", departments: %w[Procurement Finance])
        ManagementQuestionnaire::ScopeAuthority.decide!(session: session, decision: "rejected",
                                                        actor: create(:consultant_user))
        expect(session.reload).to have_attributes(state: "AWAITING_SCOPE", authority_status: "rejected")

        mq_commit_a03(session, mode: "DEPARTMENT", departments: %w[Procurement Finance])
        expect(session.reload.awaiting_reason).to eq("authority_rejected")

        mq_commit_a03(session, mode: "DEPARTMENT", departments: ["Procurement"])
        expect(session.reload).to have_attributes(state: "B_IN_PROGRESS", variant: "DEPARTMENT")
      end
    end
  end

  describe "answers" do
    before { mq_through_part_a(session) }

    it "stores raw text, selections with their labels, Other text and structured values separately (U04)" do
      result = mq_commit(session, question_id: "B01", raw: "We make steel doors.",
                                  selected: %w[B01.industry.manufacturing B01.industry.other],
                                  other: { "B01.industry.other" => "Fit-out" })
      answer = result.answer
      expect(answer).to have_attributes(raw_answer: "We make steel doors.", status: "answered", variant: "COMPANY",
                                        extraction_status: "not_run", input_channels: %w[text selection])
      expect(answer.selected_option_labels).to include("B01.industry.manufacturing" => "Manufacturing")
      expect(answer.other_text_by_option).to eq("B01.industry.other" => "Fit-out")
      expect(mq_catalog.answer_schema_errors(answer.to_contract)).to be_empty
    end

    it "is idempotent: a retried request returns the same revision and doesn't move the cursor twice (D04)" do
      first = mq_commit(session, question_id: "B01", request_id: "req-1")
      again = mq_commit(session, question_id: "B01", request_id: "req-1")

      expect(again.replayed).to be(true)
      expect(again.answer.id).to eq(first.answer.id)
      expect(session.answers.where(question_id: "B01").count).to eq(1)
      expect(session.reload.cursor_question_id).to eq("B02")
    end

    it "refuses an answer to a question that isn't on screen" do
      expect { mq_commit(session, question_id: "B05") }
        .to raise_error(ManagementQuestionnaire::Commit::Conflict) { |e| expect(e.code).to eq("not_current_question") }
    end

    it "makes a correction a new revision and keeps the old evidence unchanged (D10)" do
      first = mq_commit(session, question_id: "B01", raw: "Steel doors").answer
      ManagementQuestionnaire::Navigation.new(session.reload).back!
      second = mq_commit(session, question_id: "B01", raw: "Steel and aluminium doors").answer

      expect(second.revision).to eq(2)
      expect(first.reload).to have_attributes(raw_answer: "Steel doors", superseded_by_id: second.id)
      expect(session.current_answer("B01")).to eq(second)
      expect { first.update!(raw_answer: "edited") }.to raise_error(ActiveRecord::RecordInvalid)
    end

    it "refuses an invalid answer and writes nothing" do
      expect { mq_commit(session, question_id: "B01", raw: " ") }
        .to raise_error(ManagementQuestionnaire::Commit::Invalid)
      expect(session.answers.where(question_id: "B01")).to be_empty
      expect(session.reload.cursor_question_id).to eq("B01")
    end

    it "keeps drafts, cursor and version through pause and resume, and clears a draft once committed (D03)" do
      ManagementQuestionnaire::Drafts.save!(session: session, question_id: "B01",
                                            payload: { "raw_answer" => "half an answer", "ignored" => 1 })
      ManagementQuestionnaire::Navigation.new(session).pause!
      expect(session.reload.paused?).to be(true)

      ManagementQuestionnaire::Navigation.new(session).resume!
      expect(session.reload).to have_attributes(paused?: false, cursor_question_id: "B01", questionnaire_version: "3.2.0")
      expect(session.drafts.find_by(question_id: "B01").payload).to eq("raw_answer" => "half an answer")

      mq_commit(session, question_id: "B01")
      expect(session.drafts.where(question_id: "B01")).to be_empty
    end

    it "doesn't let Back jump ahead or into Part B before scope" do
      nav = ManagementQuestionnaire::Navigation.new(session.reload)
      expect { nav.go_to!("B05") }.to raise_error(ManagementQuestionnaire::Navigation::Refused)
      nav.go_to!("A02")
      expect(session.reload.cursor_question_id).to eq("A02")
    end
  end

  describe "the respondent registry (B14, B17, B24)" do
    before do
      mq_through_part_a(session)
      mq_commit(session, status: "skipped", raw: nil) until session.reload.cursor_question_id == "B11"
    end

    it "offers in B14 only the apps the respondent named, without waiting for extraction (U11)" do
      expect do
        mq_commit(session, question_id: "B11", raw: nil,
                           selected: %w[B11.core_apps.microsoft_dynamics_nav B11.core_apps.not_sure])
      end.to raise_error(ManagementQuestionnaire::Commit::Invalid) # "Not sure" is exclusive
      mq_commit(session, question_id: "B11", raw: nil,
                         selected: %w[B11.core_apps.microsoft_dynamics_nav B11.core_apps.other],
                         other: { "B11.core_apps.other" => "StockPro" },
                         structured: { "apps" => [{ "name" => "Label printer app" }] })
      mq_commit(session, question_id: "B12", raw: nil, selected: %w[B12.finance.no_separate_system],
                         structured: { "procurement" => ["Tradeshift"] })
      mq_commit(session, question_id: "B13", raw: nil, selected: %w[B13.everyday.excel])

      choices = ManagementQuestionnaire::Registry.new(session).choices_for("B14", "COMPANY")["hosting_updates"]
      expect(choices.pluck("name")).to eq(["Microsoft Dynamics NAV", "StockPro", "Label printer app", "Tradeshift",
                                           "Excel"])
      expect(session.registry_entries.pluck(:name)).not_to include("No separate system")

      nav = choices.first["ref_id"]
      result = mq_commit(session, question_id: "B14", raw: nil,
                                  structured: { "hosting_updates" => [{ "app_id" => { "ref_id" => nav }, "hosting" => "on_premises" }] })
      expect(result.answer.structured_input_values.dig("hosting_updates", 0, "app_id", "ref_id")).to eq(nav)
    end

    it "withdraws, never deletes, an entry a later revision stops naming" do
      mq_commit(session, question_id: "B11", raw: nil, selected: %w[B11.core_apps.sap])
      ManagementQuestionnaire::Navigation.new(session.reload).back!
      mq_commit(session, question_id: "B11", raw: nil, selected: %w[B11.core_apps.odoo])

      expect(session.registry_entries.pluck(:name, :status)).to contain_exactly(%w[SAP withdrawn], %w[Odoo active])
    end
  end

  describe "completion" do
    it "reaches AB_COMPLETE after B29 with sparse answers, freezes a snapshot and a pending profile, and no Part C (P01, R09)" do
      mq_through_part_a(session)
      order = []
      while session.reload.state == "B_IN_PROGRESS"
        order << session.cursor_question_id
        mq_commit(session, status: "skipped", raw: nil)
      end

      expect(order).to eq(mq_catalog.section_sequence("B"))
      expect(session).to have_attributes(state: "AB_COMPLETE", completed_at: be_present)
      snapshot = session.snapshot
      expect(snapshot.answer_ids.keys).to match_array(mq_catalog.sequence)
      expect(snapshot.payload["answers"].pluck("question_id")).to eq(mq_catalog.sequence)
      expect(snapshot.checksum).to eq(ManagementQuestionnaire::Snapshotter.checksum(snapshot.reload.payload))
      expect { snapshot.update!(variant: "DEPARTMENT") }.to raise_error(ActiveRecord::ReadOnlyRecord)
      expect(snapshot.profiles.sole).to have_attributes(status: "pending", payload: nil)
      expect(engagement.reload.status).to eq("KEY_PERSON_DISCOVERY")
      expect { mq_commit(session, question_id: "B29") }.to raise_error(ManagementQuestionnaire::Commit::Conflict)
    end
  end

  describe "changing scope after Part B started (R10)" do
    before do
      mq_through_part_a(session, mode: "DEPARTMENT", departments: ["Procurement"])
      mq_commit(session, question_id: "B01", raw: "We buy steel")
      ManagementQuestionnaire::Navigation.new(session.reload).go_to!("A03")
    end

    it "asks for confirmation, then starts a new revision keeping the old answers and copying none" do
      expect { mq_commit_a03(session, mode: "COMPANY") }
        .to raise_error(ManagementQuestionnaire::Commit::Conflict) { |e| expect(e.code).to eq("scope_change_requires_confirmation") }

      fresh = ManagementQuestionnaire::ScopeChange.call(
        session: session, a03_draft: { "selected_option_ids" => ["A03.mode.company"], "scope_confirmed" => true }
      )
      expect(session.reload).to have_attributes(state: "SUPERSEDED", superseded_at: be_present)
      expect(session.current_answer("B01").raw_answer).to eq("We buy steel")
      expect(fresh).to have_attributes(revision: 2, parent_session_id: session.id, state: "A_IN_PROGRESS",
                                       cursor_question_id: "A01")
      expect(fresh.answers).to be_empty
      expect(fresh.drafts.pluck(:question_id)).to contain_exactly("A01", "A02", "A03")
      expect(fresh.drafts.find_by(question_id: "A03").payload).not_to have_key("scope_confirmed")
    end

    it "treats a skipped, undecided or unconfirmed A03 in Part B as a scope change too" do
      [
        -> { mq_commit(session, question_id: "A03", status: "unknown", raw: "Not sure now") },
        -> { mq_commit(session, question_id: "A03", status: "skipped", raw: nil) },
        -> { mq_commit_a03(session, mode: "DEPARTMENT", departments: ["Procurement"], confirmed: false) }
      ].each do |attempt|
        expect(&attempt).to raise_error(ManagementQuestionnaire::Commit::Conflict)
      end
      expect(session.reload).to have_attributes(state: "B_IN_PROGRESS", variant: "DEPARTMENT")
    end

    it "lets the same scope be re-committed without a new session" do
      mq_commit_a03(session, mode: "DEPARTMENT", departments: ["procurement"])
      expect(session.reload).to have_attributes(state: "B_IN_PROGRESS", revision: 1, variant: "DEPARTMENT")
    end
  end
end
