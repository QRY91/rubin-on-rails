# frozen_string_literal: true

require 'json'
require 'fileutils'

module RubinOnRails
  # A session is a take. You record, you listen back, you decide.
  class Session
    attr_reader :path, :notes, :files

    def initialize(path = RubinOnRails.session_path)
      @path = path
      @notes = []
      @files = []
      load_session if exists?
    end

    def exists?
      File.exist?(manifest_path)
    end

    def start(direction)
      FileUtils.mkdir_p(@path)
      @notes = [{ type: 'direction', content: direction, at: Time.now.to_s }]
      @files = []
      save
    end

    def record_file(filepath, description)
      @files << { path: filepath, description: description, at: Time.now.to_s }
      save
    end

    def add_note(content)
      @notes << { type: 'note', content: content, at: Time.now.to_s }
      save
    end

    def direction
      dir = @notes.find { |n| n[:type] == 'direction' || n['type'] == 'direction' }
      dir ? (dir[:content] || dir['content']) : nil
    end

    def clear
      FileUtils.rm_rf(@path)
      @notes = []
      @files = []
    end

    def file_count
      @files.length
    end

    def total_lines
      @files.sum do |f|
        filepath = f[:path] || f['path']
        File.exist?(filepath) ? File.readlines(filepath).length : 0
      end
    end

    # Read all session files back as a single string.
    # This is what you play back to the performer when asking for another take.
    def read_files
      @files.filter_map do |f|
        filepath = f[:path] || f['path']
        next unless File.exist?(filepath)

        content = File.read(filepath)
        "[FILE: #{filepath}]\n#{content}\n[/FILE]"
      end.join("\n\n")
    end

    def summary
      @files.map do |f|
        path = f[:path] || f['path']
        desc = f[:description] || f['description']
        basename = File.basename(path)
        "  #{basename.ljust(20)} — #{desc}"
      end.join("\n")
    end

    private

    def manifest_path
      File.join(@path, 'session.json')
    end

    def save
      data = { notes: @notes, files: @files }
      File.write(manifest_path, JSON.pretty_generate(data))
    end

    def load_session
      data = JSON.parse(File.read(manifest_path))
      @notes = data['notes'] || []
      @files = data['files'] || []
    end
  end
end
