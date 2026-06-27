class User < ApplicationRecord
    has_secure_password
    has_many :rv_listings
    has_many :bookings
    has_many :messages

    validates :name, presence: true
    validates :email, presence: true, uniqueness: { case_sensitive: false }
end
