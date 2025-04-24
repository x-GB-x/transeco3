class LocationController < ApplicationController
  before_action :authenticate_user!

  # Atualizar a localização atual do veículo (para motoristas)
  def update
    if current_user.driver?
      route = Route.find(params[:route_id])
      if route.update(current_latitude: params[:latitude], current_longitude: params[:longitude])
        render json: { success: true }
      else
        render json: { success: false, errors: route.errors.full_messages }, status: :unprocessable_entity
      end
    else
      render json: { success: false, error: 'Não autorizado' }, status: :unauthorized
    end
  end

  # Para obter a localização atual do veículo (para os alunos)
  def show
    route = Route.find(params[:route_id])
    render json: {
      latitude: route.current_latitude,
      longitude: route.current_longitude,
      updated_at: route.updated_at
    }
  end
end
