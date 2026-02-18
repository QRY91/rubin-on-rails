# frozen_string_literal: true

require_relative 'test_helper'

class TestProducer < Minitest::Test
  def setup
    @tmpdir = Dir.mktmpdir('rubin_test')
    @session_path = File.join(@tmpdir, '.rubin_session')
    session = RubinOnRails::Session.new(@session_path)
    @producer = RubinOnRails::Producer.new(session)
  end

  def teardown
    FileUtils.rm_rf(@tmpdir)
  end

  def test_produce_starts_session
    result = @producer.produce('build something')
    assert_equal :producing, result[:status]
    assert_equal 'build something', result[:direction]
  end

  def test_listen_when_empty
    result = @producer.listen
    assert_equal :silent, result[:status]
  end

  def test_listen_after_produce
    @producer.produce('test')
    result = @producer.listen
    assert_equal :listening, result[:status]
    assert_equal 0, result[:file_count]
  end

  def test_strip_when_empty
    result = @producer.strip
    assert_equal :silent, result[:status]
  end

  def test_strip_after_produce
    @producer.produce('test')
    result = @producer.strip
    assert_equal :stripping, result[:status]
  end

  def test_feel_when_empty
    result = @producer.feel
    assert_equal :empty, result[:status]
  end

  def test_feel_runs_vibe_checks
    @producer.produce('test')
    result = @producer.feel
    assert_equal :feeling, result[:status]
    assert_predicate result[:checks], :any?
    assert result[:total].positive?
  end

  def test_silence_clears_session
    @producer.produce('test')
    result = @producer.silence
    assert_equal :silence, result[:status]

    listen_result = @producer.listen
    assert_equal :silent, listen_result[:status]
  end
end
