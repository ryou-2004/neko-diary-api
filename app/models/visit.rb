class Visit < ApplicationRecord
  belongs_to :cat
  belongs_to :home
  belongs_to :arrived_registered_by_user, -> { unscope(where: :deleted_at) }, class_name: 'User', optional: true
  belongs_to :left_registered_by_user, -> { unscope(where: :deleted_at) }, class_name: 'User', optional: true
  has_many_attached :media

  validates :arrived_at, presence: true
  validate :arrived_at_cannot_be_in_the_future
  validate :left_at_after_arrived_at

  # 滞在時間を自動計算
  before_save :calculate_duration

  private

  def arrived_at_cannot_be_in_the_future
    if arrived_at.present? && arrived_at > 24.hours.from_now
      errors.add(:arrived_at, "は未来の日時を指定できません")
    end
  end

  def left_at_after_arrived_at
    if arrived_at.present? && left_at.present? && left_at < arrived_at
      errors.add(:left_at, "は訪問日時より後の日時を指定してください")
    end
  end

  def calculate_duration
    if arrived_at.present? && left_at.present?
      self.duration_minutes = ((left_at - arrived_at) / 60).to_i
    end
  end
end
