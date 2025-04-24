# app/models/vehicle.rb
class Vehicle < ApplicationRecord
  belongs_to :driver, optional: true
  has_many :routes

  validates :plate, presence: true, uniqueness: true
  validates :model, presence: true
  validates :capacity, presence: true, numericality: { greater_than: 0 }

  def full_info
    "#{plate} - #{model} (#{capacity} passageiros)"
  end
end
