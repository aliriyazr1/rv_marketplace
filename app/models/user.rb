class User < ApplicationRecord
    has_many :rv_listings
    has_many :bookings
    has_many :messages
end
