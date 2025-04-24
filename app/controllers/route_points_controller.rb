class RoutePointsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_route
  before_action :authorize_admin

  def new
    @route_point = @route.route_points.new
  end

  def create
    @route_point = @route.route_points.new(route_point_params)
    if @route_point.save
      redirect_to route_path(@route), notice: 'Ponto de parada adicionado com sucesso.'
    else
      render :new
    end
  end

  def edit
    @route_point = @route.route_points.find(params[:id])
  end

  def update
    @route_point = @route.route_points.find(params[:id])
    if @route_point.update(route_point_params)
      redirect_to route_path(@route), notice: 'Ponto de parada atualizado com sucesso.'
    else
      render :edit
    end
  end

  def destroy
    @route_point = @route.route_points.find(params[:id])
    @route_point.destroy
    redirect_to route_path(@route), notice: 'Ponto de parada removido com sucesso.'
  end

  private

  def set_route
    @route = Route.find(params[:route_id])
  end

  def route_point_params
    params.require(:route_point).permit(:latitude, :longitude, :stop_time, :description)
  end

  def authorize_admin
    unless current_user.admin? || current_user.driver?
      redirect_to root_path, alert: 'Acesso não autorizado.'
    end
  end
end

