# app/jobs/missing_attendance_notification_job.rb
class MissingAttendanceNotificationJob < ApplicationJob
  queue_as :default

  def perform
    yesterday = Date.yesterday

    # Pular finais de semana e feriados (opcional)
    return if yesterday.saturday? || yesterday.sunday?

    # Buscar alunos que deveriam ter registrado presença ontem mas não registraram
    students = User.where(role: 'student')

    students.each do |student|
      # Verificar se aluno teve presença registrada ontem
      attendance = Attendance.find_by(user: student, date: yesterday)

      unless attendance
        UserMailer.missing_attendance_notification(student, yesterday).deliver_later
      end
    end
  end
end
