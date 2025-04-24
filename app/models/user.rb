class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :attendances

  after_create :generate_qr_code

  ROLES = %w[student admin driver].freeze

  def generate_qr_code
    self.user_id = SecureRandom.hex(5).upcase
    self.qr_code = SecureRandom.hex(10)
    save
  end

  def admin?
    role == 'admin'
  end

  def driver?
    role == 'driver'
  end

  def student?
    role == 'student'
  end
end
