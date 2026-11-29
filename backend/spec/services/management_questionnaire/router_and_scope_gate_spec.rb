# frozen_string_literal: true

require "rails_helper"

RSpec.describe ManagementQuestionnaire::Router do
  subject(:router) { described_class.new(mq_catalog) }

  it "walks A01 → A02 → A03, then the scope gate" do
    expect(router.next_after("A01")).to eq("A02")
    expect(router.next_after("A02")).to eq("A03")
    expect(router.next_after("A03")).to eq(described_class::SCOPE_GATE)
    expect(router.first_b).to eq("B01")
  end

  it "puts B30 fifth in Part B, after B04, and ends at AB_COMPLETE after B29 (R09)" do
    walk = ["B01"]
    walk << router.next_after(walk.last) until walk.last == "AB_COMPLETE"
    expect(walk.first(6)).to eq(%w[B01 B02 B03 B04 B30 B05])
    expect(walk[-2..]).to eq(%w[B29 AB_COMPLETE])
    expect(walk.size).to eq(31)
    expect(walk).not_to eq(walk.sort)
  end

  it "reports progress within its own part" do
    expect(router.progress("A02")).to eq("section" => "A", "index" => 2, "total" => 3)
    expect(router.progress("B30")).to eq("section" => "B", "index" => 5, "total" => 30)
  end
end

# reference_checks.py route(): only an explicit, confirmed, authorised scope opens Part B.
RSpec.describe ManagementQuestionnaire::ScopeGate do
  def a03(status: "answered", mode: nil, names: nil)
    selected = { "COMPANY" => ["A03.mode.company"], "DEPARTMENT" => ["A03.mode.department"] }.fetch(mode, [])
    structured = names ? { "selected_functions" => names.map { |n| { "name" => n } } } : {}
    Struct.new(:status, :selected_option_ids, :structured_input_values).new(status, selected, structured)
  end

  def gate(answer, confirmed: true, boundary: { "mode" => "COMPANY" }, authority: "not_required")
    described_class.evaluate(answer: answer, confirmed: confirmed, boundary: boundary, authority_status: authority)
  end

  it "opens COMPANY, DEPARTMENT and DEPARTMENT_MULTI" do
    expect(gate(a03(mode: "COMPANY")).to_h).to include(open: true, variant: "COMPANY")
    expect(gate(a03(mode: "DEPARTMENT", names: ["Procurement"])).to_h).to include(open: true, variant: "DEPARTMENT")
    expect(gate(a03(mode: "DEPARTMENT", names: %w[Finance Procurement])).variant).to eq("DEPARTMENT_MULTI")
  end

  it "waits when the scope is missing, blank, duplicated, unconfirmed, skipped or undecided (R05, R06)" do
    {
      a03 => "no_mode",
      a03(mode: "DEPARTMENT") => "no_department_name",
      a03(mode: "DEPARTMENT", names: [" "]) => "no_department_name",
      a03(mode: "DEPARTMENT", names: %w[HR hr]) => "duplicate_department",
      a03(status: "skipped") => "skipped",
      a03(status: "unknown", mode: "COMPANY") => "undecided"
    }.each do |answer, reason|
      result = gate(answer)
      expect(result.open?).to be(false)
      expect(result.awaiting_reason).to eq(reason)
      expect(result.variant).to eq("COMMON")
    end
    expect(gate(a03(mode: "COMPANY"), confirmed: false).awaiting_reason).to eq("unconfirmed")
  end

  it "never defaults to COMPANY" do
    expect(gate(a03(mode: nil)).mode).to be_nil
  end

  context "with a department-scoped engagement (R07, R08)" do
    let(:boundary) { { "mode" => "DEPARTMENT", "department_names" => %w[Procurement] } }

    it "opens for a department inside the boundary, case-insensitively" do
      expect(gate(a03(mode: "DEPARTMENT", names: ["procurement"]), boundary: boundary).open?).to be(true)
    end

    it "waits for authority when the request widens the boundary, and stays shut when refused" do
      wider = a03(mode: "COMPANY")
      expect(gate(wider, boundary: boundary).to_h).to include(open: false, awaiting_reason: "authority_pending",
                                                              authority_needed: true)
      expect(gate(a03(mode: "DEPARTMENT", names: %w[Procurement Finance]), boundary: boundary).awaiting_reason)
        .to eq("authority_pending")
      expect(gate(wider, boundary: boundary, authority: "rejected").awaiting_reason).to eq("authority_rejected")
      expect(gate(wider, boundary: boundary, authority: "approved").open?).to be(true)
    end
  end

  it "treats a missing boundary as no authority" do
    expect(gate(a03(mode: "COMPANY"), boundary: {}).awaiting_reason).to eq("authority_pending")
  end
end
