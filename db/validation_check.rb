# User Validation
user = User.new(name: "", email: "invalid")
puts "User valid?: #{user.valid?}"
puts "User errors: #{user.errors.full_messages}"

# Home Validation
home = Home.new(name: "", address: "a" * 256)
puts "Home valid?: #{home.valid?}"
puts "Home errors: #{home.errors.full_messages}"

# Cat Validation
cat = Cat.new(name: "", status: "invalid_status")
puts "Cat valid?: #{cat.valid?}"
puts "Cat errors: #{cat.errors.full_messages}"

# Visit Validation
visit = Visit.new(arrived_at: 1.day.from_now, left_at: 1.day.ago, food_amount: -1)
puts "Visit valid?: #{visit.valid?}"
puts "Visit errors: #{visit.errors.full_messages}"
