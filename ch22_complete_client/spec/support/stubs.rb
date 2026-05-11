# frozen_string_literal: true

module Stubs
  BASE = "https://api.github.com"

  def stub_get(path, body:, status: 200, headers: {})
    stub_request(:get, "#{BASE}#{path}")
      .to_return(
        status: status,
        body: JSON.generate(body),
        headers: {
          "Content-Type" => "application/json"
        }.merge(headers)
      )
  end

  def stub_post(path, body:, status: 201)
    stub_request(:post, "#{BASE}#{path}")
      .to_return(
        status: status,
        body: JSON.generate(body),
        headers: { "Content-Type" => "application/json" }
      )
  end

  def stub_delete(path, status: 204)
    stub_request(:delete, "#{BASE}#{path}")
      .to_return(status: status, body: "")
  end
end
