module Api
  module V1
    class CatsController < BaseController
      before_action :require_authentication
      before_action :set_cat, only: [:show, :update, :destroy, :upload_profile_image]


      # GET /api/v1/cats
      def index
        @cats = current_user.home.cats
        render json: @cats.map { |cat| cat_json(cat) }
      end

      # GET /api/v1/cats/:id
      def show
        render json: cat_json(@cat, include_visits: true)
      end

      # POST /api/v1/cats
      def create
        @cat = Cat.new(cat_params)

        if @cat.save
          render json: cat_json(@cat), status: :created
        else
          render json: { errors: @cat.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # PATCH/PUT /api/v1/cats/:id
      def update
        if @cat.update(cat_params)
          render json: cat_json(@cat)
        else
          render json: { errors: @cat.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # DELETE /api/v1/cats/:id
      def destroy
        @cat.destroy
        head :no_content
      end

      # POST /api/v1/cats/:id/profile_image
      def upload_profile_image
        if params[:image].present?
          @cat.profile_image.attach(params[:image])
          render json: cat_json(@cat)
        else
          render json: { error: 'No image provided' }, status: :unprocessable_entity
        end
      end

      private

      def set_cat
        @cat = current_user.home.cats.find(params[:id])
      end

      def cat_params
        params.require(:cat).permit(:home_id, :name, :description, :color, :first_visit_date, :status)
      end

      def cat_json(cat, include_visits: false)
        json = cat.as_json

        # プロフィール画像のURL（常にオリジナル画像を返す）
        if cat.profile_image.attached?
          json[:profile_image_url] = url_for(cat.profile_image)
        else
          json[:profile_image_url] = nil
        end

        json[:visit_count] = cat.visits.count
        json[:last_visit_at] = cat.visits.order(arrived_at: :desc).first&.arrived_at

        if include_visits
          json[:visits] = cat.visits.order(arrived_at: :desc).limit(10)
        end

        json
      end
    end
  end
end
