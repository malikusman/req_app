# frozen_string_literal: true

module ManagementQuestionnaire
  # Back, pause and resume. Moving back never changes or deletes an answer; the
  # respondent sees what they committed and may commit a new revision. The
  # cursor can only go to a question already reached, never ahead of the
  # platform's sequence.
  class Navigation
    class Refused < StandardError; end

    def initialize(session)
      @session = session
      @router = Router.new(session.catalog)
    end

    def go_to!(question_id)
      raise Refused, "This questionnaire is no longer open." unless @session.open?
      raise Refused, "Unknown question." unless @session.catalog.question?(question_id)
      raise Refused, "Part B hasn't started yet." if @router.part_b?(question_id) && !@session.in_part_b?
      raise Refused, "You haven't reached that question yet." unless reached?(question_id)

      @session.update!(cursor_question_id: question_id, last_activity_at: Time.current)
    end

    def back!
      previous = @router.previous(@session.cursor_question_id)
      raise Refused, "This is the first question." unless previous

      go_to!(previous)
    end

    # Save & pause: the cursor, drafts and clarification counts stay as they are.
    def pause!
      raise Refused, "This questionnaire is no longer open." unless @session.open?

      @session.update!(paused_at: Time.current, last_activity_at: Time.current)
    end

    def resume!
      @session.update!(paused_at: nil, last_activity_at: Time.current) if @session.paused?
      @session
    end

    private

    # Reached: answered already, or the first unanswered question in order.
    def reached?(question_id)
      answered = @session.answers.current.pluck(:question_id)
      return true if answered.include?(question_id)

      @router.ordered.find { |id| !answered.include?(id) } == question_id || question_id == @session.cursor_question_id
    end
  end
end
