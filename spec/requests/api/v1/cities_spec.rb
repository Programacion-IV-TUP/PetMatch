require 'rails_helper'

RSpec.describe "Api::V1::Cities", type: :request do
  let!(:buenos_aires) { State.create!(name: "Buenos Aires") }
  let!(:santa_fe) { State.create!(name: "Santa Fe") }

  let!(:la_plata) { City.create!(name: "La Plata", state: buenos_aires) }
  let!(:rosario) { City.create!(name: "Rosario", state: santa_fe) }

  describe "GET /api/v1/cities" do
    it "lista todas las ciudades incluyendo state_id" do
      get "/api/v1/cities"

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)

      expect(json["data"]).to eq([
        { "id" => la_plata.id, "name" => "La Plata", "state_id" => buenos_aires.id },
        { "id" => rosario.id, "name" => "Rosario", "state_id" => santa_fe.id }
      ])
    end

    it "filtra ciudades por state_id cuando se envía el parámetro" do
      get "/api/v1/cities", params: { state_id: buenos_aires.id }

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)

      expect(json["data"]).to eq([
        { "id" => la_plata.id, "name" => "La Plata", "state_id" => buenos_aires.id }
      ])
    end
  end
end

