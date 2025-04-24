# app/models/driver.rb
class Driver < ApplicationRecord
  has_one :vehicle
  has_many :routes

  validates :name, presence: true
  validates :contact, presence: true
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }

  def active_route_today
    routes.find_by(date: Date.today)
  end
end
