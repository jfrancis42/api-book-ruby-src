# frozen_string_literal: true

class UserSerializer
  def initialize(user)
    @user = user
  end

  def as_json(*)
    {
      id:         @user.id,
      login:      @user.login,
      email:      @user.email,
      repos:      @user.repositories.count,
      created_at: @user.created_at.iso8601
    }
  end
end
