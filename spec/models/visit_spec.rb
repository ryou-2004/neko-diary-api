require 'rails_helper'

RSpec.describe Visit, type: :model do
  let(:user) { User.create(name: 'Test User', email: 'test@example.com') }
  let(:home) { Home.create(name: 'My Home', user: user) }
  let(:cat) { Cat.create(name: 'Tama', home: home) }

  describe 'validations' do
    it 'is valid with valid attributes' do
      visit = Visit.new(arrived_at: Time.current, cat: cat, home: home)
      expect(visit).to be_valid
    end

    it 'is invalid without arrived_at' do
      visit = Visit.new(arrived_at: nil, cat: cat, home: home)
      expect(visit).to be_invalid
      expect(visit.errors[:arrived_at]).to include("can't be blank")
    end

    it 'is invalid with arrived_at in the future' do
      visit = Visit.new(arrived_at: 1.day.from_now, cat: cat, home: home)
      expect(visit).to be_invalid
      expect(visit.errors[:arrived_at]).to include("cannot be in the future")
    end

    it 'is invalid with left_at before arrived_at' do
      now = Time.current
      visit = Visit.new(arrived_at: now, left_at: now - 1.hour, cat: cat, home: home)
      expect(visit).to be_invalid
      expect(visit.errors[:left_at]).to include("must be after arrived_at")
    end

    it 'is invalid with negative food_amount' do
      visit = Visit.new(arrived_at: Time.current, food_amount: -1, cat: cat, home: home)
      expect(visit).to be_invalid
      expect(visit.errors[:food_amount]).to include("must be greater than or equal to 0")
    end
  end
end
