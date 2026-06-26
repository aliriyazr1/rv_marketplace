class Message < ApplicationRecord
  belongs_to :user
  belongs_to :rv_listing

  validates :content, presence: true, length: { maximum: 2000 }

  scope :visible_to, ->(user, listing) {
    if listing.user == user
      where(rv_listing: listing)
    else
      where(rv_listing: listing, user: [user, listing.user])
    end
  }
end
