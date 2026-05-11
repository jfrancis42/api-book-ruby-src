class CreateWebhookSubscriptions < ActiveRecord::Migration[8.1]
  def change
    create_table :webhook_subscriptions do |t|
      t.string :url
      t.string :secret
      t.string :events
      t.references :repository, null: false, foreign_key: true

      t.timestamps
    end
  end
end
