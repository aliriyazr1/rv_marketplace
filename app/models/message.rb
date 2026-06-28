class Message < ApplicationRecord
  belongs_to :user # User who sent the message
  belongs_to :rv_listing # Listing this message is about

  # Intended recipient of the message. Uses class_name 'User' to tell Rails to look in 'users'
  belongs_to :recipient, class_name: 'User', optional: true 

  # Content must be present and capped at 2000 characters
  validates :content, presence: true, length: { maximum: 2000 }

  # Controls which messages a given user is allowed to see for a given listing.
  # Hirers see only their conversation with Owners (both when they are sender or receiver)
  # Owners see messages from all hirers
  scope :visible_to, ->(user, listing) {
    if listing.user == user # If 'user' is the owner of the rv listing
      where(rv_listing: listing) # Get messages WHERE rv_listing_id = listing_id (so all messages of the listing)
    else # if this is a hirer
      # Get messages WHERE rv_listing_id = listing_id AND (where the hirer is sender (i.e. user_id column) OR receiver (i.e. recipient_id column))
      where(rv_listing: listing).where('user_id = ? OR recipient_id = ?', user.id, user.id)
    end
  }
end
