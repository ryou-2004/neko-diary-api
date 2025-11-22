module Api
  module V1
    class HomesController < BaseController
      before_action :set_home, only: [:show, :update, :destroy]

      # GET /api/v1/homes
      def index
        @homes = Home.all
        render json: @homes
      end

      # GET /api/v1/homes/:id
      def show
        render json: @home, include: :cats
      end

      # POST /api/v1/homes
      def create
        @home = Home.new(home_params)

        if @home.save
          render json: @home, status: :created
        else
          render json: { errors: @home.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # PATCH/PUT /api/v1/homes/:id
      def update
        if @home.update(home_params)
          render json: @home
        else
          render json: { errors: @home.errors.full_messages }, status: :unprocessable_entity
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
