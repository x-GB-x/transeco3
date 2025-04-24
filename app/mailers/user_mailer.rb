# app/mailers/user_mailer.rb
class UserMailer < ApplicationMailer
  default from: 'noreply@transporteescolar.com'

  def welcome_email(user)
    @user = user
    @url = new_user_session_url
    mail(to: @user.email, subject: 'Bem-vindo ao Sistema de Transporte Escolar')
  end

  def attendance_confirmation(attendance)
    @attendance = attendance
    @user = attendance.user
    @route = attendance.route

    mail(to: @user.email, subject: 'Confirmação de Presença no Transporte Escolar')
  end

  def daily_route_notification(user, route)
    @user = user
    @route = route
    @first_stop = route.route_points.order(:stop_time).first

    attachments['qr_code.png'] = QrCodeService.generate(@user.qr_code).to_s

    mail(to: @user.email, subject: 'Rota de Transporte Escolar para Hoje')
  end

  def missing_attendance_notification(user, date)
    @user = user
    @date = date

    mail(to: @user.email, subject: 'Ausência no Transporte Escolar')
  end
end
