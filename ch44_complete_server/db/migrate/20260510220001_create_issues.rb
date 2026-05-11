class CreateIssues < ActiveRecord::Migration[8.1]
  def change
    create_table :issues do |t|
      t.references :repository, null: false, foreign_key: true
      t.references :author,     null: false, foreign_key: { to_table: :users }
      t.string  :title,  null: false
      t.text    :body
      t.string  :state,  null: false, default: "open"

      t.timestamps
    end
    add_index :issues, %i[repository_id state]
  end
end
