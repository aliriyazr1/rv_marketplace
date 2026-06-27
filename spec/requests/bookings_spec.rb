require 'rails_helper'

RSpec.describe 'Bookings', type: :request do
  let(:owner) { create(:user) }
  let(:hirer) { create(:user) }
  let(:listing) { create(:rv_listing, user: owner) }

  describe 'POST /listings/:listing_id/bookings' do
    it 'creates a booking and returns 201 with hirer_id and owner_id' do
      post "/listings/#{listing.id}/bookings", params: {
        start_date: '2026-08-01', end_date: '2026-08-07'
      }.to_json, headers: auth_headers(hirer)

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json['booking']['booking_id']).to be_present
      expect(json['booking']['hirer_id']).to eq(hirer.id)
      expect(json['booking']['owner_id']).to eq(owner.id)
      expect(json['booking']['listing_id']).to eq(listing.id)
      expect(json['booking']['status']).to eq('pending')
    end

    it 'returns 403 when owner tries to book own listing' do
      post "/listings/#{listing.id}/bookings", params: {
        start_date: '2026-08-01', end_date: '2026-08-07'
      }.to_json, headers: auth_headers(owner)

      expect(response).to have_http_status(:forbidden)
      json = JSON.parse(response.body)
      expect(json['error']).to include('owner')
    end

    it 'returns 401 without a token' do
      post "/listings/#{listing.id}/bookings", params: {
        start_date: '2026-08-01', end_date: '2026-08-07'
      }.to_json, headers: { 'Content-Type' => 'application/json' }

      expect(response).to have_http_status(:unauthorized)
    end

    it 'returns 422 when start_date is missing' do
      post "/listings/#{listing.id}/bookings", params: {
        end_date: '2026-08-07'
      }.to_json, headers: auth_headers(hirer)

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe 'GET /bookings' do
    it 'returns hirer_bookings and owner_bookings with correct field names' do
      create(:booking, user: hirer, rv_listing: listing, status: 'pending')

      get '/bookings', headers: auth_headers(hirer)

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['hirer_bookings'].length).to eq(1)
      booking = json['hirer_bookings'].first
      expect(booking).to have_key('booking_id')
      expect(booking).to have_key('hirer_id')
      expect(booking).to have_key('owner_id')
      expect(booking).to have_key('listing_id')
      expect(booking).not_to have_key('user_id')
      expect(booking).not_to have_key('rv_listing_id')
    end

    it 'returns 401 without a token' do
      get '/bookings', headers: { 'Content-Type' => 'application/json' }

      expect(response).to have_http_status(:unauthorized)
    end

    it 'only shows bookings belonging to the current user' do
      other_hirer = create(:user)
      create(:booking, user: hirer, rv_listing: listing)
      create(:booking, user: other_hirer, rv_listing: listing)

      get '/bookings', headers: auth_headers(hirer)

      json = JSON.parse(response.body)
      expect(json['hirer_bookings'].length).to eq(1)
      expect(json['hirer_bookings'].first['hirer_id']).to eq(hirer.id)
    end
  end

  describe 'PATCH /bookings/:id/confirm' do
    let!(:booking) { create(:booking, user: hirer, rv_listing: listing, status: 'pending') }

    it 'confirms the booking when owner requests it' do
      patch "/bookings/#{booking.id}/confirm", headers: auth_headers(owner)

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['booking']['status']).to eq('confirmed')
      expect(json['booking']['booking_id']).to eq(booking.id)
    end

    it 'returns 403 when hirer tries to confirm' do
      patch "/bookings/#{booking.id}/confirm", headers: auth_headers(hirer)

      expect(response).to have_http_status(:forbidden)
    end

    it 'returns 401 without a token' do
      patch "/bookings/#{booking.id}/confirm", headers: { 'Content-Type' => 'application/json' }

      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe 'PATCH /bookings/:id/reject' do
    let!(:booking) { create(:booking, user: hirer, rv_listing: listing, status: 'pending') }

    it 'rejects the booking when owner requests it' do
      patch "/bookings/#{booking.id}/reject", headers: auth_headers(owner)

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['booking']['status']).to eq('rejected')
    end

    it 'returns 403 when non-owner tries to reject' do
      patch "/bookings/#{booking.id}/reject", headers: auth_headers(hirer)

      expect(response).to have_http_status(:forbidden)
    end

    it 'returns 401 without a token' do
      patch "/bookings/#{booking.id}/reject", headers: { 'Content-Type' => 'application/json' }

      expect(response).to have_http_status(:unauthorized)
    end
  end
end
