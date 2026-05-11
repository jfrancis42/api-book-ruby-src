# frozen_string_literal: true

class Issue < ApplicationRecord
  belongs_to :repository
  belongs_to :author, class_name: "User"

  STATES = %w[open closed].freeze

  validates :title, presence: true, length: { maximum: 255 }
  validates :state, inclusion: { in: STATES }

  scope :open_issues,   -> { where(state: "open") }
  scope :closed_issues, -> { where(state: "closed") }
end
