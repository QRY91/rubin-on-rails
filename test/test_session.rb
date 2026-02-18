# frozen_string_literal: true

require_relative 'test_helper'

class TestSession < Minitest::Test
  def setup
    @tmpdir = Dir.mktmpdir('rubin_test')
    @session_path = File.join(@tmpdir, '.rubin_session')
    @session = RubinOnRails::Session.new(@session_path)
  end

  def teardown
    FileUtils.rm_rf(@tmpdir)
  end

  def test_new_session_does_not_exist
    refute @session.exists?
  end

  def test_start_creates_session
    @session.start('make something beautiful')
    assert @session.exists?
  end

  def test_direction_is_stored
    @session.start('keep it minimal')
    assert_equal 'keep it minimal', @session.direction
  end

  def test_record_file
    @session.start('test')
    @session.record_file('/tmp/fake.rb', 'a fake file')
    assert_equal 1, @session.file_count
  end

  def test_add_note
    @session.start('test')
    @session.add_note('strip it back')
    assert_equal 2, @session.notes.length
  end

  def test_clear_removes_session
    @session.start('test')
    assert @session.exists?
    @session.clear
    refute @session.exists?
  end

  def test_total_lines_counts_real_files
    @session.start('test')

    tmpfile = File.join(@tmpdir, 'sample.rb')
    File.write(tmpfile, "line1\nline2\nline3\n")
    @session.record_file(tmpfile, 'three lines')

    assert_equal 3, @session.total_lines
  end

  def test_total_lines_handles_missing_files
    @session.start('test')
    @session.record_file('/nonexistent/file.rb', 'gone')
    assert_equal 0, @session.total_lines
  end

  def test_read_files_returns_file_contents
    @session.start('test')

    tmpfile = File.join(@tmpdir, 'hello.rb')
    File.write(tmpfile, "puts 'hello'\n")
    @session.record_file(tmpfile, 'greeting')

    content = @session.read_files
    assert_includes content, '[FILE:'
    assert_includes content, "puts 'hello'"
    assert_includes content, '[/FILE]'
  end

  def test_read_files_skips_missing
    @session.start('test')
    @session.record_file('/nonexistent/gone.rb', 'missing')
    assert_equal '', @session.read_files
  end

  def test_session_persists_across_instances
    @session.start('persistence test')
    @session.record_file('/tmp/fake.rb', 'a file')

    reloaded = RubinOnRails::Session.new(@session_path)
    assert reloaded.exists?
    assert_equal 'persistence test', reloaded.direction
    assert_equal 1, reloaded.file_count
  end
end
