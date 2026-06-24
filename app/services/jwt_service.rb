class JwtService
    SECRET = Rails.application.secret_key_base

    def self.encode(payload)
      JWT.encode(payload, SECRET, 'HS256')
    end

  #TODO: Accessing decoded[0]["user_id"] will crash if token is invalid or expired so use this with try/catch in ApplicationController
    def self.decode(token)
      JWT.decode(token, SECRET, true, algorithm: 'HS256')
    end
end