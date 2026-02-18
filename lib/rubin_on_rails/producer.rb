# frozen_string_literal: true

module RubinOnRails
  # The producer sits with the work.
  # Listens. Feels. Decides.
  class Producer
    attr_reader :session

    def initialize(session = Session.new)
      @session = session
    end

    # Give direction. Start a take.
    def produce(direction)
      @session.start(direction)
      {
        status: :producing,
        direction: direction,
        message: 'Session started. The direction is set. Now the work begins.'
      }
    end

    # Hear it back. What do we have?
    def listen
      unless @session.exists?
        return { status: :silent, message: 'Nothing to listen to yet. Run `rubin produce` to start a session.' }
      end

      {
        status: :listening,
        file_count: @session.file_count,
        total_lines: @session.total_lines,
        summary: @session.summary,
        direction: @session.direction
      }
    end

    # Take something away. Simplify.
    def strip
      return { status: :silent, message: 'Nothing to strip. The silence is already here.' } unless @session.exists?

      @session.add_note('Producer called for simplification.')
      {
        status: :stripping,
        message: 'Look at what you have. What can you remove and still keep the feeling?',
        file_count: @session.file_count,
        total_lines: @session.total_lines
      }
    end

    # Vibe check. Does this feel right?
    def feel
      unless @session.exists?
        return { status: :empty, message: "There's nothing here yet. That's okay. Start when you're ready." }
      end

      checks = vibe_checks
      passing = checks.select { |c| c[:pass] }

      {
        status: :feeling,
        checks: checks,
        passing: passing.length,
        total: checks.length,
        verdict: passing.length == checks.length ? 'This feels done.' : 'Almost. Keep going.'
      }
    end

    # Clear everything. Fresh take.
    def silence
      @session.clear
      { status: :silence, message: 'Clean slate. The best ideas come from nothing.' }
    end

    private

    def vibe_checks
      lines = @session.total_lines
      file_count = @session.file_count

      [
        {
          name: 'Minimal line count',
          pass: lines < 100,
          note: lines < 100 ? 'Under 100 lines. Rick would approve.' : "#{lines} lines. Can you say it in fewer?"
        },
        {
          name: 'Few files',
          pass: file_count <= 5,
          note: if file_count <= 5
                  "#{file_count} files. Focused."
                else
                  "#{file_count} files. That's a lot of voices in the room."
                end
        },
        {
          name: 'Has direction',
          pass: !@session.direction.nil?,
          note: @session.direction ? 'Direction is clear.' : 'No direction set. What are we making?'
        },
        {
          name: 'Does one thing',
          pass: file_count.positive? && file_count <= 3,
          note: file_count <= 3 ? 'It does one thing.' : 'Is it trying to do too much?'
        }
      ]
    end
  end
end
