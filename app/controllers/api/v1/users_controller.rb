module Api
  module V1
    class UsersController < BaseController
      before_action :set_user, only: %i[show update]

      def show
        render json: @user
      end

      def current
        # Phase 1/2では認証がないため、最初のユーザーを使用
        user = User.first
        render json: user
      end

      def update
        if @user.update(user_params)
          render json: @user
        else
          raise ActiveRecord::RecordInvalid.new(@user)
        end
      end

      def update_current
        user = User.first
        if user.update(user_params)
          render json: user
        else
          raise ActiveRecord::RecordInvalid.new(user)
        end
      end

      private

      def set_user
        # Phase 1/2では認証がないため、最初のユーザーを使用
        @user = User.first
      end

      def user_params
        params.require(:user).permit(:name, :email)
      end
    end
  end
end
