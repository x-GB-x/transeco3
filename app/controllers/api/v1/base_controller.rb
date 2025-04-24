# app/controllers/api/v1/base_controller.rb
module Api
  module V1
    class BaseController < ActionController::API
      include ActionController::HttpAuthentication::Token::ControllerMethods

      protected

      def authenticate
        authenticate_token || render_unauthorized
      end

      def authenticate_token
        authenticate_with_http_token do |token, options|
          @current_user = User.find_by(api_token: token)
        end
      end

      def render_unauthorized
        render json: { error: 'Acesso não autorizado' }, status: :unauthorized
      end

      def current_user
        @current_user
      end
    end
  end
end
