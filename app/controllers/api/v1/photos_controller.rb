module Api
  module V1
    class PhotosController < BaseController
      before_action :require_authentication

      # GET /api/v1/photos
      def index
        # 認証済みユーザーのホームの訪問のみを取得（画像がある訪問のみ）
        @visits = current_user.home.visits
          .joins(:media_attachments)
          .where(active_storage_attachments: { name: 'media' })
          .where("active_storage_blobs.content_type LIKE 'image/%'")
          .joins("INNER JOIN active_storage_blobs ON active_storage_blobs.id = active_storage_attachments.blob_id")
          .includes(:cat, :media_attachments)
          .distinct

        # 猫でフィルター
        @visits = @visits.where(cat_id: params[:cat_id]) if params[:cat_id].present?

        # 新しい順にソート
        @visits = @visits.order(arrived_at: :desc)

        # ページネーション
        page = (params[:page] || 1).to_i
        per_page = 30
        offset = (page - 1) * per_page

        total_count = @visits.count
        @visits = @visits.limit(per_page).offset(offset)

        # 画像データを収集
        photos = []
        @visits.each do |visit|
          visit.media.each do |file|
            next unless file.content_type&.start_with?('image/')

            photos << {
              id: file.id,
              url: url_for(file.variant(resize_to_limit: [400, 400], quality: 85)),
              original_url: url_for(file),
              content_type: file.content_type,
              filename: file.filename.to_s,
              visit: {
                id: visit.id,
                arrived_at: visit.arrived_at,
                cat: {
                  id: visit.cat.id,
                  name: visit.cat.name,
                  # 写真ギャラリーでは猫アイコンは小さく表示されるのでサムネイルで十分
                  profile_image_url: visit.cat.profile_image_thumbnail ? url_for(visit.cat.profile_image_thumbnail) : nil
                }
              }
            }
          end
        end

        render json: {
          photos: photos,
          pagination: {
            current_page: page,
            per_page: per_page,
            total_count: total_count,
            total_pages: (total_count.to_f / per_page).ceil,
            has_next: page < (total_count.to_f / per_page).ceil
          }
        }
      end
    end
  end
end
