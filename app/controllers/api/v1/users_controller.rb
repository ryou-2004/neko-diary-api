module Api
  module V1
    class UsersController < BaseController
      before_action :require_authentication
      before_action :set_user, only: %i[show update]

      def show
        render json: @user
      end

      def current
        render json: current_user
      end

      def update
        if @user.update(user_params)
          render json: @user
        else
          raise ActiveRecord::RecordInvalid.new(@user)
        end
      end

      def update_current
        if current_user.update(user_params)
          render json: current_user
        else
          raise ActiveRecord::RecordInvalid.new(current_user)
        end
      end

      private

      def set_user
        @user = User.find(params[:id])
      end

      def user_params
        params.require(:user).permit(:name, :email)
      end
    end
  end
end
