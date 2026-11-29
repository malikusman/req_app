# frozen_string_literal: true

require "digest"
require "json_schemer"

module ManagementQuestionnaire
  # One pinned version of the client's questionnaire, loaded unchanged from
  # config/questionnaires/<questionnaire_id>/<version>/. The JSON is imported,
  # never transcribed: wording, IDs, order, options and controls all come from it.
  #
  # Every file is checked against SHA256SUMS on load, so a version that has been
  # edited in place fails loudly instead of changing what stored answers meant.
  class Catalog
    class Error < StandardError; end

    ROOT = Rails.root.join("config/questionnaires")
    FILES = %w[questionnaire.json answer.schema.json profile.schema.json countries.iso3166.json].freeze

    @cache = {}
    @mutex = Mutex.new

    class << self
      def fetch(version)
        version = version.to_s
        raise Error, "Unsupported questionnaire version #{version.inspect}" unless SUPPORTED_VERSIONS.include?(version)

        @mutex.synchronize { @cache[version] ||= new(version) }
      end

      def reset! = @mutex.synchronize { @cache.clear }
    end

    attr_reader :version, :config

    def initialize(version, root: ROOT)
      @version = version
      @dir = root.join(QUESTIONNAIRE_ID, version)
      verify_checksums!
      @config = read_json("questionnaire.json")
      raise Error, "questionnaire.json declares #{@config['version']}, not #{version}" if @config["version"] != version

      @questions = @config.fetch("questions").index_by { |q| q["id"] }.freeze
    end

    def questionnaire_id = config["questionnaire_id"]
    def sequence = config.fetch("sequence")
    def section_sequence(section) = config.fetch("section_sequences").fetch(section)
    def routing = config.fetch("routing")
    def answer_statuses = config.fetch("answer_statuses")
    def part_c_enabled? = config.dig("part_c", "enabled") == true
    def question?(id) = @questions.key?(id)

    def question(id)
      @questions.fetch(id) { raise Error, "Unknown question #{id.inspect}" }
    end

    # The wording, choices and controls a respondent sees for this question in
    # this variant. Part A has only COMMON; Part B never has COMMON.
    def variant(question_id, variant_name)
      question(question_id).fetch("variants").fetch(variant_name) do
        raise Error, "#{question_id} has no #{variant_name} variant"
      end
    end

    # Text shown when a section starts in the given variant (B01, B21).
    def transition_text(question_id, variant_name)
      texts = config.fetch("section_transitions", {})[question_id] or return nil
      texts[variant_name] || texts["all"] || (variant_name == "DEPARTMENT_MULTI" ? texts["DEPARTMENT"] : nil)
    end

    def countries = @countries ||= read_json("countries.iso3166.json").fetch("countries").freeze
    def country_codes = @country_codes ||= countries.to_set { |c| c["id"] }

    # Problems with a committed answer document, as answer.schema.json sees them.
    # Empty when it conforms.
    def answer_schema_errors(document) = schema_errors(answer_schemer, document)
    def profile_schema_errors(document) = schema_errors(profile_schemer, document)

    private

    def schema_errors(schemer, document)
      schemer.validate(document).map do |e|
        pointer = e["data_pointer"].presence || "/"
        "#{pointer}: #{e['error']}"
      end.to_a
    end

    def answer_schemer
      @answer_schemer ||= JSONSchemer.schema(read_json("answer.schema.json"), format: true)
    end

    def profile_schemer
      @profile_schemer ||= JSONSchemer.schema(read_json("profile.schema.json"), format: true)
    end

    def read_json(name) = JSON.parse(@dir.join(name).read(encoding: "UTF-8"))

    def verify_checksums!
      sums = @dir.join("SHA256SUMS")
      raise Error, "No questionnaire #{QUESTIONNAIRE_ID} #{version} at #{@dir}" unless sums.exist?

      expected = sums.read.lines.to_h do |line|
        digest, name = line.strip.split(/\s+/, 2)
        [name.delete_prefix("*"), digest]
      end
      FILES.each do |name|
        actual = Digest::SHA256.file(@dir.join(name)).hexdigest
        raise Error, "#{name} for #{version} does not match SHA256SUMS" unless expected[name] == actual
      end
    end
  end
end
