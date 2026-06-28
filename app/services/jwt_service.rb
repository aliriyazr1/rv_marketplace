# Handles all JWT encoding, decoding
class JwtService
    # Secret Key used to sign and verify tokens
    SECRET = Rails.application.secret_key_base

    # Creates a signed JWT from a payload hash.
    # Example payload: { user_id: 1, exp: 24.hours.from_now.to_i }
    # exp is the Unix timestamp at which the token expires.
    def self.encode(payload)
      JWT.encode(payload, SECRET, 'HS256')
    end

    # Decodes and verifies a JWT string.
    # The third argument (true) means "verify the signature" (always true in production)
    # Returns an array: decoded[0] is the payload hash, decoded[1] is the header.
    # So decoded[0]["user_id"] gives back the user id that was encoded at login.
  
    # Raises JWT::DecodeError if the token is invalid, expired, or tampered with.
    # Always call this inside a rescue block, see ApplicationController.authenticate_user!
    def self.decode(token)
      JWT.decode(token, SECRET, true, algorithm: 'HS256')
    end
end
