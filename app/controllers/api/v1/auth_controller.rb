module Api
  module V1
    class AuthController < BaseController
      # POST /api/v1/auth/signup
      def signup
        ActiveRecord::Base.transaction do
          user = User.new(
            email: params[:email],
            password: params[:password],
            name: params[:name]
          )
          
          # ユーザーを保存
          user.save!
          
          # 家を作成
          home = Home.create!(name: params[:home_name] || "#{user.name}の家")
          
          # HomeMembershipを作成（所有者）
          HomeMembership.create!(
            user: user,
            home: home,
            ownable: true
          )

          # 関連をリロードしてホームの存在を認識させる
          user.reload

          # メール認証トークンを生成（ホーム作成後）
          user.generate_confirmation_token!
          
          # 確認URLを生成（開発用）
          confirmation_url = "#{request.base_url}/api/v1/auth/confirm_email?token=#{user.confirmation_token}"
          
          # TODO: メール送信（後で実装）
          # UserMailer.confirmation_email(user).deliver_later
          
          render json: {
            user: user_json(user),
            confirmation_url: confirmation_url,
            message: '登録が完了しました。以下のURLで認証を完了してください。'
          }, status: :created
        end
      rescue ActiveRecord::RecordInvalid => e
        render json: { errors: e.record.errors.full_messages }, status: :unprocessable_entity
      rescue ActiveRecord::RecordNotSaved => e
        render json: { errors: ['登録に失敗しました'] }, status: :unprocessable_entity
      end
      
      # POST /api/v1/auth/login
      def login
        user = User.find_by(email: params[:email])
        
        if user&.authenticate(params[:password])
          if user.email_confirmed?
            # アクセストークンを生成
            user.generate_access_token!
            
            render json: {
              user: user_json(user),
              access_token: user.access_token,
              message: 'ログインしました'
            }
          else
            render json: { error: 'メールアドレスが認証されていません' }, status: :unauthorized
          end
        else
          render json: { error: 'メールアドレスまたはパスワードが正しくありません' }, status: :unauthorized
        end
      end
      
      # POST /api/v1/auth/logout
      def logout
        current_user&.update!(access_token: nil)
        render json: { message: 'ログアウトしました' }
      end
      
      # GET /api/v1/auth/confirm_email?token=xxx
      def confirm_email
        user = User.find_by(confirmation_token: params[:token])
        
        if user
          user.confirm_email!
          render json: {
            user: user_json(user),
            message: 'メールアドレスが認証されました'
          }
        else
          render json: { error: '無効な認証トークンです' }, status: :not_found
        end
      end
      
      # POST /api/v1/auth/resend_confirmation
      def resend_confirmation
        user = User.find_by(email: params[:email])
        
        if user && !user.email_confirmed?
          user.generate_confirmation_token!
          # TODO: メール送信
          # UserMailer.confirmation_email(user).deliver_later
          
          render json: { message: '認証メールを再送信しました' }
        else
          render json: { error: 'ユーザーが見つからないか、既に認証済みです' }, status: :not_found
        end
      end
      
      # POST /api/v1/auth/forgot_password
      def forgot_password
        user = User.find_by(email: params[:email])
        
        if user
          user.generate_reset_password_token!
          # TODO: メール送信
          # UserMailer.reset_password_email(user).deliver_later
          
          render json: { message: 'パスワードリセットのメールを送信しました' }
        else
          # セキュリティのため、ユーザーが存在しない場合も同じメッセージを返す
          render json: { message: 'パスワードリセットのメールを送信しました' }
        end
      end
      
      # POST /api/v1/auth/reset_password
      def reset_password
        user = User.find_by(reset_password_token: params[:token])
        
        if user && user.reset_password_token_valid?
          if user.update(password: params[:password])
            user.update(reset_password_token: nil, reset_password_sent_at: nil)
            render json: { message: 'パスワードをリセットしました' }
          else
            render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
          end
        else
          render json: { error: '無効または期限切れのトークンです' }, status: :not_found
        end
      end
      
      # GET /api/v1/auth/me
      def me
        if current_user
          render json: { user: user_json(current_user) }
        else
          render json: { error: '認証されていません' }, status: :unauthorized
        end
      end
      
      # GET /api/v1/auth/member/:token
      def member_access
        user = User.find_by(access_token: params[:token])
        
        if user && user.access_token_valid?
          user.home_memberships.first&.touch_last_accessed!
          
          render json: {
            user: user_json(user),
            access_token: user.access_token,
            message: 'アクセスしました'
          }
        else
          render json: { error: '無効または期限切れのトークンです' }, status: :not_found
        end
      end
      
      # POST /api/v1/auth/member/upgrade
      def upgrade_member
        if current_user && current_user.member?
          # パスワード確認のバリデーション
          if params[:password] != params[:password_confirmation]
            render json: { error: 'パスワードが一致しません' }, status: :unprocessable_entity
            return
          end
          
          if current_user.update(
            email: params[:email],
            password: params[:password],
            name: params[:name] || current_user.name
          )
            current_user.generate_confirmation_token!
            
            # 確認URLを生成（開発用）
            confirmation_url = "#{ENV['FRONTEND_URL'] || 'http://localhost:3001'}/auth/confirm?token=#{current_user.confirmation_token}"
            
            # TODO: メール送信
            # UserMailer.confirmation_email(current_user).deliver_later
            
            render json: {
              user: user_json(current_user),
              confirmation_url: confirmation_url,
              message: 'メールアドレスを登録しました。認証メールを確認してください。'
            }
          else
            render json: { errors: current_user.errors.full_messages }, status: :unprocessable_entity
          end
        else
          render json: { error: '認証されていないか、既にメールアドレスが登録されています' }, status: :unauthorized
        end
      end
      
      private
      
      def user_json(user)
        {
          id: user.id,
          email: user.email,
          name: user.name,
          email_confirmed: user.email_confirmed?,
          has_credential: user.has_credential?,
          is_member: user.member?,
          home: user.home ? { id: user.home.id, name: user.home.name } : nil
        }
      end
    end
  end
end
