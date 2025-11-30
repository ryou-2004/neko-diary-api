module Api
  module V1
    class BaseController < ApplicationController
      # 共通のエラーハンドリング
      rescue_from ActiveRecord::RecordNotFound, with: :record_not_found
      rescue_from ActiveRecord::RecordInvalid, with: :record_invalid

      private
      
      # 現在のユーザーを取得
      def current_user
        return @current_user if defined?(@current_user)
        
        header = request.headers['Authorization']
        return nil unless header
        
        token = header.split(' ').last
        return nil unless token
        
        @current_user = User.find_by(access_token: token)
        
        # トークンの有効期限チェック
        if @current_user && !@current_user.access_token_valid?
          @current_user = nil
        end
        
        @current_user
      end
      
      # 認証が必要なアクションで使用
      def require_authentication
        unless current_user
          render json: { error: '認証が必要です' }, status: :unauthorized
        end
      end

      def record_not_found(exception)
        render json: { error: exception.message }, status: :not_found
      end

      def record_invalid(exception)
        render json: { errors: exception.record.errors.full_messages }, status: :unprocessable_entity
      end
    end
  end
end
