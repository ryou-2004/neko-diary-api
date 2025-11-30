class AddAuthFieldsToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :reset_password_token, :string
    add_column :users, :reset_password_sent_at, :datetime
    add_column :users, :access_token, :string
    add_column :users, :access_token_expires_at, :datetime
    add_column :users, :email_confirmed_at, :datetime
    add_column :users, :confirmation_token, :string
    add_column :users, :confirmation_sent_at, :datetime
    
    # インデックスを追加
    add_index :users, :reset_password_token, unique: true
    add_index :users, :access_token, unique: true
    add_index :users, :confirmation_token, unique: true
    
    # emailとpassword_digestをnullableに変更
    change_column_null :users, :email, true
    change_column_null :users, :password_digest, true
  end
end
