module Admin
  class ReportsController < ApplicationController
    before_action :authenticate_user!
    before_action :authorize_admin

    def index
      # Página principal dos relatórios
    end

    def attendance_report
      @start_date = params[:start_date] ? Date.parse(params[:start_date]) : Date.today.beginning_of_month
      @end_date = params[:end_date] ? Date.parse(params[:end_date]) : Date.today

      @attendances = Attendance.includes(:user)
                              .where(date: @start_date..@end_date)
                              .order(date: :desc, time: :desc)

      respond_to do |format|
        format.html
        format.csv do
          headers['Content-Disposition'] = "attachment; filename=\"presencas-#{@start_date}-a-#{@end_date}.csv\""
          headers['Content-Type'] ||= 'text/csv'
        end
        format.pdf do
          render pdf: "presencas-#{@start_date}-a-#{@end_date}",
                 template: "admin/reports/attendance_report",
                 layout: "pdf"
        end
      end
    end

    def route_report
      if params[:route_id].present?
        @route = Route.find_by(id: params[:route_id])

        if @route
          @attendances = @route.attendances.includes(:user).order(time: :asc)
          @attendance_rate = (@attendances.count.to_f / User.where(role: 'student').count * 100).round(2)

          respond_to do |format|
            format.html
            format.csv do
              headers['Content-Disposition'] = "attachment; filename=\"rota-#{@route.id}-#{Date.today}.csv\""
              headers['Content-Type'] ||= 'text/csv'
            end
            format.pdf do
              render pdf: "rota-#{@route.id}-#{Date.today}",
                     template: "admin/reports/route_report",
                     layout: "pdf"
            end
          end
        else
          @routes = Route.all.order(date: :desc)
          render :select_route
        end
      else
        @routes = Route.all.order(date: :desc)
        render :select_route
      end
    end

    def student_report
      if params[:user_id].present?
        @user = User.find_by(id: params[:user_id])

        if @user
          @start_date = params[:start_date] ? Date.parse(params[:start_date]) : Date.today.beginning_of_month
          @end_date = params[:end_date] ? Date.parse(params[:end_date]) : Date.today

          @attendances = @user.attendances.where(date: @start_date..@end_date).order(date: :desc)
          @total_days = (@start_date..@end_date).count { |date| date.on_weekday? }
          @attendance_days = @attendances.count
          @attendance_rate = (@attendance_days.to_f / @total_days * 100).round(2) if @total_days > 0

          respond_to do |format|
            format.html
            format.csv do
              headers['Content-Disposition'] = "attachment; filename=\"aluno-#{@user.id}-#{@start_date}-a-#{@end_date}.csv\""
              headers['Content-Type'] ||= 'text/csv'
            end
            format.pdf do
              render pdf: "aluno-#{@user.id}-#{@start_date}-a-#{@end_date}",
                     template: "admin/reports/student_report",
                     layout: "pdf"
            end
          end
        else
          @students = User.where(role: 'student').order(:name)
          render :select_student
        end
      else
        @students = User.where(role: 'student').order(:name)
        render :select_student
      end
    end

    private

    def authorize_admin
      unless current_user.admin?
        redirect_to root_path, alert: 'Acesso não autorizado.'
      end
    end
  end
end
