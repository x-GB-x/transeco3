# app/controllers/api/v1/attendances_controller.rb
module Api
  module V1
    class AttendancesController < BaseController
      before_action :authenticate

      def create
        route = Route.find(params[:route_id])

        # Procurar usuário pelo QR code ou ID
        user = if params[:qr_code].present?
                 User.find_by(qr_code: params[:qr_code])
        elsif params[:user_id].present?
                 User.find_by(user_id: params[:user_id])
        else
                 current_user
        end

        unless user
          render json: { success: false, error: 'Usuário não encontrado' }, status: :not_found
          return
        end

        # Verificar se já existe presença hoje
        if Attendance.exists?(user: user, route: route, date: Date.today)
          render json: {
            success: false,
            error: 'Presença já registrada hoje'
          }, status: :unprocessable_entity
          return
        end

        attendance = Attendance.new(
          user: user,
          route: route,
          date: Date.today,
          time: Time.now,
          latitude: params[:latitude],
          longitude: params[:longitude]
        )

        if attendance.save
          # Enviar email de confirmação
          UserMailer.attendance_confirmation(attendance).deliver_later if user.email.present?

          render json: {
            success: true,
            attendance: {
              id: attendance.id,
              date: attendance.date,
              time: attendance.time,
              user_name: user.name
            }
          }
        else
          render json: {
            success: false,
            errors: attendance.errors.full_messages
          }, status: :unprocessable_entity
        end
      end

      def index
        if params[:route_id].present?
          route = Route.find(params[:route_id])
          @attendances = route.attendances.includes(:user).order(date: :desc, time: :desc)
        elsif current_user.student?
          @attendances = current_user.attendances.order(date: :desc, time: :desc)
        else
          @attendances = Attendance.includes(:user, :route).order(date: :desc, time: :desc).limit(100)
        end

        render json: {
          success: true,
          attendances: @attendances.map { |attendance| attendance_to_json(attendance) }
        }
      end

      private

      def attendance_to_json(attendance)
        {
          id: attendance.id,
          date: attendance.date,
          time: attendance.time,
          user: {
            id: attendance.user.id,
            name: attendance.user.name
          },
          route: {
            id: attendance.route.id,
            name: attendance.route.name
          }
        }
      end
    end
  end
end
