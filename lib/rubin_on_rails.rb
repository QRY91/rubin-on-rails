# frozen_string_literal: true

# The producer doesn't play the instruments.
# The producer knows when it sounds right.

require_relative 'rubin_on_rails/version'
require_relative 'rubin_on_rails/engine'
require_relative 'rubin_on_rails/session'
require_relative 'rubin_on_rails/producer'
require_relative 'rubin_on_rails/cli'

module RubinOnRails
  SESSION_DIR = '.rubin_session'

  def self.root
    Dir.pwd
  end

  def self.session_path
    File.join(root, SESSION_DIR)
  end
end
