class Home < ApplicationRecord
  has_many :home_memberships, dependent: :destroy
  has_many :users, through: :home_memberships
  has_many :cats, dependent: :destroy
  has_many :visits, dependent: :destroy
  
  validates :name, presence: true, length: { maximum: 50 }
  validates :address, length: { maximum: 255 }, allow_nil: true
  
  # 所有者を取得
  def owner
    home_memberships.find_by(ownable: true)&.user
  end
  
  # メンバーを取得
  def members
    home_memberships.where(ownable: false).map(&:user)
  end
  
  # メンバーを招待（アクセストークンを持つUserを作成）
  def invite_member!(name: nil)
    # 空文字列もnilとして扱う
    name = nil if name.blank?
    # nameがnilの場合はデフォルト名を生成
    name ||= "ゲスト#{SecureRandom.hex(4)}"
    
    user = User.create!(name: name)
    user.generate_access_token!
    
    home_memberships.create!(
      user: user,
      ownable: false
    )
    
    user
  end
end
