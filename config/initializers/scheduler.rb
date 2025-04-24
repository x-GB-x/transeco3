# config/initializers/scheduler.rb
require 'rufus-scheduler'

scheduler = Rufus::Scheduler.singleton

# Executar job de notificação diária às 5h da manhã
scheduler.cron '0 5 * * 1-5' do
  DailyRouteNotificationJob.perform_later
end

# Executar job de notificação de ausência às 22h
scheduler.cron '0 22 * * 1-5' do
  MissingAttendanceNotificationJob.perform_later
end
