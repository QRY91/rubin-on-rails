# frozen_string_literal: true

require 'open3'
require 'net/http'
require 'json'
require 'uri'

module RubinOnRails
  # The performer. You give it direction, it plays.
  # Tries Claude Code CLI first, falls back to the API.
  class Engine
    FILE_MARKER = %r{\[FILE: (.+?)\]\n(.*?)\[/FILE\]}m

    PERFORMER_PROMPT = <<~PROMPT
      You are a performer in a recording session. The producer gives direction, you perform.

      Rules:
      - Write minimal code. Strip away everything unnecessary.
      - You do NOT write files to disk. You do NOT use tools. You output text only.
      - Output ONLY file blocks in this exact format. No markdown fences. No backticks. No explanation.
        [FILE: path/to/file.rb]
        file contents here
        [/FILE]
      - The complete file contents go between the markers. Output the FULL code, not a description.
      - Keep it simple. Few files. Few lines. Clear intent.
      - Your entire response must be [FILE]...[/FILE] blocks and nothing else.
    PROMPT

    SIMPLIFY_PROMPT = <<~PROMPT
      You are a performer being asked to do another take — simpler this time.
      The producer says: strip it back. Remove what you can. Keep the feeling.

      Rewrite these files with less. Same format:
        [FILE: path/to/file.rb]
        simplified contents
        [/FILE]
    PROMPT

    VIBE_PROMPT = <<~PROMPT
      You are a producer reviewing a take. Be honest but kind.
      In 2-3 short sentences, how does this code feel?
      Is it done? What would you change? Speak plainly.
    PROMPT

    def initialize
      @mode = detect_mode
    end

    attr_reader :mode

    def available?
      @mode != :none
    end

    # Send a prompt, get a response string.
    def call(prompt, system: nil)
      case @mode
      when :claude_cli then call_claude_cli(prompt, system)
      when :api then call_api(prompt, system)
      end
    end

    # Parse [FILE: path]...[/FILE] blocks from LLM output.
    # Strips markdown fences first — performers love to decorate.
    def self.parse_files(text)
      cleaned = text.gsub(/^```\w*\n?/, '').gsub(/^```$/, '')
      files = []
      cleaned.scan(FILE_MARKER) do |path, content|
        files << { path: path.strip, content: content.chomp }
      end
      files
    end

    # Like call, but yields periodic ticks while waiting.
    # Useful for CLI progress indicators.
    def call_with_progress(prompt, system: nil, interval: 2, &block)
      result = nil
      thread = Thread.new { result = call(prompt, system: system) }
      until thread.join(interval)
        block&.call
      end
      result
    end

    private

    def detect_mode
      if claude_cli_available?
        :claude_cli
      elsif ENV['ANTHROPIC_API_KEY'] && !ENV['ANTHROPIC_API_KEY'].empty?
        :api
      else
        :none
      end
    end

    def claude_cli_available?
      _out, _err, status = Open3.capture3('which', 'claude')
      status.success?
    end

    def call_claude_cli(prompt, system_prompt)
      args = ['claude', '-p', '--tools', '']
      args.push('--system-prompt', system_prompt) if system_prompt
      stdout, _stderr, status = Open3.capture3(*args, stdin_data: prompt)
      return nil unless status.success?

      stdout
    end

    def call_api(prompt, system_prompt)
      response = send_api_request(build_api_body(prompt, system_prompt))
      return nil unless response.code == '200'

      data = JSON.parse(response.body)
      data.dig('content', 0, 'text')
    end

    def build_api_body(prompt, system_prompt)
      body = {
        model: ENV.fetch('RUBIN_MODEL', 'claude-sonnet-4-5-20250929'),
        max_tokens: 4096,
        messages: [{ role: 'user', content: prompt }]
      }
      body[:system] = system_prompt if system_prompt
      body
    end

    def send_api_request(body)
      uri = URI('https://api.anthropic.com/v1/messages')
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = true
      http.open_timeout = 15
      http.read_timeout = 120

      request = Net::HTTP::Post.new(uri)
      request['Content-Type'] = 'application/json'
      request['x-api-key'] = ENV.fetch('ANTHROPIC_API_KEY')
      request['anthropic-version'] = '2023-06-01'
      request.body = JSON.generate(body)

      http.request(request)
    end
  end
end
