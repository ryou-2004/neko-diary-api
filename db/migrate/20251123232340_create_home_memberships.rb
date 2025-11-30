class CreateHomeMemberships < ActiveRecord::Migration[8.0]
  def change
    create_table :home_memberships do |t|
      t.references :user, null: false, foreign_key: true
      t.references :home, null: false, foreign_key: true
      t.boolean :ownable, null: false, default: false
      t.datetime :last_accessed_at

      t.timestamps
    end
    
    add_index :home_memberships, [:user_id, :home_id], unique: true
    add_index :home_memberships, [:home_id, :ownable]
  end
end
