class HomeMembership < ApplicationRecord
  belongs_to :user
  belongs_to :home
  
  validates :user_id, uniqueness: { scope: :home_id }
  validates :ownable, inclusion: { in: [true, false] }
  
  # 所有者かどうか
  def owner?
    ownable
  end
  
  # メンバーかどうか
  def member?
    !ownable
  end
  
  # 最終アクセス日時を更新
  def touch_last_accessed!
    update!(last_accessed_at: Time.current)
  end
end
