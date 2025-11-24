module Api
  module V1
    class BaseController < ApplicationController
      # 共通のエラーハンドリング
      rescue_from ActiveRecord::RecordNotFound, with: :record_not_found
      rescue_from ActiveRecord::RecordInvalid, with: :record_invalid

      private
      
      # 現在のユーザーを取得
      def current_user
        @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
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
