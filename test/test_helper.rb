ENV["RAILS_ENV"] = "test"

require_relative "../test/dummy/config/environment"
ActiveRecord::Migrator.migrations_paths = [File.expand_path("../db/migrate", __dir__)]
require "rails/test_help"

class ActiveSupport::TestCase
  self.fixture_paths = [File.expand_path("fixtures", __dir__)]
  self.file_fixture_path = File.expand_path("fixtures/files", __dir__)
  fixtures "sibu/site_templates", "sibu/sites", "sibu/pages"
end

class ActionDispatch::IntegrationTest
  self.fixture_paths = ActiveSupport::TestCase.fixture_paths
end

module SibuTestHelpers
  PUBLISHED_HOST = "http://www.published.site"
  ADMIN_HOST = "http://localhost"

  def admin_url(path)
    "#{ADMIN_HOST}#{path}"
  end

  def published_url(path = "")
    "#{PUBLISHED_HOST}#{path}"
  end

  def with_forgery_protection
    original = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = true
    yield
  ensure
    ActionController::Base.allow_forgery_protection = original
  end

  def with_sibu_config(overrides)
    original = Rails.application.config.sibu
    Rails.application.config.sibu = original.merge(overrides)
    yield
  ensure
    Rails.application.config.sibu = original
  end
end

class ActionDispatch::IntegrationTest
  include SibuTestHelpers
end
