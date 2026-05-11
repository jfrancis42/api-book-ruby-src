# frozen_string_literal: true

module GitHubClient
  class Error        < StandardError; end
  class NotFoundError < Error; end
  class AuthError    < Error; end
  class RateLimitError < Error; end
  class ServerError  < Error; end
  class NetworkError < Error; end
  class CreateError  < Error; end
end
