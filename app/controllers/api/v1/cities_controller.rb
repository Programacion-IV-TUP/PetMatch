module Api
  module V1
    class CitiesController < ApplicationController
      skip_before_action :authenticate_user!, only: :index

      # GET /api/v1/cities
      def index
        cities = City.order(:name)
        cities = cities.where(state_id: params[:state_id]) if params[:state_id].present?

        render json: {
          status: 200,
          data: cities.map { |c| { id: c.id, name: c.name, state_id: c.state_id } }
        }, status: :ok
      end
    end
  end
end
