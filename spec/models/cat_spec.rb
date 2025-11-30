require 'rails_helper'

RSpec.describe Cat, type: :model do
  let(:user) { User.create(name: 'Test User', email: 'test@example.com') }
  let(:home) { Home.create(name: 'My Home', user: user) }

  describe 'validations' do
    it 'is valid with valid attributes' do
      cat = Cat.new(name: 'Tama', status: 'active', home: home)
      expect(cat).to be_valid
    end

    it 'is invalid without a name' do
      cat = Cat.new(name: nil, home: home)
      expect(cat).to be_invalid
      expect(cat.errors[:name]).to include("can't be blank")
    end

    it 'is invalid with a name longer than 50 characters' do
      cat = Cat.new(name: 'a' * 51, home: home)
      expect(cat).to be_invalid
      expect(cat.errors[:name]).to include("is too long (maximum is 50 characters)")
    end

    it 'is invalid with an invalid status' do
      cat = Cat.new(name: 'Tama', status: 'invalid', home: home)
      expect(cat).to be_invalid
      expect(cat.errors[:status]).to include("is not included in the list")
    end
  end
end
