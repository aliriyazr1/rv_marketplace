class User < ApplicationRecord
    # Adds password= and authenticate() methods. Stores a bcrypt hash in
    # password_digest rather than the plain text password. Never stores
    # plain text passwords. Also validates password presence on creation.
    has_secure_password

    # Model Associations
    has_many :rv_listings
    has_many :bookings
    has_many :messages

    validates :name, presence: true # User without a name is not a valid account

    # Email required and must be unique. case_sensitive: false means
    # abc@test.com and ABC@test.com are treated as the same email.
    validates :email, presence: true, uniqueness: { case_sensitive: false }
end
