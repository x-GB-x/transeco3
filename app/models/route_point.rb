# app/models/route_point.rb
class RoutePoint < ApplicationRecord
  belongs_to :route

  validates :latitude, presence: true
  validates :longitude, presence: true
  validates :stop_time, presence: true
  validates :description, presence: true

  def formatted_time
    stop_time.strftime('%H:%M')
  end

  def coords
    [longitude, latitude]
  end
end
