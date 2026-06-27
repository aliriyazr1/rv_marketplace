class BookingSerializer
  def self.serialize(booking)
    {
      booking_id: booking.id,
      status: booking.status,
      start_date: booking.start_date,
      end_date: booking.end_date,
      hirer_id: booking.user_id,
      owner_id: booking.rv_listing.user_id,
      listing_id: booking.rv_listing_id
    }
  end

  def self.serialize_collection(bookings)
    bookings.map { |b| serialize(b) }
  end
end
