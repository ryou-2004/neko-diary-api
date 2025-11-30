module Api
  module V1
    class HomeMembershipsController < BaseController
      before_action :require_authentication
      before_action :set_home
      before_action :require_owner, only: [:invite, :destroy, :transfer_ownership, :regenerate_token]
      
      # GET /api/v1/homes/:home_id/members
      def index
        memberships = @home.home_memberships.includes(:user)
        
        render json: {
          members: memberships.map do |membership|
            {
              id: membership.id,
              user: {
                id: membership.user.id,
                name: membership.user.name,
                email: membership.user.email,
                has_credential: membership.user.has_credential?,
                email_confirmed: membership.user.email_confirmed?
              },
              ownable: membership.ownable,
              last_accessed_at: membership.last_accessed_at
            }
          end
        }
      end
      
      # POST /api/v1/homes/:home_id/invite
      def invite
        user = @home.invite_member!(name: params[:name])
        
        # 招待URLを生成（フロントエンドのURLを使用）
        frontend_url = ENV['FRONTEND_URL'] || 'http://localhost:3001'
        invite_url = "#{frontend_url}/auth/member/#{user.access_token}"
        
        render json: {
          user: {
            id: user.id,
            name: user.name,
            access_token: user.access_token
          },
          invite_url: invite_url,
          message: 'メンバーを招待しました'
        }, status: :created
      end
      
      # DELETE /api/v1/homes/:home_id/members/:id
      def destroy
        membership = @home.home_memberships.find(params[:id])
        user = membership.user
        
        if membership.ownable?
          render json: { error: '所有者は削除できません' }, status: :unprocessable_entity
        else
          # 認証済みユーザーの場合はメンバーシップのみ削除
          # 未認証ユーザーの場合はメンバーシップを削除してからユーザーを論理削除
          if user.email_confirmed?
            membership.destroy
            render json: { message: 'メンバーを削除しました' }
          else
            # メンバーシップを先に削除してから、ユーザーを論理削除
            membership.destroy
            user.soft_delete!
            render json: { message: 'メンバーを削除しました' }
          end
        end
      end
      
      # POST /api/v1/homes/:home_id/transfer_ownership
      def transfer_ownership
        new_owner = @home.users.find(params[:user_id])
        
        unless new_owner.email_confirmed?
          render json: { error: 'メール認証済みのユーザーにのみ所有権を移譲できます' }, status: :unprocessable_entity
          return
        end
        
        ActiveRecord::Base.transaction do
          # 現在の所有者をメンバーに変更
          current_owner_membership = @home.home_memberships.find_by(ownable: true)
          current_owner_membership.update!(ownable: false)
          
          # 新しい所有者を設定
          new_owner_membership = @home.home_memberships.find_by(user: new_owner)
          new_owner_membership.update!(ownable: true)
        end
        
        render json: { message: '所有権を移譲しました' }
      end
      
      # PUT /api/v1/homes/:home_id/members/:id/regenerate_token
      def regenerate_token
        membership = @home.home_memberships.find(params[:id])
        
        if membership.ownable?
          render json: { error: '所有者のトークンは再生成できません' }, status: :unprocessable_entity
        elsif membership.user.email_confirmed?
          # メール認証済みユーザーのトークンは再生成できない
          render json: { error: 'メール認証済みユーザーのトークンは再生成できません' }, status: :unprocessable_entity
        else
          membership.user.regenerate_access_token!
          
          # 新しい招待URLを生成（フロントエンドのURLを使用）
          frontend_url = ENV['FRONTEND_URL'] || 'http://localhost:3001'
          invite_url = "#{frontend_url}/auth/member/#{membership.user.access_token}"
          
          render json: {
            access_token: membership.user.access_token,
            invite_url: invite_url,
            message: 'トークンを再生成しました'
          }
        end
      end
      
      private
      
      def set_home
        # Use the current user's home instead of params
        @home = current_user.home
        raise ActiveRecord::RecordNotFound unless @home
      end
      
      def require_owner
        unless current_user.owner_of?(@home)
          render json: { error: 'この操作には所有者権限が必要です' }, status: :forbidden
        end
      end
    end
  end
end
