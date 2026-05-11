# frozen_string_literal: true

class Repository
  include ActiveModel::Model
  include ActiveModel::Attributes

  attribute :id,          :integer
  attribute :name,        :string
  attribute :description, :string
  attribute :stars,       :integer, default: 0

  STORE = {}

  RESERVED_NAMES = %w[admin api www].freeze

  validates :name,
            presence: true,
            length:   { minimum: 1, maximum: 100 },
            format:   {
              with:    /\A[\w\-]+\z/,
              message: "only letters, numbers, hyphens, and underscores"
            }
  validates :description, length: { maximum: 255 }, allow_blank: true
  validates :stars,
            numericality: { greater_than_or_equal_to: 0 },
            allow_nil: true
  validate :name_not_reserved

  def save
    return false unless valid?

    self.id ||= (STORE.keys.max || 0) + 1
    STORE[id] = self
    true
  end

  def self.all
    STORE.values
  end

  def self.find(id)
    STORE[id.to_i] or raise ActiveRecord::RecordNotFound,
                             "Couldn't find Repository with id=#{id}"
  end

  def self.clear!
    STORE.clear
  end

  def as_json(*)
    { id: id, name: name, description: description, stars: stars }
  end

  private

  def name_not_reserved
    return unless RESERVED_NAMES.include?(name.to_s.downcase)

    errors.add(:name, "#{name} is reserved and cannot be used")
  end
end
