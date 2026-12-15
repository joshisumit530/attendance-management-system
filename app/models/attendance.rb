class Attendance < ApplicationRecord
  STATUSES = %w[Present Absent].freeze

  belongs_to :user

  validates :date, presence: true
  validates :status, inclusion: { in: STATUSES }
  validates :user_id, uniqueness: { scope: :date, message: "already has attendance recorded for this date" }
  validate :date_not_in_future

  scope :on, ->(date) { where(date: date) }
  scope :present_status, -> { where(status: "Present") }
  scope :absent_status, -> { where(status: "Absent") }

  private

  def date_not_in_future
    errors.add(:date, "cannot be in the future") if date.present? && date > Date.current
  end
end
