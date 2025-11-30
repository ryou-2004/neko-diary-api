class RemoveUserIdFromHomes < ActiveRecord::Migration[8.0]
  def change
    remove_column :homes, :user_id, :integer
  end
end
