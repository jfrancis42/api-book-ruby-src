# frozen_string_literal: true

module RequestHelpers
  def json_body
    JSON.parse(response.body, symbolize_names: true)
  end

  def post_json(path, params, headers: {})
    post path,
         params:  params.to_json,
         headers: { "Content-Type" => "application/json" }.merge(headers)
  end

  def patch_json(path, params, headers: {})
    patch path,
          params:  params.to_json,
          headers: { "Content-Type" => "application/json" }.merge(headers)
  end

  def auth_headers(token)
    { "Authorization" => "Bearer #{token}" }
  end

  # Login and return auth headers ready for use
  def login_as(user, password: "password123")
    post_json "/v1/auth/login", { login: user.login, password: password }
    token = json_body[:token]
    auth_headers(token)
  end
end
