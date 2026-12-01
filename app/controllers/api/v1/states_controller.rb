module Api
  module V1
    class StatesController < ApplicationController
      skip_before_action :authenticate_user!, only: :index

      # GET /api/v1/states
      def index
        states = State.order(:name).map { |s| { id: s.id, name: s.name } }

        render json: {
          status: 200,
          data: states
        }, status: :ok
      end
    end
  end
end

