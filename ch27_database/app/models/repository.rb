# frozen_string_literal: true

class Repository < ApplicationRecord
  belongs_to :owner, class_name: "User"

  validates :name,
            presence:   true,
            uniqueness: { scope: :owner_id, case_sensitive: false },
            length:     { maximum: 100 },
            format:     {
              with:    /\A[\w\-]+\z/,
              message: "only letters, numbers, hyphens, underscores"
            }
  validates :stars,
            numericality: { greater_than_or_equal_to: 0 }
end
