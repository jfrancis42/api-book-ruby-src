class CreateRepositories < ActiveRecord::Migration[8.1]
  def change
    create_table :repositories do |t|
      t.string  :name,        null: false
      t.text    :description
      t.boolean :private,     null: false, default: false
      t.integer :stars,       null: false, default: 0
      t.references :owner,    null: false, foreign_key: { to_table: :users }

      t.timestamps
    end

    add_index :repositories, %i[owner_id name], unique: true
  end
end
