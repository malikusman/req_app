# frozen_string_literal: true

module ManagementQuestionnaire
  # Decides, after A03, whether the respondent may enter Part B and with which
  # scope and variant (implementation guide §1, acceptance R01–R08).
  #
  # Part B is entered only when the mode was chosen explicitly, a department
  # scope names real, distinct departments, the respondent confirmed it, it lies
  # within the boundary engagement administration assigned, and any authority
  # it needs has been granted. Anything else waits in AWAITING_SCOPE. There is
  # no default scope and a job title never decides one.
  class ScopeGate
    Result = Struct.new(:open, :mode, :department_names, :variant, :awaiting_reason, :authority_needed,
                        keyword_init: true) do
      def open? = open
    end

    MODE_OPTIONS = { "A03.mode.company" => "COMPANY", "A03.mode.department" => "DEPARTMENT" }.freeze

    # answer: the committed A03 Answer. confirmed: the respondent's explicit
    # confirmation of the scope summary. authority_status: the session's.
    def self.evaluate(answer:, confirmed:, boundary:, authority_status:)
      new(answer, confirmed, boundary, authority_status).evaluate
    end

    # The mode the A03 selection asks for, if exactly one was chosen.
    def self.mode_from(selected_option_ids)
      modes = Array(selected_option_ids).filter_map { |id| MODE_OPTIONS[id] }.uniq
      modes.size == 1 ? modes.first : nil
    end

    def self.department_names_from(structured_input_values)
      Array((structured_input_values || {})["selected_functions"]).map { |row| row.is_a?(Hash) ? row["name"].to_s.squish : "" }
    end

    def initialize(answer, confirmed, boundary, authority_status)
      @answer = answer
      @confirmed = confirmed
      @boundary = boundary || {}
      @authority_status = authority_status
    end

    def evaluate
      return wait("skipped") if @answer.status == "skipped"
      return wait("undecided") if %w[unknown not_applicable].include?(@answer.status)

      mode = self.class.mode_from(@answer.selected_option_ids)
      return wait("no_mode") unless mode

      names = mode == "DEPARTMENT" ? self.class.department_names_from(@answer.structured_input_values) : []
      if mode == "DEPARTMENT"
        return wait("no_department_name", mode: mode) if names.empty? || names.any?(&:blank?)
        return wait("duplicate_department", mode: mode) if names.map(&:downcase).uniq.size != names.size
      end
      return wait("unconfirmed", mode: mode, names: names) unless @confirmed

      unless within_boundary?(mode, names)
        return wait("authority_rejected", mode: mode, names: names) if @authority_status == "rejected"
        unless @authority_status == "approved"
          return wait("authority_pending", mode: mode, names: names, authority_needed: true)
        end
      end

      Result.new(open: true, mode: mode, department_names: names, variant: variant_for(mode, names),
                 authority_needed: false)
    end

    private

    def wait(reason, mode: nil, names: [], authority_needed: false)
      Result.new(open: false, mode: mode, department_names: names, variant: "COMMON", awaiting_reason: reason,
                 authority_needed: authority_needed)
    end

    def variant_for(mode, names)
      return "COMPANY" if mode == "COMPANY"

      names.size == 1 ? "DEPARTMENT" : "DEPARTMENT_MULTI"
    end

    # Containment only. A COMPANY boundary holds the whole company or any of its
    # departments; a DEPARTMENT boundary holds only its own departments. Whether
    # narrowing a company-wide contract changes what was agreed commercially is a
    # business decision left open (docs/MANAGEMENT_DISCOVERY_V32_ARCHITECTURE.md §7).
    def within_boundary?(mode, names)
      case @boundary["mode"]
      when "COMPANY" then true
      when "DEPARTMENT"
        allowed = Array(@boundary["department_names"]).map { |n| EngagementDepartment.normalize(n) }
        mode == "DEPARTMENT" && names.all? { |n| allowed.include?(EngagementDepartment.normalize(n)) }
      else false
      end
    end
  end
end
