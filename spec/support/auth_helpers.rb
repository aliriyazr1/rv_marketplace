module AuthHelpers
  def auth_headers(user)
    token = JwtService.encode({ user_id: user.id, exp: 24.hours.from_now.to_i })
    { 'Authorization' => "Bearer #{token}", 'Content-Type' => 'application/json' }
  end
end
