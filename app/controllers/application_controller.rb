# Parent controller for all controllers in the app
class ApplicationController < ActionController::API
    # For not found errors
    rescue_from ActiveRecord::RecordNotFound do
        render json: { error: 'Not found' }, status: :not_found # Status code: 404
    end

    private

    # Called before any action that requires a logged-in user
    def authenticate_user!
        token = request.headers['Authorization']&.split(' ')&.last # Reads the JWT from the Authorization header
        decoded = JwtService.decode(token) # Decodes token to get user_id
        @current_user = User.find(decoded[0]['user_id']) # Loads the user from the database into @current_user

        # If the token is missing, invalid, expired, or the user no longer exists,
        # this renders 401 and the controller action never runs.
    rescue JWT::DecodeError, ActiveRecord::RecordNotFound
        return render json: { error: 'Unauthorized' }, status: :unauthorized # Status code: 401
    end

    # Helper to return the currently authenticated user
    def current_user
        @current_user
    end
end
