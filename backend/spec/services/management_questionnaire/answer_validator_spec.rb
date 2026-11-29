# frozen_string_literal: true

require "rails_helper"

# Ports reference_checks.py validate_answer() and adds the status rules
# (acceptance D01, U02–U06).
RSpec.describe ManagementQuestionnaire::AnswerValidator do
  def validate(question_id, variant: "DEPARTMENT", scope_mode: "DEPARTMENT", status: "answered", raw: "We use NAV.",
               selected: [], other: {}, structured: {}, clarification: false, refs: {})
    v = described_class.new(
      catalog: mq_catalog, question_id: question_id, variant: variant, scope_mode: scope_mode, registry_refs: refs,
      input: { "status" => status, "raw_answer" => raw, "selected_option_ids" => selected,
               "other_text_by_option" => other, "structured_input_values" => structured,
               "clarification_used" => clarification }
    )
    [v.valid?, v.errors]
  end

  it "accepts text only and every no-content status on every question and variant" do
    mq_catalog.config["questions"].each do |q|
      q["variants"].each_key do |variant|
        mode = variant == "COMMON" ? nil : variant.sub("_MULTI", "")
        %w[answered partial].each do |status|
          expect(validate(q["id"], variant: variant, scope_mode: mode, status: status).first).to be(true)
        end
        %w[skipped unknown not_applicable].each do |status|
          expect(validate(q["id"], variant: variant, scope_mode: mode, status: status, raw: nil).first).to be(true)
        end
      end
    end
  end

  it "accepts selections alone, with no text (U03)" do
    expect(validate("B11", raw: nil, selected: ["B11.core_apps.sap"]).first).to be(true)
  end

  it "refuses a blank answer saved as answered or partial, and content saved as skipped (D01)" do
    expect(validate("B11", raw: "  ").last).to include(/use Skip/)
    expect(validate("B11", status: "partial", raw: nil).first).to be(false)
    expect(validate("B11", status: "skipped").last).to include(/skipped question can't carry/)
    expect(validate("B11", status: "unknown", raw: "No idea who runs it").first).to be(true)
    expect(validate("B11", status: "maybe").first).to be(false)
  end

  it "keeps Other text against its own option (U04)" do
    ok, = validate("B11", selected: %w[B11.core_apps.microsoft_dynamics_nav B11.core_apps.other],
                          other: { "B11.core_apps.other" => "Custom stock system" })
    expect(ok).to be(true)
    expect(validate("B11", other: { "B11.core_apps.other" => "Not selected" }).last).to include(/isn't selected/)
  end

  it "refuses an exclusive option combined with another in its group (U05)" do
    ok, errors = validate("B11", selected: %w[B11.core_apps.microsoft_dynamics_nav B11.core_apps.no_dedicated_core_system])
    expect(ok).to be(false)
    expect(errors.join).to include("can't be combined")
  end

  it "caps B06 and B28 at three choices (U06)" do
    ids = mq_catalog.variant("B06", "DEPARTMENT")["choice_groups"].first["options"].pluck("id")
    expect(validate("B06", selected: ids.first(3)).first).to be(true)
    expect(validate("B06", selected: ids.first(4)).last).to include(/at most 3/)
    ids28 = mq_catalog.variant("B28", "COMPANY")["choice_groups"].first["options"].pluck("id")
    expect(validate("B28", variant: "COMPANY", scope_mode: "COMPANY", selected: ids28.first(4)).first).to be(false)
  end

  it "refuses an option from another scope's variant (U07)" do
    expect(validate("B01", selected: ["B01.industry.manufacturing"]).last.join).to include("Unknown option")
  end

  it "refuses department fields and suggestions in a company-wide A03 (hidden fields)" do
    ok, = validate("A03", variant: "COMMON", scope_mode: "COMPANY", selected: ["A03.mode.company"],
                          structured: { "selected_functions" => [{ "name" => "HR" }] })
    expect(ok).to be(false)
    ok, = validate("A03", variant: "COMMON", scope_mode: "COMPANY",
                          selected: %w[A03.mode.company A03.department_suggestions.hr])
    expect(ok).to be(false)
  end

  it "accepts a department name in a department-level A03 and requires it on every row" do
    ok, = validate("A03", variant: "COMMON", scope_mode: "DEPARTMENT", selected: ["A03.mode.department"],
                          structured: { "selected_functions" => [{ "name" => "Finance" }] })
    expect(ok).to be(true)
    ok, errors = validate("A03", variant: "COMMON", scope_mode: "DEPARTMENT", selected: ["A03.mode.department"],
                                 structured: { "selected_functions" => [{ "name" => "", "parent_unit" => "Ops" }] })
    expect(ok).to be(false)
    expect(errors.join).to include("Actual department name is needed")
  end

  it "allows only one A03 mode" do
    ok, = validate("A03", variant: "COMMON", scope_mode: nil, selected: %w[A03.mode.company A03.mode.department])
    expect(ok).to be(false)
  end

  it "checks the country against the supplied ISO list (A02)" do
    expect(validate("A02", variant: "COMMON", scope_mode: nil,
                           structured: { "headquarters_country_code" => "AE" }).first).to be(true)
    expect(validate("A02", variant: "COMMON", scope_mode: nil,
                           structured: { "headquarters_country_code" => "Dubai" }).first).to be(false)
  end

  it "refuses a clarification on B29 (max 0)" do
    expect(validate("B29", clarification: true).last).to include(/No clarification/)
  end

  it "accepts only references to this respondent's own registry (B14)" do
    rows = ->(ref) { { "hosting_updates" => [{ "app_id" => ref, "hosting" => "cloud" }] } }
    expect(validate("B14", structured: rows.call({ "entered_name" => "NAV" })).first).to be(true)
    expect(validate("B14", structured: rows.call({ "ref_id" => "reg_x" }), refs: { "reg_x" => "apps" }).first).to be(true)
    expect(validate("B14", structured: rows.call({ "ref_id" => "reg_y" })).last.join).to include("isn't one you named")
    expect(validate("B14", structured: rows.call({ "ref_id" => "reg_d" }), refs: { "reg_d" => "data_sources" }).first)
      .to be(false)
  end
end
