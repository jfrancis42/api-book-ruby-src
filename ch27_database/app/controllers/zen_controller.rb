# frozen_string_literal: true

class ZenController < ApplicationController
  QUOTES = [
    "Responsive is better than fast.",
    "Design for failure.",
    "Approachable is better than simple."
  ].freeze

  def index
    render json: { quote: QUOTES.sample },
           status: :ok
  end
end
