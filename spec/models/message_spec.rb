require 'rails_helper'

RSpec.describe Message, type: :model do
  describe 'associations' do
    it { should belong_to(:user) }
    it { should belong_to(:rv_listing) }
    it { should belong_to(:recipient).class_name('User').optional }
  end

  describe 'validations' do
    it 'is valid with valid attributes' do
      message = build(:message)
      expect(message).to be_valid
    end

    it 'is invalid without content' do
      message = build(:message, content: nil)
      expect(message).not_to be_valid
    end

    it 'is invalid when content exceeds 2000 characters' do
      message = build(:message, content: 'a' * 2001)
      expect(message).not_to be_valid
    end
  end

  describe '.visible_to scope' do
    let(:owner) { create(:user) }
    let(:hirer) { create(:user) }
    let(:other_hirer) { create(:user) }
    let(:listing) { create(:rv_listing, user: owner) }

    let!(:hirer_message) { create(:message, user: hirer, recipient: owner, rv_listing: listing) }
    let!(:owner_reply) { create(:message, user: owner, recipient: hirer, rv_listing: listing) }
    let!(:other_hirer_message) { create(:message, user: other_hirer, recipient: owner, rv_listing: listing) }

    it 'returns all messages on the listing for the owner' do
      messages = Message.visible_to(owner, listing)
      expect(messages).to contain_exactly(hirer_message, owner_reply, other_hirer_message)
    end

    it 'returns only messages where the hirer is sender or recipient' do
      messages = Message.visible_to(hirer, listing)
      expect(messages).to contain_exactly(hirer_message, owner_reply)
      expect(messages).not_to include(other_hirer_message)
    end
  end
end
