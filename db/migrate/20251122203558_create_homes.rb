class CreateHomes < ActiveRecord::Migration[8.0]
  def change
    create_table :homes do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name
      t.string :address

      t.timestamps
    end
  end
end
