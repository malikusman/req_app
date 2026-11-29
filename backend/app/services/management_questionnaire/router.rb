# frozen_string_literal: true

module ManagementQuestionnaire
  # Which question comes next. Platform-owned and deterministic (implementation
  # guide §1): read from the pinned configuration's section sequences, never
  # derived from sorted IDs and never chosen by a model.
  #
  #   A01 → A02 → A03 → [scope gate] → B01 … B04 → B30 → B05 … B29 → AB_COMPLETE
  class Router
    COMPLETE = "AB_COMPLETE"
    SCOPE_GATE = :scope_gate

    def initialize(catalog)
      @catalog = catalog
      @a = catalog.section_sequence("A")
      @b = catalog.section_sequence("B")
    end

    def first_question = @a.first
    def part_a?(question_id) = @a.include?(question_id)
    def part_b?(question_id) = @b.include?(question_id)
    def scope_gate_question = @catalog.routing.fetch("scope_gate")
    def ordered = @a + @b

    # What follows a committed answer to question_id: another question ID, the
    # scope gate (after A03), or AB_COMPLETE (after B29). Part C is never next.
    def next_after(question_id)
      return SCOPE_GATE if question_id == scope_gate_question
      return @catalog.routing.fetch("next_after_b") if question_id == @b.last

      seq = part_a?(question_id) ? @a : @b
      idx = seq.index(question_id) or raise Catalog::Error, "#{question_id} is not in the sequence"
      seq.fetch(idx + 1)
    end

    def first_b = @catalog.routing.fetch("next_after_a")

    # Position within its own part: "Question 1 of 3" in A, "Question 1 of 30" in B.
    def progress(question_id)
      seq = part_a?(question_id) ? @a : @b
      { "section" => part_a?(question_id) ? "A" : "B", "index" => seq.index(question_id) + 1, "total" => seq.size }
    end

    # Questions before question_id in the full order (for Back).
    def previous(question_id)
      idx = ordered.index(question_id)
      idx&.positive? ? ordered[idx - 1] : nil
    end

    def index(question_id) = ordered.index(question_id)
  end
end
