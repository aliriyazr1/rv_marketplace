class AuthController < ApplicationController
    def register
        user = User.new(user_params)
        if user.save
            token = JwtService.encode({ user_id: user.id, exp: 24.hours.from_now.to_i })
            return render json: { token: token, user: { id: user.id, name: user.name, email: user.email } }, status: :created # Status code: 201
        else
            return render json: { errors: user.errors.full_messages }, status: :unprocessable_entity # Status code: 422
        end
    end

    def login
        user = User.find_by(email: params[:email])
        if user&.authenticate(params[:password]) # Hashes the given password and compares to the stored digest
            token = JwtService.encode({ user_id: user.id, exp: 24.hours.from_now.to_i })
            return render json: { token: token, user: { id: user.id, name: user.name, email: user.email } }
        else
            return render json: { error: 'Invalid email or password' }, status: :unauthorized # Status code: 401
        end
    end

    private

    def user_params
        params.permit(:name, :email, :password, :password_confirmation)
    end
end