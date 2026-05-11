# frozen_string_literal: true

require Rails.root.join("lib/middleware/request_id").to_s
require Rails.root.join("lib/middleware/api_logger").to_s

Rails.application.config.middleware.use RequestId
Rails.application.config.middleware.use ApiLogger
