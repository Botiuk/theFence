# frozen_string_literal: true

source 'https://rubygems.org'

# Bundle edge Rails instead: gem "rails", github: "rails/rails", branch: "main"
gem 'rails', '8.0.2.1'
# The modern asset pipeline for Rails [https://github.com/rails/propshaft]
gem 'propshaft', '1.2.1'
# Use postgresql as the database for Active Record
gem 'pg', '1.6.1'
# Use the Puma web server [https://github.com/puma/puma]
gem 'puma', '6.6.1'
# Bundle and transpile JavaScript [https://github.com/rails/jsbundling-rails]
gem 'jsbundling-rails', '1.3.1'
# Hotwire's SPA-like page accelerator [https://turbo.hotwired.dev]
gem 'turbo-rails', '2.0.16'
# Hotwire's modest JavaScript framework [https://stimulus.hotwired.dev]
gem 'stimulus-rails', '1.3.4'
# Bundle and process CSS [https://github.com/rails/cssbundling-rails]
gem 'cssbundling-rails', '1.4.3'

# Use Active Model has_secure_password [https://guides.rubyonrails.org/active_model_basics.html#securepassword]
gem 'bcrypt', '3.1.20'

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem 'tzinfo-data', '1.2024.2', platforms: %i[windows jruby]

# Use the database-backed adapters for Rails.cache, Active Job, and Action Cable
gem 'solid_cable', '3.0.12'
gem 'solid_cache', '1.0.7'
gem 'solid_queue', '1.2.1'

# Reduces boot times through caching; required in config/boot.rb
gem 'bootsnap', '1.18.6', require: false

# Deploy this application anywhere as a Docker container [https://kamal-deploy.org]
gem 'kamal', '2.7.0', require: false

# Add HTTP asset caching/compression and X-Sendfile acceleration to Puma [https://github.com/basecamp/thruster/]
gem 'thruster', '0.1.15', require: false

# Use Active Storage variants [https://guides.rubyonrails.org/active_storage_overview.html#transforming-images]
# gem "image_processing", "~> 1.2"

# A set of common locale data and translations to internationalize and/or localize your Rails applications
gem 'rails-i18n', '8.0.2'

# Flexible authentication solution for Rails with Warden
gem 'devise', '4.9.4'
# Translations for the devise gem
gem 'devise-i18n', '1.15.0'
# Simple authorization solution for Rails
gem 'cancancan', '3.6.1'

# Agnostic pagination in plain ruby
gem 'pagy', '9.4.0'

# Advanced searching
gem 'ransack', '4.3.0'

# Operational controls for Active Job
gem 'mission_control-jobs', '1.1.0'

group :development, :test do
  # See https://guides.rubyonrails.org/debugging_rails_applications.html#debugging-with-the-debug-gem
  gem 'debug', '1.11.0', platforms: %i[mri windows], require: 'debug/prelude'

  # Testing framework
  gem 'rspec-rails', '8.0.2'
  # Fixtures replacement with a straightforward definition syntax
  gem 'factory_bot_rails', '6.5.0'
  # Library for generating fake data
  gem 'faker', '3.5.2'

  # N+1 auto-detection for Rails with zero false positives / false negatives
  gem 'pg_query', '6.2.5'
  gem 'prosopite', '2.5.0'
end

group :development do
  # Use console on exceptions pages [https://github.com/rails/web-console]
  gem 'web-console', '4.2.1'

  # Static analysis for security vulnerabilities [https://brakemanscanner.org/]
  gem 'brakeman', '7.1.0', require: false

  # RuboCop is a Ruby code style checking and code formatting tool.
  gem 'rubocop', '1.80.1', require: false
  # Automatic Rails code style checking tool.
  gem 'rubocop-rails', '2.33.3', require: false
  # A collection of RuboCop cops to check for performance optimizations in Ruby code.
  gem 'rubocop-performance', '1.25.0', require: false
  # Code style checking for RSpec files
  gem 'rubocop-rspec', '3.6.0', require: false
  gem 'rubocop-rspec_rails', '2.31.0', require: false
  # Code style checking for factory_bot files
  gem 'rubocop-factory_bot', '2.27.1', require: false
end
