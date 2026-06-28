class RvListing < ApplicationRecord
  # Every listing must belong to an owner. Owner's id stored as user_id on this table.
  belongs_to :user
  has_many :bookings
  has_many :messages

  # All fields are required
  validates :title, presence: true
  validates :description, presence: true
  validates :location, presence: true
  validates :price_per_day, presence: true, numericality: { greater_than: 0 }
end
