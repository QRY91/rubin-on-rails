# frozen_string_literal: true

require_relative 'test_helper'

class TestEngine < Minitest::Test
  def test_parse_files_single_file
    text = <<~TEXT
      [FILE: lib/hello.rb]
      puts 'hello'
      [/FILE]
    TEXT

    files = RubinOnRails::Engine.parse_files(text)
    assert_equal 1, files.length
    assert_equal 'lib/hello.rb', files[0][:path]
    assert_includes files[0][:content], "puts 'hello'"
  end

  def test_parse_files_multiple_files
    text = <<~TEXT
      [FILE: lib/one.rb]
      one
      [/FILE]

      [FILE: lib/two.rb]
      two
      [/FILE]
    TEXT

    files = RubinOnRails::Engine.parse_files(text)
    assert_equal 2, files.length
    assert_equal 'lib/one.rb', files[0][:path]
    assert_equal 'lib/two.rb', files[1][:path]
  end

  def test_parse_files_multiline_content
    text = <<~TEXT
      [FILE: lib/multi.rb]
      line1
      line2
      line3
      [/FILE]
    TEXT

    files = RubinOnRails::Engine.parse_files(text)
    assert_equal 1, files.length
    assert_includes files[0][:content], "line1\nline2\nline3"
  end

  def test_parse_files_empty_input
    files = RubinOnRails::Engine.parse_files('')
    assert_empty files
  end

  def test_parse_files_no_markers
    files = RubinOnRails::Engine.parse_files('just some text without file markers')
    assert_empty files
  end

  def test_parse_files_with_surrounding_text
    text = <<~TEXT
      Here is the code:

      [FILE: app.rb]
      puts 'app'
      [/FILE]

      That's all.
    TEXT

    files = RubinOnRails::Engine.parse_files(text)
    assert_equal 1, files.length
    assert_equal 'app.rb', files[0][:path]
  end

  def test_mode_detection_none_without_env
    original = ENV.delete('ANTHROPIC_API_KEY')
    begin
      engine = RubinOnRails::Engine.new
      # Mode is either :claude_cli (if installed) or :none
      assert_includes %i[claude_cli none], engine.mode
    ensure
      ENV['ANTHROPIC_API_KEY'] = original if original
    end
  end

  def test_mode_detection_api_with_env
    original = ENV.fetch('ANTHROPIC_API_KEY', nil)
    ENV['ANTHROPIC_API_KEY'] = 'sk-test-key'
    begin
      engine = RubinOnRails::Engine.new
      # Should pick claude_cli if available, otherwise api
      assert_includes %i[claude_cli api], engine.mode
      assert engine.available?
    ensure
      if original
        ENV['ANTHROPIC_API_KEY'] = original
      else
        ENV.delete('ANTHROPIC_API_KEY')
      end
    end
  end
end
