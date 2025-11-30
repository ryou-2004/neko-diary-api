# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

# ユーザー作成
user = User.find_or_create_by!(email: 'test@example.com') do |u|
  u.name = 'テストユーザー'
end

# ホーム作成
Home.find_or_create_by!(user: user) do |h|
  h.name = 'マイホーム'
  h.address = '東京都猫区'
end

puts "初期データの投入が完了しました"
