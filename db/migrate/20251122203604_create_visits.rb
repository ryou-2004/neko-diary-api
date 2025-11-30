class CreateVisits < ActiveRecord::Migration[8.0]
  def change
    create_table :visits do |t|
      t.references :cat, null: false, foreign_key: true
      t.references :home, null: false, foreign_key: true
      t.datetime :arrived_at
      t.datetime :left_at
      t.integer :duration_minutes
      t.string :food_amount
      t.string :food_type
      t.string :visited_area
      t.text :notes

      t.timestamps
    end
  end
end
