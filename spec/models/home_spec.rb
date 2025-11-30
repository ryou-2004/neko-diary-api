require 'rails_helper'

RSpec.describe Home, type: :model do
  let(:user) { User.create(name: 'Test User', email: 'test@example.com') }

  describe 'validations' do
    it 'is valid with valid attributes' do
      home = Home.new(name: 'My Home', address: 'Tokyo', user: user)
      expect(home).to be_valid
    end

    it 'is invalid without a name' do
      home = Home.new(name: nil, user: user)
      expect(home).to be_invalid
      expect(home.errors[:name]).to include("can't be blank")
    end

    it 'is invalid with a name longer than 50 characters' do
      home = Home.new(name: 'a' * 51, user: user)
      expect(home).to be_invalid
      expect(home.errors[:name]).to include("is too long (maximum is 50 characters)")
    end

    it 'is invalid with an address longer than 255 characters' do
      home = Home.new(name: 'My Home', address: 'a' * 256, user: user)
      expect(home).to be_invalid
      expect(home.errors[:address]).to include("is too long (maximum is 255 characters)")
    end
  end
end
