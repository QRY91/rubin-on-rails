# frozen_string_literal: true

module RubinOnRails
  # The producer sits with the work.
  # Listens. Feels. Decides.
  class Producer
    attr_reader :session, :engine

    def initialize(session: Session.new, engine: Engine.new)
      @session = session
      @engine = engine
    end

    # Give direction. Start a take.
    # Pass a block for progress updates during long takes.
    def produce(direction, &progress)
      @session.start(direction)

      unless @engine.available?
        return {
          status: :no_engine,
          direction: direction,
          message: no_engine_message
        }
      end

      response = if block_given?
                   @engine.call_with_progress(
                     "Producer's direction: #{direction}",
                     system: Engine::PERFORMER_PROMPT,
                     &progress
                   )
                 else
                   @engine.call(
                     "Producer's direction: #{direction}",
                     system: Engine::PERFORMER_PROMPT
                   )
                 end
      return { status: :error, direction: direction, message: 'The performer went silent. Try again.' } unless response

      created = write_files(response)
      {
        status: :produced,
        direction: direction,
        files: created,
        message: "The take is ready. #{created.length} files recorded. Run `rubin listen` to hear it back."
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
    def strip(&progress)
      return { status: :silent, message: 'Nothing to strip. The silence is already here.' } unless @session.exists?
      return { status: :no_engine, message: no_engine_message } unless @engine.available?

      current_files = @session.read_files
      return { status: :silent, message: 'No files to strip. The silence is already here.' } if current_files.empty?

      @session.add_note('Producer called for simplification.')
      response = if block_given?
                   @engine.call_with_progress(current_files, system: Engine::SIMPLIFY_PROMPT, &progress)
                 else
                   @engine.call(current_files, system: Engine::SIMPLIFY_PROMPT)
                 end
      unless response
        return {
          status: :error,
          message: 'The performer went silent on the retake. Try again.'
        }
      end

      created = write_files(response)
      {
        status: :stripped,
        message: 'Stripped back. Listen again — does it still have the feeling?',
        files: created,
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

      result = {
        status: :feeling,
        checks: checks,
        passing: passing.length,
        total: checks.length,
        verdict: passing.length == checks.length ? 'This feels done.' : 'Almost. Keep going.'
      }

      # Ask the performer for a vibe read too, if available.
      if @engine.available? && @session.file_count.positive?
        current_files = @session.read_files
        vibe = @engine.call(current_files, system: Engine::VIBE_PROMPT)
        result[:producer_notes] = vibe if vibe
      end

      result
    end

    # Clear everything. Fresh take.
    def silence
      @session.clear
      { status: :silence, message: 'Clean slate. The best ideas come from nothing.' }
    end

    private

    def no_engine_message
      'No performer available. Set ANTHROPIC_API_KEY or install the Claude Code CLI.'
    end

    def write_files(response)
      parsed = Engine.parse_files(response)

      if parsed.empty? && response && !response.strip.empty?
        debug_path = File.join(RubinOnRails.root, '.rubin_session', 'last_raw_response.txt')
        FileUtils.mkdir_p(File.dirname(debug_path))
        File.write(debug_path, response)
      end

      created = []

      parsed.each do |file|
        filepath = File.expand_path(file[:path], RubinOnRails.root)
        FileUtils.mkdir_p(File.dirname(filepath))
        File.write(filepath, file[:content])
        @session.record_file(filepath, describe_file(filepath))
        created << filepath
      end

      created
    end

    # Let the filename tell the story.
    def describe_file(filepath)
      ext = File.extname(filepath)
      name = File.basename(filepath, ext)
      case ext
      when '.rb' then "#{name} — ruby source"
      when '.sh' then "#{name} — shell script"
      when '.yml', '.yaml' then "#{name} — configuration"
      when '.md' then "#{name} — documentation"
      else name
      end
    end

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
