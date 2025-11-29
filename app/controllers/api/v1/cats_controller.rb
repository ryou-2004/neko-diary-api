module Api
  module V1
    class CatsController < BaseController
      before_action :require_authentication
      before_action :set_cat, only: [:show, :update, :destroy, :upload_profile_image]


      # GET /api/v1/cats
      def index
        @cats = current_user.home.cats
        render json: @cats.map { |cat| cat_json(cat, use_thumbnail: true) }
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

      def cat_json(cat, include_visits: false, use_thumbnail: false)
        json = cat.as_json

        # プロフィール画像のURL（一覧表示用はサムネイル）
        if cat.profile_image.attached?
          if use_thumbnail
            # 一覧表示用: 200x200px、画質80%のサムネイル
            json[:profile_image_url] = url_for(cat.profile_image.variant(resize_to_limit: [200, 200], quality: 80))
          else
            # 詳細表示用: オリジナル画像
            json[:profile_image_url] = url_for(cat.profile_image)
          end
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
