# app/models/route.rb
class Route < ApplicationRecord
  belongs_to :driver, optional: true
  belongs_to :vehicle, optional: true

  has_many :route_points, dependent: :destroy
  has_many :attendances, dependent: :destroy

  validates :name, presence: true
  validates :date, presence: true

  # Para armazenar a localização atual do veículo
  attribute :current_latitude, :decimal
  attribute :current_longitude, :decimal

  def formatted_date
    date.strftime('%d/%m/%Y')
  end

  def active?
    date == Date.today
  end

  def attendance_count_today
    attendances.where(date: Date.today).count
  end
end
