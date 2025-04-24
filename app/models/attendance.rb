# app/models/attendance.rb
class Attendance < ApplicationRecord
  belongs_to :user
  belongs_to :route

  validates :date, presence: true
  validates :time, presence: true

  validates :user_id, uniqueness: { scope: [:route_id, :date], message: "já registrou presença hoje nesta rota" }

  def self.find_or_create_by_qr_code(qr_code, route_id, latitude = nil, longitude = nil)
    user = User.find_by(qr_code: qr_code)
    return nil unless user

    route = Route.find(route_id)
    return nil unless route

    attendance = Attendance.find_or_initialize_by(
      user: user,
      route: route,
      date: Date.today
    )

    unless attendance.persisted?
      attendance.time = Time.current
      attendance.latitude = latitude
      attendance.longitude = longitude
      attendance.save
    end

    attendance
  end
end
