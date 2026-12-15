class User < ApplicationRecord
  ROLES = %w[Student Employee].freeze

  has_secure_password
  has_many :attendances, dependent: :destroy

  normalizes :email, with: ->(email) { email.strip.downcase }
  normalizes :user_code, with: ->(code) { code.strip.upcase }

  validates :user_code, presence: true, length: { maximum: 20 }, uniqueness: true
  validates :name, presence: true, length: { maximum: 100 }
  validates :email, presence: true, length: { maximum: 100 },
                    format: { with: URI::MailTo::EMAIL_REGEXP },
                    uniqueness: true
  validates :phone, length: { maximum: 20 },
                    format: { with: /\A[0-9+\-\s()]*\z/, message: "can only contain digits, spaces, + - ( )" },
                    allow_blank: true
  validates :role, inclusion: { in: ROLES }
  validates :password, length: { minimum: 6 }, allow_nil: true

  scope :search, lambda { |term|
    next all if term.blank?

    like = "%#{sanitize_sql_like(term.strip)}%"
    where("users.name ILIKE :q OR users.user_code ILIKE :q OR users.email ILIKE :q", q: like)
  }

  def label
    "#{user_code} - #{name}"
  end

  def present_days
    attendances.where(status: "Present").count
  end

  def absent_days
    attendances.where(status: "Absent").count
  end

  # Percentage of recorded days on which the user was present.
  def attendance_percentage
    total = attendances.count
    return 0.0 if total.zero?

    (present_days * 100.0 / total).round(1)
  end
end
