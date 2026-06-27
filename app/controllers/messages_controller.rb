class MessagesController < ApplicationController
    before_action :authenticate_user!, only: [:index, :create]

    def index
        listing = RvListing.find(params[:listing_id])
        user_has_messages = listing.messages.where(user: current_user).exists?
        is_owner = listing.user == current_user

        unless is_owner || user_has_messages
            return render json: { error: 'Not authorised to view these messages' }, status: :forbidden
        end

        messages = Message.visible_to(current_user, listing).includes(:user, :recipient)

        return render json: { messages: MessageSerializer.serialize_collection(messages) }
    end

    def create
        listing = RvListing.find(params[:listing_id])
        is_owner = listing.user == current_user

        if is_owner
            if params[:recipient_id].blank?
                return render json: { error: 'Owner must specify a recipient' }, status: :unprocessable_entity # Status code: 422
            end

            recipient = User.find_by(id: params[:recipient_id])
            if recipient.nil?
                return render json: { error: 'Recipient not found' }, status: :unprocessable_entity # Status code: 422
            end

            if recipient == current_user
                return render json: { error: 'Cannot send a message to yourself' }, status: :unprocessable_entity # Status code: 422
            end
        else
            recipient = listing.user
        end

        new_message = listing.messages.build(message_params)
        new_message.user = current_user
        new_message.recipient = recipient

        if new_message.save
            return render json: { message: MessageSerializer.serialize(new_message) }, status: :created # Status code: 201
        else
            return render json: { errors: new_message.errors.full_messages }, status: :unprocessable_entity # Status code: 422
        end
    end

    private

    def message_params
        params.permit(:content)
    end
end