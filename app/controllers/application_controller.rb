class ApplicationController < ActionController::API
    # For not found errors
    rescue_from ActiveRecord::RecordNotFound do
        render json: { error: 'Not found' }, status: :not_found # Status code: 404
    end

    private

    def authenticate_user!
        token = request.headers['Authorization']&.split(' ')&.last
        decoded = JwtService.decode(token)
        @current_user = User.find(decoded[0]['user_id'])

    rescue JWT::DecodeError, ActiveRecord::RecordNotFound
        return render json: { error: 'Unauthorized' }, status: :unauthorized # Status code: 401
    end

    # Helper to return the current user
    def current_user
        @current_user
    end
end