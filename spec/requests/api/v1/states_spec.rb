require 'rails_helper'

RSpec.describe "Api::V1::States", type: :request do
  let!(:buenos_aires) { State.create!(name: "Buenos Aires") }
  let!(:cordoba) { State.create!(name: "Córdoba") }

  describe "GET /api/v1/states" do
    it "lista las provincias/estados disponibles" do
      get "/api/v1/states"

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)

      expect(json["status"]).to eq(200)
      expect(json["data"]).to eq([
        { "id" => buenos_aires.id, "name" => "Buenos Aires" },
        { "id" => cordoba.id, "name" => "Córdoba" }
      ])
    end
  end
end

