require 'rails_helper'

RSpec.describe 'Messages', type: :request do
  let(:owner) { create(:user) }
  let(:hirer) { create(:user) }
  let(:listing) { create(:rv_listing, user: owner) }

  describe 'POST /listings/:listing_id/messages' do
    it 'hirer sends message and recipient_id is auto-set to owner' do
      post "/listings/#{listing.id}/messages", params: {
        content: 'Is this available?'
      }.to_json, headers: auth_headers(hirer)

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json['message']['sender_id']).to eq(hirer.id)
      expect(json['message']['recipient_id']).to eq(owner.id)
      expect(json['message']['listing_id']).to eq(listing.id)
      expect(json['message']['content']).to eq('Is this available?')
      expect(json['message']).to have_key('sent_at')
    end

    it 'owner sends message with recipient_id and returns 201' do
      post "/listings/#{listing.id}/messages", params: {
        content: 'Yes it is!', recipient_id: hirer.id
      }.to_json, headers: auth_headers(owner)

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json['message']['sender_id']).to eq(owner.id)
      expect(json['message']['recipient_id']).to eq(hirer.id)
    end

    it 'owner sends message without recipient_id and gets 422' do
      post "/listings/#{listing.id}/messages", params: {
        content: 'Hello?'
      }.to_json, headers: auth_headers(owner)

      expect(response).to have_http_status(:unprocessable_entity)
      json = JSON.parse(response.body)
      expect(json['error']).to eq('Owner must specify a recipient')
    end

    it 'returns 401 without a token' do
      post "/listings/#{listing.id}/messages", params: {
        content: 'Sneaky'
      }.to_json, headers: { 'Content-Type' => 'application/json' }

      expect(response).to have_http_status(:unauthorized)
    end

    it 'returns 422 with empty content' do
      post "/listings/#{listing.id}/messages", params: {
        content: ''
      }.to_json, headers: auth_headers(hirer)

      expect(response).to have_http_status(:unprocessable_entity)
      json = JSON.parse(response.body)
      expect(json['errors']).to include("Content can't be blank")
    end
  end

  describe 'GET /listings/:listing_id/messages' do
    let(:other_hirer) { create(:user) }

    before do
      create(:message, user: hirer, recipient: owner, rv_listing: listing, content: 'From hirer')
      create(:message, user: owner, recipient: hirer, rv_listing: listing, content: 'Owner reply')
      create(:message, user: other_hirer, recipient: owner, rv_listing: listing, content: 'Other hirer msg')
    end

    it 'owner sees all messages on the listing' do
      get "/listings/#{listing.id}/messages", headers: auth_headers(owner)

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['messages'].length).to eq(3)
      expect(json['messages'].first).to have_key('message_id')
      expect(json['messages'].first).to have_key('sender_id')
      expect(json['messages'].first).to have_key('recipient_id')
    end

    it 'hirer sees only their conversation with the owner' do
      get "/listings/#{listing.id}/messages", headers: auth_headers(hirer)

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['messages'].length).to eq(2)
      sender_ids = json['messages'].map { |m| m['sender_id'] }
      recipient_ids = json['messages'].map { |m| m['recipient_id'] }
      all_user_ids = (sender_ids + recipient_ids).uniq
      expect(all_user_ids).to contain_exactly(hirer.id, owner.id)
    end

    it 'returns 403 for non-participant' do
      non_participant = create(:user)

      get "/listings/#{listing.id}/messages", headers: auth_headers(non_participant)

      expect(response).to have_http_status(:forbidden)
      json = JSON.parse(response.body)
      expect(json['error']).to be_present
    end

    it 'returns 401 without a token' do
      get "/listings/#{listing.id}/messages", headers: { 'Content-Type' => 'application/json' }

      expect(response).to have_http_status(:unauthorized)
    end
  end
end
