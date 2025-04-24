# app/controllers/api/v1/sessions_controller.rb
module Api
  module V1
    class SessionsController < BaseController
      skip_before_action :authenticate, only: [:create]

      def create
        user = User.find_by(email: params[:email])

        if user && user.valid_password?(params[:password])
          # Gerar token API
          user.regenerate_api_token if user.api_token.blank?

          render json: {
            success: true,
            token: user.api_token,
            user: {
              id: user.id,
              name: user.name,
              email: user.email,
              role: user.role,
              qr_code: user.qr_code,
              user_id: user.user_id
            }
          }
        else
          render json: { success: false, error: 'Credenciais inválidas' }, status: :unauthorized
        end
      end

      def destroy
        if current_user
          current_user.update(api_token: nil)
          render json: { success: true }
        else
          render json: { success: false }, status: :unauthorized
        end
      end
    end
  end
end
