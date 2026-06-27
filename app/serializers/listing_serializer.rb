class ListingSerializer
  def self.serialize(listing)
    {
      listing_id: listing.id,
      title: listing.title,
      description: listing.description,
      location: listing.location,
      price_per_day: listing.price_per_day.to_f,
      owner_id: listing.user_id
    }
  end

  def self.serialize_collection(listings)
    listings.map { |l| serialize(l) }
  end
end
