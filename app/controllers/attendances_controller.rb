# app/controllers/attendances_controller.rb
class AttendancesController < ApplicationController
  before_action :authenticate_user!

  def new
    @attendance = Attendance.new
    @routes = Route.where(date: Date.today)
  end

  def create
    # Verifique se o usuário foi encontrado pelo QR Code ou ID
    @user = if params[:qr_code].present?
              User.find_by(qr_code: params[:qr_code])
            elsif params[:user_id].present?
              User.find_by(user_id: params[:user_id])
    end

    unless @user
      redirect_to new_attendance_path, alert: 'Usuário não encontrado'
      return
    end

    @route = Route.find(params[:route_id])

    # Verificar se já existe presença registrada para hoje
    if Attendance.exists?(user: @user, route: @route, date: Date.today)
      redirect_to route_path(@route), notice: 'Presença já registrada hoje'
      return
    end

    @attendance = Attendance.new(
      user: @user,
      route: @route,
      date: Date.today,
      time: Time.now,
      latitude: params[:latitude],
      longitude: params[:longitude]
    )

    if @attendance.save
      redirect_to route_path(@route), notice: 'Presença registrada com sucesso'
    else
      @routes = Route.where(date: Date.today)
      render :new
    end
  end

  def scan
    @routes = Route.where(date: Date.today)
  end

  def manual_entry
    @routes = Route.where(date: Date.today)
  end

  private

  def attendance_params
    params.require(:attendance).permit(:route_id, :user_id, :latitude, :longitude)
  end
end
