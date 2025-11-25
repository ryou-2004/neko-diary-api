module Api
  module V1
    class VisitsController < BaseController
      before_action :require_authentication
      before_action :set_visit, only: [:show, :update, :destroy, :upload_media, :delete_media]


      # GET /api/v1/visits
      def index
        # 認証済みユーザーのホームの訪問のみを取得
        @visits = if current_user.home
                    Visit.includes(:cat, :home).where(home_id: current_user.home.id)
                  else
                    Visit.none
                  end

        # フィルター処理（ユーザー自身のホーム内でのみフィルタリング）
        @visits = @visits.where(cat_id: params[:cat_id]) if params[:cat_id]
        @visits = @visits.where('arrived_at >= ?', params[:date_from]) if params[:date_from]
        @visits = @visits.where('arrived_at <= ?', params[:date_to]) if params[:date_to]

        @visits = @visits.order(arrived_at: :desc)

        render json: @visits.map { |visit| visit_json(visit) }
      end

      # GET /api/v1/visits/:id
      def show
        render json: visit_json(@visit, include_media: true)
      end

      # POST /api/v1/visits
      def create
        @visit = Visit.new(visit_params)
        @visit.home_id ||= current_user.home&.id

        if @visit.save
          render json: visit_json(@visit), status: :created
        else
          Rails.logger.error "Visit save failed: #{@visit.errors.full_messages.join(', ')}"
          render json: { errors: @visit.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # PATCH/PUT /api/v1/visits/:id
      def update
        if @visit.update(visit_params)
          render json: visit_json(@visit)
        else
          render json: { errors: @visit.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # DELETE /api/v1/visits/:id
      def destroy
        @visit.destroy
        head :no_content
      end

      # POST /api/v1/visits/:id/media
      def upload_media
        if params[:media].present?
          Array(params[:media]).each do |file|
            @visit.media.attach(file)
          end
          render json: visit_json(@visit, include_media: true)
        else
          render json: { error: 'No media provided' }, status: :unprocessable_entity
        end
      end

      # DELETE /api/v1/visits/:id/media/:media_id
      def delete_media
        media = @visit.media.find(params[:media_id])
        media.purge
        render json: visit_json(@visit, include_media: true)
      end

      private

      def set_visit
        @visit = Visit.find(params[:id])
      end

      def visit_params
        params.require(:visit).permit(
          :cat_id, :home_id, :arrived_at, :left_at, :food_amount,
          :food_type, :visited_area, :notes
        )
      end

      def visit_json(visit, include_media: false)
        json = visit.as_json(include: { cat: { only: [:id, :name] } })

        if include_media && visit.media.attached?
          json[:media] = visit.media.map do |file|
            {
              id: file.id,
              url: url_for(file),
              content_type: file.content_type,
              filename: file.filename.to_s
            }
          end
        end

        json
      end
    end
  end
end
