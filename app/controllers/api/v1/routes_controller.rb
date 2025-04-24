# app/controllers/api/v1/routes_controller.rb
module Api
  module V1
    class RoutesController < BaseController
      before_action :authenticate

      def index
      @routes = if current_user.admin? || current_user.driver?
            Route.all.order(date: :desc)
      else
            # Para estudantes, mostrar apenas rotas relevantes
            Route.all.order(date: :desc)
      end

        render json: {
          success: true,
          routes: @routes.map { |route| route_to_json(route) }
        }
      end

      def show
        @route = Route.find(params[:id])

        render json: {
          success: true,
          route: route_to_json(@route, include_points: true)
        }
      end

      def today
        @route = Route.find_by(date: Date.today)

        if @route
          render json: {
            success: true,
            route: route_to_json(@route, include_points: true)
          }
        else
          render json: {
            success: false,
            error: 'Nenhuma rota para hoje'
          }, status: :not_found
        end
      end

      private

      def route_to_json(route, include_points: false)
        json = {
          id: route.id,
          name: route.name,
          date: route.date,
          current_latitude: route.current_latitude,
          current_longitude: route.current_longitude,
          updated_at: route.updated_at
        }

        if include_points
          json[:points] = route.route_points.order(stop_time: :asc).map do |point|
            {
              id: point.id,
              latitude: point.latitude,
              longitude: point.longitude,
              stop_time: point.stop_time,
              description: point.description
            }
          end
        end

        json
      end
    end
  end
end
