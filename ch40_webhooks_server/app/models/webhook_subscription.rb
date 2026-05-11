# frozen_string_literal: true

class WebhookSubscription < ApplicationRecord
  belongs_to :repository

  validates :url,    presence: true,
                     format:   { with: /\Ahttps?:\/\// }
  validates :secret, presence: true

  def events_list
    events.to_s.split(",").map(&:strip)
  end

  def subscribed_to?(event)
    events_list.include?(event) || events_list.include?("*")
  end
end
