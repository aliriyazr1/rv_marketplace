class BookingsController < ApplicationController
    before_action :authenticate_user!, only: [:index, :create, :confirm, :reject] # All booking actions require authentication

    def index
        # Bookings where current_user is the hirer (user_id on bookings = current_user)
        # .includes(:rv_listing) eager loads the associated listing for each booking
        # so BookingSerializer can access booking.rv_listing.user_id (the owner_id)
        # without triggering a separate database query per booking (N+1 problem).
        hirer_bookings = current_user.bookings.includes(:rv_listing)

        # Bookings where current_user is the listing owner.
        # joins(:rv_listing) does a SQL JOIN between bookings and rv_listings so we
        # can filter on rv_listings.user_id in the WHERE clause.
        # In SQL: SELECT bookings.* FROM bookings
        #         INNER JOIN rv_listings ON rv_listings.id = bookings.rv_listing_id
        #         WHERE rv_listings.user_id = current_user.id
        owner_bookings = Booking.joins(:rv_listing).where(rv_listings: { user_id: current_user.id }).includes(:rv_listing)
        return render json: { hirer_bookings: BookingSerializer.serialize_collection(hirer_bookings), owner_bookings: BookingSerializer.serialize_collection(owner_bookings) }
    end  

    def create
        listing = RvListing.find(params[:listing_id])
        if (listing.user == current_user) # If the owner tries to make a booking for their own RV
            return render json: { error: 'The owner of the RV Listing cannot create a booking' }, status: :forbidden # Status code: 403
        end

        # Build through the listing association so rv_listing_id is set automatically.
        # Set user and status explicitly. Status is always 'pending' on creation; only the owner can change it.
        new_booking = listing.bookings.build(booking_params)
        new_booking.user = current_user
        new_booking.status = 'pending'

        if new_booking.save
            return render json: { booking: BookingSerializer.serialize(new_booking) }, status: :created # Status code: 201
        else
            return render json: { errors: new_booking.errors.full_messages }, status: :unprocessable_entity # Status code: 422
        end
    end

    def confirm
        booking = Booking.find(params[:id])
        listing = booking.rv_listing

        if (listing.user != current_user) # If the current user is not the RV Listing owner
            return render json: { error: 'Only the owner can confirm/reject a booking' }, status: :forbidden # Status code: 403
        end

        booking.status = 'confirmed' # Set status directly rather than through booking_params
        if booking.save
            return render json: { booking: BookingSerializer.serialize(booking) }, status: :ok # Status code: 200
        else
            return render json: { errors: booking.errors.full_messages }, status: :unprocessable_entity # Status code: 422
        end
    end

    def reject
        booking = Booking.find(params[:id])
        listing = booking.rv_listing

        if (listing.user != current_user) # If the current user is not the RV Listing owner
            return render json: { error: 'Only the owner can confirm/reject a booking' }, status: :forbidden # Status code: 403
        end

        booking.status = 'rejected' # Set status directly rather than through booking_params
        if booking.save
            return render json: { booking: BookingSerializer.serialize(booking) }, status: :ok # Status code: 200
        else
            return render json: { errors: booking.errors.full_messages }, status: :unprocessable_entity # Status code: 422
        end
    end

    private

    # Only start_date and end_date are permitted from the client. (To prevent a hirer from setting the status via the API)
    def booking_params
        params.permit(:start_date, :end_date)
    end
end
