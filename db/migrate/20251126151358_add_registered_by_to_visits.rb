class AddRegisteredByToVisits < ActiveRecord::Migration[8.0]
  def change
    add_reference :visits, :arrived_registered_by_user, foreign_key: { to_table: :users }, null: true
    add_reference :visits, :left_registered_by_user, foreign_key: { to_table: :users }, null: true
  end
end
