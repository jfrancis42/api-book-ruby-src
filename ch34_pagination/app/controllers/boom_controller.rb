# frozen_string_literal: true

# Test controller for error handling specs
class BoomController < ApplicationController
  def index
    raise RuntimeError, "Boom! Unexpected error"
  end
end
