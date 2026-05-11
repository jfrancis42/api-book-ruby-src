# frozen_string_literal: true

require "rails_helper"

RSpec.describe "ActiveSupport::Notifications instrumentation", type: :request do
  it "fires process_action.action_controller on every request" do
    fired = false
    subscriber = ActiveSupport::Notifications.subscribe("process_action.action_controller") do
      fired = true
    end

    get "/health"

    ActiveSupport::Notifications.unsubscribe(subscriber)
    expect(fired).to be true
  end

  it "includes controller and action in the event payload" do
    payload_captured = nil
    subscriber = ActiveSupport::Notifications.subscribe("process_action.action_controller") do |*args|
      payload_captured = ActiveSupport::Notifications::Event.new(*args).payload
    end

    get "/health"

    ActiveSupport::Notifications.unsubscribe(subscriber)
    expect(payload_captured[:controller]).to eq("HealthController")
    expect(payload_captured[:action]).to eq("index")
  end

  it "allows custom event instrumentation" do
    events = []
    subscriber = ActiveSupport::Notifications.subscribe("api.custom_event") do |*args|
      events << ActiveSupport::Notifications::Event.new(*args)
    end

    ActiveSupport::Notifications.instrument("api.custom_event", key: "value")

    ActiveSupport::Notifications.unsubscribe(subscriber)
    expect(events.length).to eq(1)
    expect(events.first.payload[:key]).to eq("value")
  end
end
