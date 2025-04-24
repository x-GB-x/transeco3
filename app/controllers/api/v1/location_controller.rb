# app/controllers/api/v1/location_controller.rb
module Api
  module V1
    class LocationController < ApplicationController
      skip_before_action :verify_authenticity_token
      before_action :authenticate_driver_api, only: [:update]

      # Atualizar localização do veículo (para driver app)
      def update
        route = Route.find(params[:route_id])

        if route.update(
          current_latitude: params[:latitude],
          current_longitude: params[:longitude]
        )
          render json: { success: true }
        else
          render json: { success: false, errors: route.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # Obter localização atual do veículo (para app do aluno)
      def show
        route = Route.find(params[:route_id])

        render json: {
          route_id: route.id,
          latitude: route.current_latitude,
          longitude: route.current_longitude,
          updated_at: route.updated_at,
          next_stop: next_stop_info(route)
        }
      end

      private

      def authenticate_driver_api
        # Implementar autenticação via API key ou token JWT
        api_key = request.headers['X-API-Key']
        @driver = Driver.find_by(api_key: api_key)

        unless @driver
          render json: { success: false, error: 'Não autorizado' }, status: :unauthorized
        end
      end

      def next_stop_info(route)
        current_time = Time.now
        next_stop = route.route_points
                         .where('stop_time > ?', current_time)
                         .order(stop_time: :asc)
                         .first

        if next_stop
          {
            id: next_stop.id,
            description: next_stop.description,
            stop_time: next_stop.formatted_time,
            latitude: next_stop.latitude,
            longitude: next_stop.longitude
          }
        else
          nil
        end
      end
    end
  end
end
