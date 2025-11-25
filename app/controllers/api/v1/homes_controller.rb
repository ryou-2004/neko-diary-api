module Api
  module V1
    class HomesController < BaseController
      before_action :set_home, only: [:show, :update, :destroy]

      # GET /api/v1/homes
      def index
        # 認証されている場合はユーザーのホームのみ、未認証の場合は全て
        @homes = current_user ? current_user.homes : Home.all
        render json: @homes
      end

      # GET /api/v1/homes/:id
      def show
        render json: @home, include: :cats
      end

      # POST /api/v1/homes
      def create
        @home = Home.new(home_params)
        # Phase 1では認証がないため、最初のユーザーに関連付け
        @home.user = User.first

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
        @home = Home.find(params[:id])
      end

      def home_params
        params.require(:home).permit(:user_id, :name, :address)
      end
    end
  end
end
