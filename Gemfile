# frozen_string_literal: true

source 'https://rubygems.org'

# Specify your gem's dependencies in activecypher.gemspec
gemspec

gem 'rake', '~> 13.0'

rails_version = ENV['RAILS_VERSION'] || '8.1.1'
if rails_version == 'edge'
  gem 'railties', git: 'https://github.com/rails/rails', branch: 'main'
else
  gem 'railties', "~> #{rails_version}"
  gem 'json', '< 3' if rails_version.start_with?('8.0')
end

gem 'minitest', '~> 5.0'

gem 'prop_check'
gem 'rails_lens'
gem 'simplecov'
gem 'sqlite3'
