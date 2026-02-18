# frozen_string_literal: true

require_relative 'test_helper'

class TestCLI < Minitest::Test
  def test_no_args_prints_help
    cli = RubinOnRails::CLI.new([])
    assert_output(/you don't need to play the instrument/) { cli.run }
  end

  def test_help_command
    cli = RubinOnRails::CLI.new(['help'])
    assert_output(/Commands:/) { cli.run }
  end

  def test_version_command
    cli = RubinOnRails::CLI.new(['version'])
    assert_output(/rubin #{RubinOnRails::VERSION}/) { cli.run }
  end

  def test_unknown_command_shows_help
    cli = RubinOnRails::CLI.new(['bogus'])
    result = nil
    assert_output(/you don't need to play the instrument/) { result = cli.run }
    assert_equal 1, result
  end

  def test_produce_without_direction
    cli = RubinOnRails::CLI.new(['produce'])
    assert_output(/Give me a direction/) { cli.run }
  end
end
