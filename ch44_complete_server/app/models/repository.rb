# frozen_string_literal: true

class Repository < ApplicationRecord
  belongs_to :owner, class_name: "User"
  has_many   :issues, dependent: :destroy

  scope :public_repos, -> { where(private: false) }
  scope :popular,      -> { where("stars >= ?", 100) }
  scope :by_stars,     -> { order(stars: :desc) }
  scope :search, ->(term) {
    like = "%#{sanitize_sql_like(term)}%"
    where("name LIKE ? OR description LIKE ?", like, like)
  }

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
