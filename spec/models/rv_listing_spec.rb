require 'rails_helper'

RSpec.describe RvListing, type: :model do
  describe 'associations' do
    it { should belong_to(:user) }
    it { should have_many(:bookings) }
    it { should have_many(:messages) }
  end

  describe 'validations' do
    it 'is valid with valid attributes' do
      listing = build(:rv_listing)
      expect(listing).to be_valid
    end

    it 'is invalid without a title' do
      listing = build(:rv_listing, title: nil)
      expect(listing).not_to be_valid
    end

    it 'is invalid without a description' do
      listing = build(:rv_listing, description: nil)
      expect(listing).not_to be_valid
    end

    it 'is invalid without a location' do
      listing = build(:rv_listing, location: nil)
      expect(listing).not_to be_valid
    end

    it 'is invalid without a price_per_day' do
      listing = build(:rv_listing, price_per_day: nil)
      expect(listing).not_to be_valid
    end
  end
end
