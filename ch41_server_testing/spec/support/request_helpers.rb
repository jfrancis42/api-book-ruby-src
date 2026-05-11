# frozen_string_literal: true

module RequestHelpers
  def json_body
    JSON.parse(response.body, symbolize_names: true)
  end

  def post_json(path, params)
    post path,
         params:  params.to_json,
         headers: { "Content-Type" => "application/json" }
  end

  def patch_json(path, params)
    patch path,
          params:  params.to_json,
          headers: { "Content-Type" => "application/json" }
  end
end
