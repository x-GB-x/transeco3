class RoutesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_route, only: [ :show, :edit, :update, :destroy ]
  before_action :authorize_admin, only: [:new, :create, :edit, :update, :destroy]

  def index
    @routes = if current_user.admin? || current_user.driver?
      Route.all
    else
    # Para estudantes, mostrar apenas rotas relevantes
    # Você precisará ajustar esta lógica com base em como os estudantes são vinculados às rotas
      Route.all
    end
  end

  def show
    @route_points = @route.route_points.order(:stop_time)
    @vehicle_location = {
      latitude: @route.current_latitude || @route_points.first&.latitude,
      longitude: @route.current_longitude || @route_points.first&.longitude
    }
  end

  def new
    @route = Route.new
  end

  def create
    @route = Route.new(route_params)
    if @route.save
      redirect_to @route, notice: 'Rota criada com sucesso.'
    else
      render :new
    end
  end

  def edit
  end

  def update
    if @route.update(route_params)
      redirect_to @route, notice: 'Rota atualizada com sucesso.'
    else
      render :edit
    end
  end

  def destroy
    @route.destroy
    redirect_to routes_path, notice: 'Rota excluída com sucesso.'
  end

  private

  def set_route
    @route = Route.find(params[:id])
  end

  def route_params
    params.require(:route).permit(:name, :date, :driver_id)
  end

  def authorize_admin
    unless current_user.admin? || current_user.driver?
      redirect_to root_path, alert: 'Acesso não autorizado.'
    end
  end
end
