require 'rails_helper'

RSpec.describe 'Listings', type: :request do
  let(:owner) { create(:user) }
  let(:other_user) { create(:user) }

  describe 'GET /listings' do
    it 'returns 200 with all listings (no auth required)' do
      create_list(:rv_listing, 3, user: owner)

      get '/listings'

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['listings'].length).to eq(3)
      expect(json['listings'].first).to have_key('listing_id')
      expect(json['listings'].first).to have_key('owner_id')
      expect(json['listings'].first).not_to have_key('user_id')
    end
  end

  describe 'GET /listings/:id' do
    it 'returns 200 with listing data including listing_id and owner_id' do
      listing = create(:rv_listing, user: owner)

      get "/listings/#{listing.id}"

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['listing']['listing_id']).to eq(listing.id)
      expect(json['listing']['owner_id']).to eq(owner.id)
    end

    it 'returns 404 for non-existent listing' do
      get '/listings/999999'

      expect(response).to have_http_status(:not_found)
      json = JSON.parse(response.body)
      expect(json['error']).to eq('Not found')
    end
  end

  describe 'POST /listings' do
    it 'creates a listing and returns 201' do
      post '/listings', params: {
        title: 'My RV', description: 'Great RV', location: 'Brisbane', price_per_day: 150
      }.to_json, headers: auth_headers(owner)

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json['listing']['listing_id']).to be_present
      expect(json['listing']['owner_id']).to eq(owner.id)
      expect(json['listing']['title']).to eq('My RV')
    end

    it 'returns 401 without a token' do
      post '/listings', params: {
        title: 'My RV', description: 'Great RV', location: 'Brisbane', price_per_day: 150
      }.to_json, headers: { 'Content-Type' => 'application/json' }

      expect(response).to have_http_status(:unauthorized)
    end

    it 'returns 422 when title is missing' do
      post '/listings', params: {
        description: 'No title', location: 'Brisbane', price_per_day: 150
      }.to_json, headers: auth_headers(owner)

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe 'PATCH /listings/:id' do
    let!(:listing) { create(:rv_listing, user: owner) }

    it 'updates the listing and returns 200' do
      patch "/listings/#{listing.id}", params: {
        title: 'Updated Title'
      }.to_json, headers: auth_headers(owner)

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['listing']['title']).to eq('Updated Title')
    end

    it 'returns 403 when non-owner tries to update' do
      patch "/listings/#{listing.id}", params: {
        title: 'Hacked'
      }.to_json, headers: auth_headers(other_user)

      expect(response).to have_http_status(:forbidden)
    end

    it 'returns 401 without a token' do
      patch "/listings/#{listing.id}", params: {
        title: 'No auth'
      }.to_json, headers: { 'Content-Type' => 'application/json' }

      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe 'DELETE /listings/:id' do
    let!(:listing) { create(:rv_listing, user: owner) }

    it 'deletes the listing and returns 200' do
      delete "/listings/#{listing.id}", headers: auth_headers(owner)

      expect(response).to have_http_status(:ok)
      expect(RvListing.find_by(id: listing.id)).to be_nil
    end

    it 'returns 403 when non-owner tries to delete' do
      delete "/listings/#{listing.id}", headers: auth_headers(other_user)

      expect(response).to have_http_status(:forbidden)
    end

    it 'returns 401 without a token' do
      delete "/listings/#{listing.id}", headers: { 'Content-Type' => 'application/json' }

      expect(response).to have_http_status(:unauthorized)
    end
  end
end
