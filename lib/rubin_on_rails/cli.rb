# frozen_string_literal: true

module RubinOnRails
  # The interface between the producer and the session.
  # Keep it simple. No frameworks. Just conversation.
  class CLI
    COMMANDS = %w[produce listen strip feel silence help version].freeze

    def initialize(args = ARGV)
      @command = args[0]
      @args = args[1..]
      @producer = Producer.new
    end

    def run
      if @command.nil? || !COMMANDS.include?(@command)
        print_help
        return @command.nil? ? 0 : 1
      end

      send(@command.to_sym)
    end

    private

    def produce
      direction = @args&.join(' ')
      if direction.nil? || direction.strip.empty?
        puts '  Give me a direction.'
        puts '  Usage: rubin produce "build something minimal"'
        return 1
      end

      puts
      print '  Producing.'
      $stdout.flush
      result = @producer.produce(direction) { print '.'; $stdout.flush }
      puts
      puts

      if result[:files]&.any?
        result[:files].each { |f| puts "  Created: #{f}" }
        puts
      end

      puts "  #{result[:message]}"
      puts
      0
    end

    def listen
      result = @producer.listen
      puts

      if result[:status] == :silent
        puts "  #{result[:message]}"
        puts
        return 0
      end

      puts "  Current session: #{result[:file_count]} files, #{result[:total_lines]} lines total."
      puts
      if result[:summary] && !result[:summary].empty?
        puts result[:summary]
        puts
      end
      puts "  Direction: #{result[:direction]}" if result[:direction]
      puts
      0
    end

    def strip
      puts
      print '  Stripping back.'
      $stdout.flush
      result = @producer.strip { print '.'; $stdout.flush }
      puts
      puts
      puts "  #{result[:message]}"

      if result[:files]&.any?
        puts
        result[:files].each { |f| puts "  Rewrote: #{f}" }
      end

      if result[:file_count]
        puts
        puts "  Current state: #{result[:file_count]} files, #{result[:total_lines]} lines."
      end
      puts
      0
    end

    def feel
      result = @producer.feel
      puts

      if result[:status] == :empty
        puts "  #{result[:message]}"
        puts
        return 0
      end

      puts '  Vibe check:'
      result[:checks].each do |check|
        mark = check[:pass] ? "\u2713" : "\u2717"
        puts "  #{mark} #{check[:note]}"
      end
      puts
      puts "  #{result[:verdict]}"

      if result[:producer_notes]
        puts
        puts '  Producer notes:'
        result[:producer_notes].each_line { |line| puts "  #{line}" }
      end
      puts
      0
    end

    def silence
      result = @producer.silence
      puts
      puts "  #{result[:message]}"
      puts
      0
    end

    def help
      print_help
      0
    end

    def version
      puts "  rubin #{RubinOnRails::VERSION}"
      0
    end

    def print_help
      puts
      puts "  rubin — you don't need to play the instrument."
      puts
      puts '  Commands:'
      puts '    produce <direction>   Start a session. Give direction.'
      puts "    listen                Hear back what's been created."
      puts '    strip                 Simplify. Take something away.'
      puts '    feel                  Vibe check the current state.'
      puts '    silence               Clear the session. Start fresh.'
      puts '    version               Print version.'
      puts "    help                  You're looking at it."
      puts
    end
  end
end
