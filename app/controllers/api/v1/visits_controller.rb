module Api
  module V1
    class VisitsController < BaseController
      before_action :require_authentication
      before_action :set_visit, only: [:show, :update, :destroy, :upload_media, :delete_media]


      # GET /api/v1/visits
      def index
        # 認証済みユーザーのホームの訪問のみを取得
        @visits = current_user.home.visits.includes(:cat, :home)

        # フィルター処理（ユーザー自身のホーム内でのみフィルタリング）
        @visits = @visits.where(cat_id: params[:cat_id]) if params[:cat_id]
        @visits = @visits.where('arrived_at >= ?', params[:date_from]) if params[:date_from]
        @visits = @visits.where('arrived_at <= ?', params[:date_to]) if params[:date_to]

        @visits = @visits.order(arrived_at: :desc)

        render json: @visits.map { |visit| visit_json(visit, include_thumbnails: true) }
      end

      # GET /api/v1/visits/:id
      def show
        render json: visit_json(@visit, include_media: true)
      end

      # POST /api/v1/visits
      def create
        @visit = Visit.new(visit_params)
        @visit.home_id ||= current_user.home&.id
        
        # 登録者を設定
        @visit.arrived_registered_by_user = current_user if @visit.arrived_at.present?
        @visit.left_registered_by_user = current_user if @visit.left_at.present?

        if @visit.save
          render json: visit_json(@visit), status: :created
        else
          Rails.logger.error "Visit save failed: #{@visit.errors.full_messages.join(', ')}"
          render json: { errors: @visit.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # PATCH/PUT /api/v1/visits/:id
      def update
        # 登録者を設定（初回のみ）
        if @visit.arrived_at.nil? && visit_params[:arrived_at].present?
          @visit.arrived_registered_by_user = current_user
        end
        
        if @visit.left_at.nil? && visit_params[:left_at].present?
          @visit.left_registered_by_user = current_user
        end
        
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
        @visit = current_user.home.visits.find(params[:id])
      end

      def visit_params
        params.require(:visit).permit(
          :cat_id, :home_id, :arrived_at, :left_at, :food_amount,
          :food_type, :visited_area, :notes
        )
      end

      def visit_json(visit, include_media: false, include_thumbnails: false)
        json = visit.as_json(include: { cat: { only: [:id, :name] } })

        # 登録者情報を追加
        if visit.arrived_registered_by_user
          json[:arrived_registered_by_user] = {
            id: visit.arrived_registered_by_user.id,
            name: visit.arrived_registered_by_user.name
          }
        end

        if visit.left_registered_by_user
          json[:left_registered_by_user] = {
            id: visit.left_registered_by_user.id,
            name: visit.left_registered_by_user.name
          }
        end

        # 詳細表示用: サムネイルと元画像の両方を返す
        if include_media && visit.media.attached?
          json[:media] = visit.media.map do |file|
            # 画像ファイルはサムネイルと元画像の両方を返す
            if file.content_type&.start_with?('image/')
              {
                id: file.id,
                url: url_for(file.variant(resize_to_limit: [400, 400], quality: 85)), # 一覧表示用サムネイル
                original_url: url_for(file), # モーダル表示用元画像
                content_type: file.content_type,
                filename: file.filename.to_s
              }
            else
              # 動画は元のURLのみ
              {
                id: file.id,
                url: url_for(file),
                content_type: file.content_type,
                filename: file.filename.to_s
              }
            end
          end
        end

        json
      end
    end
  end
end
