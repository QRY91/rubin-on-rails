# frozen_string_literal: true

require_relative 'lib/rubin_on_rails/version'

Gem::Specification.new do |spec|
  spec.name          = 'rubin_on_rails'
  spec.version       = RubinOnRails::VERSION
  spec.authors       = ['The Producer']
  spec.email         = ['producer@rubinon.rails']

  spec.summary       = "You don't need to play the instrument."
  spec.description   = 'An opinionated agentic development framework where the human steers ' \
                       'with taste and the model provides the expertise. Think Rick Rubin, but for code.'
  spec.homepage      = 'https://github.com/rubin-on-rails/rubin-on-rails'
  spec.license       = 'MIT'

  spec.required_ruby_version = '>= 3.0.0'

  spec.files         = Dir['lib/**/*', 'bin/*', 'README.md', 'LICENSE']
  spec.bindir        = 'bin'
  spec.executables   = ['rubin']
  spec.require_paths = ['lib']

  spec.add_development_dependency 'minitest', '~> 5.0'
  spec.add_development_dependency 'rake', '~> 13.0'
  spec.add_development_dependency 'rubocop', '~> 1.0'
end
