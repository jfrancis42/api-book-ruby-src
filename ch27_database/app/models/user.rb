# frozen_string_literal: true

class User < ApplicationRecord
  has_many :repositories, foreign_key: :owner_id,
                          dependent: :destroy

  validates :login,  presence:   true,
                     uniqueness: { case_sensitive: false }
  validates :email,  presence:   true,
                     uniqueness: { case_sensitive: false }
end
