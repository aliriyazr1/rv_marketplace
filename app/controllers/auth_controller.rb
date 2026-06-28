# Handles user registration and login
class AuthController < ApplicationController
    def register
        user = User.new(user_params)
        if user.save
            token = JwtService.encode({ user_id: user.id, exp: 24.hours.from_now.to_i }) # Encode the user's id into a JWT token valid for 24 hours

            # Return token so client can use it immediately for requests without needing to log in separately
            return render json: { token: token, user: UserSerializer.serialize(user) }, status: :created # Status code: 201
        else
            return render json: { errors: user.errors.full_messages }, status: :unprocessable_entity # Status code: 422
        end
    end

    def login
        user = User.find_by(email: params[:email])

        # authenticate() is provided by has_secure_password: it bcrypt-hashes
        # the given password and compares it to the stored password_digest.
        # Returns the user object if the password matches, false if it does not.
        if user&.authenticate(params[:password])
            token = JwtService.encode({ user_id: user.id, exp: 24.hours.from_now.to_i })
            return render json: { token: token, user: UserSerializer.serialize(user) }
        else
            return render json: { error: 'Invalid email or password' }, status: :unauthorized # Status code: 401
        end
    end

    private

    # Whitelists the parameters allowed when creating a user.
    # password_confirmation is optional but validated by has_secure_password
    # if provided then both fields must match for the user to save.
    def user_params
        params.permit(:name, :email, :password, :password_confirmation)
    end
end
