class BookingsController < ApplicationController
    before_action :authenticate_user!, only: [:index, :create, :confirm, :reject]

    def index
        hirer_bookings = current_user.bookings.includes(:rv_listing)
        owner_bookings = Booking.joins(:rv_listing).where(rv_listings: { user_id: current_user.id }).includes(:rv_listing)
        return render json: { hirer_bookings: BookingSerializer.serialize_collection(hirer_bookings), owner_bookings: BookingSerializer.serialize_collection(owner_bookings) }
    end  

    def create
        listing = RvListing.find(params[:listing_id])
        if (listing.user == current_user) # If the owner tries to make a booking for their own RV
            return render json: { error: 'The owner of the RV Listing cannot create a booking' }, status: :forbidden # Status code: 403
        end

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

        booking.status = 'confirmed'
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

        booking.status = 'rejected'
        if booking.save
            return render json: { booking: BookingSerializer.serialize(booking) }, status: :ok # Status code: 200
        else
            return render json: { errors: booking.errors.full_messages }, status: :unprocessable_entity # Status code: 422
        end
    end

    private

    def booking_params
        params.permit(:start_date, :end_date)
    end
end