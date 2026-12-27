# frozen_string_literal: true

module Api
  module V1
    class BaseController < ActionController::API
      before_action :authenticate_token!

      private

      def authenticate_token!
        auth_header = request.headers["Authorization"].to_s
        match = auth_header.match(/\ABearer\s+([^\s]+)\z/)
        token = match&.[](1)

        if token.present?
          candidate = User.find_by(api_token: token)
          if candidate&.api_token.present? &&
             ActiveSupport::SecurityUtils.secure_compare(candidate.api_token, token)
            @current_user = candidate
          end
        end

        unless @current_user
          render json: { error: "Unauthorized" }, status: :unauthorized
        end
      end

      def current_user
        @current_user
      end
    end
  end
end
