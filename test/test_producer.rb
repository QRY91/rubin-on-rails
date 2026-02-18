# frozen_string_literal: true

require_relative 'test_helper'

# A mock engine that returns canned responses. No API calls needed.
class MockEngine
  attr_accessor :response, :available

  def initialize(response: nil, available: true)
    @response = response
    @available = available
  end

  def available?
    @available
  end

  def call(_prompt, **_options)
    @response
  end
end

class TestProducer < Minitest::Test
  def setup
    @tmpdir = Dir.mktmpdir('rubin_test')
    @session_path = File.join(@tmpdir, '.rubin_session')
    @session = RubinOnRails::Session.new(@session_path)
    @engine = MockEngine.new
    @producer = RubinOnRails::Producer.new(session: @session, engine: @engine)
  end

  def teardown
    FileUtils.rm_rf(@tmpdir)
  end

  def test_produce_no_engine
    engine = MockEngine.new(available: false)
    producer = RubinOnRails::Producer.new(session: @session, engine: engine)
    result = producer.produce('build something')
    assert_equal :no_engine, result[:status]
    assert_equal 'build something', result[:direction]
  end

  def test_produce_with_engine
    @engine.response = <<~RESPONSE
      [FILE: #{@tmpdir}/hello.rb]
      puts 'hello world'
      [/FILE]
    RESPONSE

    result = @producer.produce('a greeting')
    assert_equal :produced, result[:status]
    assert_equal 1, result[:files].length
    assert File.exist?(File.join(@tmpdir, 'hello.rb'))
    assert_equal "puts 'hello world'", File.read(File.join(@tmpdir, 'hello.rb'))
  end

  def test_produce_engine_returns_nil
    @engine.response = nil
    result = @producer.produce('something')
    assert_equal :error, result[:status]
  end

  def test_listen_when_empty
    result = @producer.listen
    assert_equal :silent, result[:status]
  end

  def test_listen_after_produce
    @engine.response = <<~RESPONSE
      [FILE: #{@tmpdir}/app.rb]
      puts 'app'
      [/FILE]
    RESPONSE

    @producer.produce('test')
    result = @producer.listen
    assert_equal :listening, result[:status]
    assert_equal 1, result[:file_count]
  end

  def test_strip_when_empty
    result = @producer.strip
    assert_equal :silent, result[:status]
  end

  def test_strip_with_files
    # First produce some files
    @engine.response = <<~RESPONSE
      [FILE: #{@tmpdir}/verbose.rb]
      def greet(name)
        greeting = "Hello"
        message = greeting + ", " + name
        puts message
      end
      [/FILE]
    RESPONSE
    @producer.produce('a greeter')

    # Then strip
    @engine.response = <<~RESPONSE
      [FILE: #{@tmpdir}/verbose.rb]
      def greet(name)
        puts "Hello, \#{name}"
      end
      [/FILE]
    RESPONSE
    result = @producer.strip
    assert_equal :stripped, result[:status]
    assert result[:files].any?
  end

  def test_strip_no_engine
    no_engine = MockEngine.new(available: false)
    session = RubinOnRails::Session.new(@session_path)

    # Produce first with engine available
    engine_with_response = MockEngine.new(
      response: "[FILE: #{@tmpdir}/x.rb]\nputs 1\n[/FILE]"
    )
    prod = RubinOnRails::Producer.new(session: session, engine: engine_with_response)
    prod.produce('test')

    # Now strip without engine
    producer = RubinOnRails::Producer.new(session: session, engine: no_engine)
    result = producer.strip
    assert_equal :no_engine, result[:status]
  end

  def test_feel_when_empty
    result = @producer.feel
    assert_equal :empty, result[:status]
  end

  def test_feel_runs_vibe_checks
    @engine.response = "[FILE: #{@tmpdir}/tiny.rb]\nputs 1\n[/FILE]"
    @producer.produce('test')

    @engine.response = 'Feels clean. Minimal. Done.'
    result = @producer.feel
    assert_equal :feeling, result[:status]
    assert_predicate result[:checks], :any?
    assert result[:total].positive?
    assert_equal 'Feels clean. Minimal. Done.', result[:producer_notes]
  end

  def test_silence_clears_session
    @engine.response = "[FILE: #{@tmpdir}/gone.rb]\nputs 'bye'\n[/FILE]"
    @producer.produce('test')
    result = @producer.silence
    assert_equal :silence, result[:status]

    listen_result = @producer.listen
    assert_equal :silent, listen_result[:status]
  end
end
