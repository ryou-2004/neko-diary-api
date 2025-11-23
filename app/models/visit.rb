class Visit < ApplicationRecord
  belongs_to :cat
  belongs_to :home
  has_many_attached :media

  validates :arrived_at, presence: true
  validate :arrived_at_cannot_be_in_the_future
  validate :left_at_after_arrived_at
  validates :food_amount, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true

  # 滞在時間を自動計算
  before_save :calculate_duration

  private

  def arrived_at_cannot_be_in_the_future
    if arrived_at.present? && arrived_at > Time.current
      errors.add(:arrived_at, "cannot be in the future")
    end
  end

  def left_at_after_arrived_at
    if arrived_at.present? && left_at.present? && left_at < arrived_at
      errors.add(:left_at, "must be after arrived_at")
    end
  end

  def calculate_duration
    if arrived_at.present? && left_at.present?
      self.duration_minutes = ((left_at - arrived_at) / 60).to_i
    end
  end
end
