class Visit < ApplicationRecord
  belongs_to :cat
  belongs_to :home
  has_many_attached :media

  validates :arrived_at, presence: true

  # 滞在時間を自動計算
  before_save :calculate_duration

  private

  def calculate_duration
    if arrived_at.present? && left_at.present?
      self.duration_minutes = ((left_at - arrived_at) / 60).to_i
    end
  end
end
