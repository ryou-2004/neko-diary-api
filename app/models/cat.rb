class Cat < ApplicationRecord
  belongs_to :home
  has_many :visits, dependent: :destroy
  has_one_attached :profile_image

  validates :name, presence: true, length: { maximum: 50 }
  validates :status, inclusion: { in: %w[active inactive] }, allow_nil: true

  # デフォルト値設定
  after_initialize :set_defaults, if: :new_record?

  private

  def set_defaults
    self.status ||= 'active'
  end
end
