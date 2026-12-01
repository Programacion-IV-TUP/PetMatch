module Api
  module V1
    class ApplicationController < ActionController::API
      include ActionController::HttpAuthentication::Token::ControllerMethods
      include Rails.application.routes.url_helpers

      rescue_from ActiveRecord::RecordNotFound, with: :render_not_found
      rescue_from StandardError, with: :render_internal_server_error

      before_action :set_locale
      before_action :authenticate_user!

      attr_reader :current_user

      private

      def set_locale
        header_locale = request.headers["Accept-Language"]&.scan(/^[a-z]{2}/)&.first
        I18n.locale = I18n.available_locales.map(&:to_s).include?(header_locale) ? header_locale : I18n.default_locale
      end

      def authenticate_user!
        authenticate_token || render_unauthorized
      end

      def authenticate_token
        authenticate_with_http_token do |token, _options|
          payload = JsonWebToken.decode(token)
          return nil unless payload

          user = User.find_by(id: payload[:sub])
          if user&.active?
            @current_user = user
          end
        end
      end

      def render_unauthorized
        render json: {
          status: 401,
          code: "UNAUTHORIZED"
        }, status: :unauthorized
      end

      def render_not_found(exception)
        render json: {
          status: 404,
          code: "NOT_FOUND"
        }, status: :not_found
      end

      def render_internal_server_error(exception)
        Rails.logger.error(exception.message)
        Rails.logger.error(exception.backtrace.join("\n"))

        render json: {
          status: 500,
          code: "INTERNAL_SERVER_ERROR"
        }, status: :internal_server_error
      end

      def attachment_url(attachment)
        return nil unless attachment
        return nil if attachment.respond_to?(:attached?) && !attachment.attached?

        rails_blob_url(attachment, host: request.base_url)
      end
    end
  end
end
