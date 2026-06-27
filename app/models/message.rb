class Message < ApplicationRecord
  belongs_to :user
  belongs_to :rv_listing
  belongs_to :recipient, class_name: 'User', optional: true

  validates :content, presence: true, length: { maximum: 2000 }

  scope :visible_to, ->(user, listing) {
    if listing.user == user
      where(rv_listing: listing)
    else
      where(rv_listing: listing).where('user_id = ? OR recipient_id = ?', user.id, user.id)
    end
  }
end
