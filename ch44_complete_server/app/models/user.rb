# frozen_string_literal: true

class User < ApplicationRecord
  has_secure_password

  has_many :repositories, foreign_key: :owner_id, dependent: :destroy
  has_many :issues,       foreign_key: :author_id, dependent: :destroy

  validates :login, presence: true,
                    uniqueness: { case_sensitive: false },
                    format: { with: /\A[\w\-]+\z/,
                              message: "only letters, numbers, hyphens, underscores" }
  validates :email, presence: true,
                    uniqueness: { case_sensitive: false }
end
