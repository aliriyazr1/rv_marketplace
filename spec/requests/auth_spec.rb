require 'rails_helper'

RSpec.describe 'Auth', type: :request do
  describe 'POST /auth/register' do
    it 'registers a new user and returns 201 with token and user data' do
      post '/auth/register', params: {
        name: 'Alice', email: 'alice@test.com',
        password: 'password123', password_confirmation: 'password123'
      }.to_json, headers: { 'Content-Type' => 'application/json' }

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json['token']).to be_present
      expect(json['user']['user_id']).to be_present
      expect(json['user']['name']).to eq('Alice')
      expect(json['user']['email']).to eq('alice@test.com')
      expect(json['user']).not_to have_key('password_digest')
    end

    it 'returns 422 when name is missing' do
      post '/auth/register', params: {
        email: 'noname@test.com',
        password: 'password123', password_confirmation: 'password123'
      }.to_json, headers: { 'Content-Type' => 'application/json' }

      expect(response).to have_http_status(:unprocessable_entity)
    end

    it 'returns 422 when email is a duplicate' do
      create(:user, email: 'taken@test.com')

      post '/auth/register', params: {
        name: 'Dup', email: 'taken@test.com',
        password: 'password123', password_confirmation: 'password123'
      }.to_json, headers: { 'Content-Type' => 'application/json' }

      expect(response).to have_http_status(:unprocessable_entity)
    end

    it 'returns 422 when password confirmation does not match' do
      post '/auth/register', params: {
        name: 'Bad', email: 'bad@test.com',
        password: 'password123', password_confirmation: 'wrong'
      }.to_json, headers: { 'Content-Type' => 'application/json' }

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe 'POST /auth/login' do
    let!(:user) { create(:user, email: 'login@test.com', password: 'password123') }

    it 'returns 200 with token on valid credentials' do
      post '/auth/login', params: {
        email: 'login@test.com', password: 'password123'
      }.to_json, headers: { 'Content-Type' => 'application/json' }

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['token']).to be_present
      expect(json['user']['user_id']).to eq(user.id)
    end

    it 'returns 401 with wrong password' do
      post '/auth/login', params: {
        email: 'login@test.com', password: 'wrongpassword'
      }.to_json, headers: { 'Content-Type' => 'application/json' }

      expect(response).to have_http_status(:unauthorized)
      json = JSON.parse(response.body)
      expect(json['error']).to eq('Invalid email or password')
    end

    it 'returns 401 with unknown email' do
      post '/auth/login', params: {
        email: 'nobody@test.com', password: 'password123'
      }.to_json, headers: { 'Content-Type' => 'application/json' }

      expect(response).to have_http_status(:unauthorized)
    end
  end
end
