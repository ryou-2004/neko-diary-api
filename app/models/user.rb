class User < ApplicationRecord
  has_secure_password validations: false
  has_many :home_memberships, dependent: :destroy
  has_many :homes, through: :home_memberships
  
  # 論理削除: デフォルトで削除済みユーザーを除外
  default_scope { where(deleted_at: nil) }
  
  # 削除済みユーザーも含めるスコープ
  scope :with_deleted, -> { unscope(where: :deleted_at) }
  
  # メールアドレスがある場合のみバリデーション
  validates :email, uniqueness: true, allow_nil: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, if: -> { email.present? }
  validates :password, presence: true, if: -> { email.present? && new_record? }
  
  # ユーザーは必ずホームを持つ
  validate :must_have_home, on: :update
  
  # メール認証済みかどうか
  def email_confirmed?
    email_confirmed_at.present?
  end
  
  # 所有者かどうか
  def owner_of?(home)
    home_memberships.find_by(home: home, ownable: true).present?
  end
  
  # 認証情報を持っているかどうか（所有者）
  def has_credential?
    email.present? && password_digest.present?
  end
  
  # メンバー（仮ログイン）かどうか
  def member?
    access_token.present?
  end
  
  # デフォルトの家を取得（将来的にはユーザーが選択した家を返すように拡張可能）
  def home
    homes.first
  end
  
  # アクセストークンの生成
  def generate_access_token!
    self.access_token = SecureRandom.urlsafe_base64(32)
    self.access_token_expires_at = 1.year.from_now
    save!
  end
  
  # アクセストークンの再生成
  def regenerate_access_token!
    generate_access_token!
  end
  
  # アクセストークンが有効かどうか
  def access_token_valid?
    access_token.present? && (access_token_expires_at.nil? || access_token_expires_at > Time.current)
  end
  
  # 確認トークンの生成
  def generate_confirmation_token!
    self.confirmation_token = SecureRandom.urlsafe_base64(32)
    self.confirmation_sent_at = Time.current
    save!
  end
  
  # メール認証の実行
  def confirm_email!
    update!(email_confirmed_at: Time.current, confirmation_token: nil)
  end
  
  # パスワードリセットトークンの生成
  def generate_reset_password_token!
    self.reset_password_token = SecureRandom.urlsafe_base64(32)
    self.reset_password_sent_at = Time.current
    save!
  end
  
  # パスワードリセットトークンが有効かどうか
  def reset_password_token_valid?
    reset_password_token.present? && reset_password_sent_at.present? && reset_password_sent_at > 2.hours.ago
  end
  
  # 論理削除
  def soft_delete!
    update!(deleted_at: Time.current)
  end
  
  private

  def must_have_home
    # 招待中のユーザー（access_tokenが設定されているがまだホームがない）は除外
    return if access_token.present? && home_memberships.empty?

    errors.add(:base, 'ユーザーは必ずホームを持つ必要があります') if home_memberships.empty?
  end
end
