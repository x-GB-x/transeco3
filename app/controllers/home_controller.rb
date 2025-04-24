class HomeController < ApplicationController
  before_action :authenticate_user!

  def index
    # Direcionar usuários para diferentes páginas iniciais com base no perfil
    if current_user.admin?
      @routes = Route.all
      render 'admin_dashboard'
    elsif current_user.driver?
      @routes = Route.where(driver_id: current_user.id)
      render 'driver_dashboard'
    else # Estudante
      @routes = Route.where(date: Date.today)
      render 'student_dashboard'
    end
  end
end
