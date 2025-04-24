# app/jobs/daily_route_notification_job.rb
class DailyRouteNotificationJob < ApplicationJob
  queue_as :default

  def perform
    today = Date.today

    # Pular finais de semana e feriados (opcional)
    return if today.saturday? || today.sunday?

    # Pegar todas as rotas para hoje
    routes = Route.where(date: today)

    routes.each do |route|
      # Encontrar todos os alunos que normalmente utilizam esta rota
      # Isso depende da associação entre alunos e rotas (ajustar conforme necessário)
      students = User.where(role: 'student')

      students.each do |student|
        UserMailer.daily_route_notification(student, route).deliver_later
      end
    end
  end
end
