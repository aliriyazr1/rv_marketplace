require 'rails_helper'

RSpec.describe Booking, type: :model do
  describe 'associations' do
    it { should belong_to(:user) }
    it { should belong_to(:rv_listing) }
  end

  describe 'validations' do
    it 'is valid with valid attributes' do
      booking = build(:booking)
      expect(booking).to be_valid
    end
  end

  describe 'status' do
    it 'defaults to pending when set by the factory' do
      booking = create(:booking)
      expect(booking.status).to eq('pending')
    end
  end
end
