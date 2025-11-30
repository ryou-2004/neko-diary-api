class ApplicationController < ActionController::API
  rescue_from StandardError, with: :handle_standard_error
  rescue_from ActiveRecord::RecordNotFound, with: :handle_not_found
  rescue_from ActiveRecord::RecordInvalid, with: :handle_validation_error

  private

  def handle_standard_error(e)
    render json: { error: e.message, details: e.backtrace.first(5) }, status: :internal_server_error
  end

  def handle_not_found(e)
    render json: { error: "Record not found", details: [e.message] }, status: :not_found
  end

  def handle_validation_error(e)
    render json: { error: "Validation failed", details: e.record.errors.full_messages }, status: :unprocessable_entity
  end
end
