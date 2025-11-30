module Api
  module V1
    class HomesController < BaseController
      before_action :require_authentication
      before_action :set_home, only: [:show, :update, :destroy]

      # GET /api/v1/homes
      def index
        @homes = current_user.homes
        render json: @homes
      end

      # GET /api/v1/homes/:id
      def show
        render json: @home, include: :cats
      end

      # POST /api/v1/homes
      def create
        @home = Home.new(home_params)
        # 認証済みユーザーに関連付け
        @home.user = current_user

        if @home.save
          render json: @home, status: :created
        else
          raise ActiveRecord::RecordInvalid.new(@home)
        end
      end

      # PATCH/PUT /api/v1/homes/:id
      def update
        if @home.update(home_params)
          render json: @home
        else
          raise ActiveRecord::RecordInvalid.new(@home)
        end
      end

      # DELETE /api/v1/homes/:id
      def destroy
        @home.destroy
        head :no_content
      end

      private

      def set_home
        @home = current_user.homes.find(params[:id])
      end

      def home_params
        params.require(:home).permit(:user_id, :name, :address)
      end
    end
  end
end
