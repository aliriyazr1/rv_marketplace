class Booking < ApplicationRecord
  # Hirer who made the booking request
  belongs_to :user
  belongs_to :rv_listing

  # Both dates are required to define the hire period
  validates :start_date, presence: true
  validates :end_date, presence: true

  # Status must be one of these three values only. Creates array: ['pending', 'confirmed', 'rejected'].
  # - pending: default when a hirer creates a booking request
  # - confirmed: owner has accepted the request
  # - rejected: owner has declined the request
  validates :status, presence: true, inclusion: { in: %w[pending confirmed rejected] }
end
