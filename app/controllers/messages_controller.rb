class MessagesController < ApplicationController
    before_action :authenticate_user!, only: [:index, :create]

    def index
        listing = RvListing.find(params[:listing_id])
        user_has_messages = listing.messages.where(user: current_user).exists?
        is_owner = listing.user == current_user

        unless is_owner || user_has_messages
            return render json: { error: 'Not authorised to view these messages' }, status: :forbidden
        end

        messages = Message.visible_to(current_user, listing).includes(:user)

        return render json: { messages: messages }
    end

    def create
        listing = RvListing.find(params[:listing_id])
        new_message = listing.messages.build(message_params)
        new_message.user = current_user

        if new_message.save
            return render json: { message: new_message }, status: :created # Status code: 201
        else
            return render json: { errors: new_message.errors.full_messages }, status: :unprocessable_entity # Status code: 422
        end
    end    

    private

    def message_params
        params.permit(:content)
    end
end