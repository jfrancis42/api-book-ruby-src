# frozen_string_literal: true

require "webmock/rspec"
require_relative "support/stubs"

RSpec.configure do |config|
  config.include GitHubStubs

  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end
  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end
  config.shared_context_metadata_behavior = :apply_to_host_groups
  config.order = :random
  config.warnings = true
end

RSpec::Matchers.define :be_a_github_error do |status|
  match do |actual|
    actual.is_a?(GitHub::Error) && actual.status == status
  end

  failure_message do |actual|
    "expected a GitHub::Error with status #{status}, " \
    "got #{actual.class}"
  end
end

RSpec.shared_examples "returns body as hash or array" do
  it "returns a Hash or Array" do
    result = subject.call
    expect(result).to satisfy { |r|
      r.is_a?(Hash) || r.is_a?(Array)
    }
  end
end
