# frozen_string_literal: true

# The producer doesn't play the instruments.
# The producer knows when it sounds right.

require 'digest'

require_relative 'rubin_on_rails/version'
require_relative 'rubin_on_rails/engine'
require_relative 'rubin_on_rails/session'
require_relative 'rubin_on_rails/producer'
require_relative 'rubin_on_rails/cli'

module RubinOnRails
  def self.root
    Dir.pwd
  end

  # Session state lives in XDG_DATA_HOME, keyed by project directory.
  def self.session_path
    data_home = ENV.fetch('XDG_DATA_HOME', File.join(Dir.home, '.local', 'share'))
    project_key = Digest::SHA256.hexdigest(root)[0, 12]
    File.join(data_home, 'rubin_on_rails', 'sessions', project_key)
  end
end
