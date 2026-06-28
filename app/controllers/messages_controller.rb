class MessagesController < ApplicationController
    before_action :authenticate_user!, only: [:index, :create]

    def index
        listing = RvListing.find(params[:listing_id])

        # Check if the current user has ever sent a message on this listing
        user_has_messages = listing.messages.where(user: current_user).exists?
        is_owner = listing.user == current_user

        # Only the listing owner and participants (users who have messaged) can
        # view messages. A random user with no connection to this listing gets 403.
        unless is_owner || user_has_messages
            return render json: { error: 'Not authorised to view these messages' }, status: :forbidden
        end

        # Message.visible_to handles privacy filtering
        # Owner sees all messages on the listing.
        # Hirer sees only messages where they are the sender or recipient.
        # .includes(:user, :recipient) eager loads both associated users so the
        # serializer can access them without triggering N+1 queries.
        messages = Message.visible_to(current_user, listing).includes(:user, :recipient)

        return render json: { messages: MessageSerializer.serialize_collection(messages) }
    end

    def create
        listing = RvListing.find(params[:listing_id])
        is_owner = listing.user == current_user

        if is_owner
            # When owner replies, they must specify which hirer they are replying to.
            # Without this, a listing with multiple hirers messaging would have no way
            # to know who the owner's reply is directed at.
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
            recipient = listing.user # When a hirer sends a message, the recipient is always the listing owner
        end

        # Build through the listing association so rv_listing_id is set automatically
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

    # Only content is permitted from the client.
    # recipient_id is deliberately excluded since it is derived from context
    # in the action above to prevent hirers from spoofing their recipient.
    def message_params
        params.permit(:content)
    end
end
