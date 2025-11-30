class CreateCats < ActiveRecord::Migration[8.0]
  def change
    create_table :cats do |t|
      t.references :home, null: false, foreign_key: true
      t.string :name
      t.text :description
      t.string :color
      t.date :first_visit_date
      t.string :status

      t.timestamps
    end
  end
end
