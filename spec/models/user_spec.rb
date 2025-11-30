require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'validations' do
    it 'is valid with valid attributes' do
      user = User.new(name: 'Test User', email: 'test@example.com')
      expect(user).to be_valid
    end

    it 'is invalid without a name' do
      user = User.new(name: nil, email: 'test@example.com')
      expect(user).to be_invalid
      expect(user.errors[:name]).to include("can't be blank")
    end

    it 'is invalid with a name longer than 50 characters' do
      user = User.new(name: 'a' * 51, email: 'test@example.com')
      expect(user).to be_invalid
      expect(user.errors[:name]).to include("is too long (maximum is 50 characters)")
    end

    it 'is invalid without an email' do
      user = User.new(name: 'Test User', email: nil)
      expect(user).to be_invalid
      expect(user.errors[:email]).to include("can't be blank")
    end

    it 'is invalid with a duplicate email' do
      User.create!(name: 'Existing User', email: 'test@example.com')
      user = User.new(name: 'New User', email: 'test@example.com')
      expect(user).to be_invalid
      expect(user.errors[:email]).to include("has already been taken")
    end

    it 'is invalid with an invalid email format' do
      user = User.new(name: 'Test User', email: 'invalid_email')
      expect(user).to be_invalid
      expect(user.errors[:email]).to include("is invalid")
    end
  end
end
