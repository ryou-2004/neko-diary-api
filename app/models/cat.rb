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

  public

  # プロフィール画像のサムネイルvariant（200x200, quality: 85）
  # 全ての箇所で同じvariantを使用することでストレージとキャッシュを最適化
  # 使用例: url_for(cat.profile_image_thumbnail)
  def profile_image_thumbnail
    return nil unless profile_image.attached?

    profile_image.variant(resize_to_limit: [200, 200], quality: 85)
  end
end
