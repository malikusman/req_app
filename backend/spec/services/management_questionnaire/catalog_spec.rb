# frozen_string_literal: true

require "rails_helper"

# The pinned v3.2 configuration, loaded unchanged (reference_checks.py
# test_configuration_integrity, test_schema_documents).
RSpec.describe ManagementQuestionnaire::Catalog do
  subject(:catalog) { described_class.fetch("3.2.0") }

  let(:config) { catalog.config }

  it "has 33 fixed questions in the configured order, positions 1 to 33" do
    expect(catalog.sequence.size).to eq(33)
    expect(config["questions"].pluck("id")).to eq(catalog.sequence)
    expect(config["questions"].pluck("position")).to eq((1..33).to_a)
    expect(catalog.section_sequence("A")).to eq(%w[A01 A02 A03])
    expect(catalog.section_sequence("B")).to eq(%w[B01 B02 B03 B04 B30] + (5..29).map { |i| format("B%02d", i) })
  end

  it "gives Part A only COMMON and Part B exactly COMPANY, DEPARTMENT and DEPARTMENT_MULTI" do
    config["questions"].each do |q|
      expected = q["id"].start_with?("A") ? %w[COMMON] : %w[COMPANY DEPARTMENT DEPARTMENT_MULTI]
      expect(q["variants"].keys).to match_array(expected), q["id"]
      expect(q["allow_free_text"]).to be(true)
      expect(q["allow_voice"]).to be(true)
    end
  end

  it "keeps every option ID unique within a variant and its label stable across variants" do
    labels = {}
    config["questions"].each do |q|
      q["variants"].each_value do |v|
        expect(v["wording"]).to be_present
        ids = v["choice_groups"].flat_map { |g| g["options"].pluck("id") }
        expect(ids).to eq(ids.uniq)
        v["choice_groups"].each do |g|
          expect(g["optional"]).to be(true)
          expect(q["capture_fields"]).to include(g["capture_target"])
          g["options"].each { |o| expect(labels[o["id"]] ||= o["label"]).to eq(o["label"]) }
        end
        v["structured_inputs"].each { |f| expect(q["capture_fields"]).to include(f["capture_target"]) }
      end
    end
  end

  it "keeps Part C disabled" do
    expect(catalog.part_c_enabled?).to be(false)
    expect(config.dig("part_c", "generation_allowed")).to be(false)
    expect(catalog.routing["next_after_b"]).to eq("AB_COMPLETE")
  end

  it "has no choices or prompts on B29 and no clarification there" do
    expect(catalog.variant("B29", "COMPANY")["choice_groups"]).to be_empty
    expect(catalog.variant("B29", "COMPANY")["thinking_prompts"]).to be_empty
    expect(catalog.question("B29").dig("clarification", "max")).to eq(0)
  end

  it "loads valid Draft 2020-12 answer and profile schemas" do
    dir = described_class::ROOT.join("mjadi.management_onboarding/3.2.0")
    %w[answer.schema.json profile.schema.json].each do |name|
      expect(JSONSchemer.valid_schema?(JSON.parse(dir.join(name).read))).to be(true), name
    end
  end

  it "refuses an unknown version" do
    expect { described_class.fetch("3.1") }.to raise_error(described_class::Error)
  end

  it "refuses files that no longer match their checksums" do
    Dir.mktmpdir do |tmp|
      root = Pathname(tmp)
      target = root.join("mjadi.management_onboarding/3.2.0")
      FileUtils.mkdir_p(target)
      FileUtils.cp_r(Dir[described_class::ROOT.join("mjadi.management_onboarding/3.2.0/*")], target)
      File.write(target.join("questionnaire.json"), File.read(target.join("questionnaire.json")).sub("B01", "B99"))
      expect { described_class.new("3.2.0", root: root) }.to raise_error(described_class::Error, /SHA256SUMS/)
    end
  end

  it "supplies the ISO country list" do
    expect(catalog.country_codes).to include("AE", "SA", "GB")
    expect(catalog.countries.size).to be > 200
  end

  it "picks section transition text by variant" do
    expect(catalog.transition_text("B01", "COMPANY")).to start_with("I will now ask you about the business")
    expect(catalog.transition_text("B01", "DEPARTMENT_MULTI")).to include("selected departments")
    expect(catalog.transition_text("B21", "DEPARTMENT")).to include("own working responsibilities")
    expect(catalog.transition_text("B02", "COMPANY")).to be_nil
  end
end
