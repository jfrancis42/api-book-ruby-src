# This file is copied to spec/ when you run 'rails generate rspec:install'
require 'spec_helper'
ENV['RAILS_ENV'] ||= 'test'
require_relative '../config/environment'
# Prevent database truncation if the environment is production
abort("The Rails environment is running in production mode!") if Rails.env.production?
require 'rspec/rails'
require 'factory_bot_rails'

# Checks for pending migrations and applies them before tests are run.
begin
  ActiveRecord::Migration.maintain_test_schema!
rescue ActiveRecord::PendingMigrationError => e
  abort e.to_s.strip
end

# Load support helpers before RSpec.configure
Rails.root.glob("spec/support/**/*.rb").sort_by(&:to_s).each { |f| require f }

RSpec.configure do |config|
  config.fixture_paths = [
    Rails.root.join('spec/fixtures')
  ]

  config.use_transactional_fixtures = true

  config.include FactoryBot::Syntax::Methods
  config.include RequestHelpers, type: :request

  # Use MemoryStore for Rack::Attack so throttle counters accumulate in tests
  config.before(:suite) do
    Rack::Attack.cache.store = ActiveSupport::Cache::MemoryStore.new
  end

  config.before(:each) do
    Rack::Attack.cache.store.clear
    Rack::Attack.reset!
  end

  # Filter lines from Rails gems in backtraces.
  config.filter_rails_from_backtrace!
end
