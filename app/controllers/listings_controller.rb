class ListingsController < ApplicationController
    before_action :authenticate_user!, only: [:create, :update, :destroy] # index and show are public since anyone can browse listings without logging in

    def index
        listings = RvListing.all
        return render json: { listings: ListingSerializer.serialize_collection(listings) }
    end

    def show
        # If listing not found, is handled by ActiveRecord::RecordNotFound in ApplicationController
        listing = RvListing.find(params[:id])
        return render json: { listing: ListingSerializer.serialize(listing) }
    end

    def create
        # Build the listing through the current user's association so user_id is set automatically
        new_listing = current_user.rv_listings.build(listing_params)
        if new_listing.save
            return render json: { listing: ListingSerializer.serialize(new_listing) }, status: :created # Status code: 201
        else
            return render json: { errors: new_listing.errors.full_messages }, status: :unprocessable_entity # Status code: 422
        end
    end

    def update
        listing = RvListing.find(params[:id])
        
        # Only the owner of this specific listing can update it
        if !(listing.user_id == current_user.id)
            return render json: { error: 'Not the owner of this listing' }, status: :forbidden # Status code: 403
        end

        if listing.update(listing_params)
            return render json: { listing: ListingSerializer.serialize(listing) }, status: :ok # Status code: 200
        else
            return render json: { errors: listing.errors.full_messages }, status: :unprocessable_entity # Status code: 422
        end
    end

    def destroy
        listing = RvListing.find(params[:id])

        # Only the owner of this specific listing can delete it
        if !(listing.user_id == current_user.id)
            return render json: { error: 'Not the owner of this listing' }, status: :forbidden # Status code: 403
        end

        listing.destroy()
        return render json: { message: 'Listing deleted successfully' }, status: :ok # Status code: 200
    end

    private

    # Whitelists the fields a client can supply when creating or updating a listing.
    def listing_params
        params.permit(:title, :description, :location, :price_per_day)
    end
end
