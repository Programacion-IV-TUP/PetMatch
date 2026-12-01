require 'rails_helper'

RSpec.describe "Api::V1::Favorites", type: :request do
  let!(:state) { State.create!(name: "Buenos Aires") }
  let!(:city) { City.create!(name: "La Plata", state: state) }
  let!(:address) { Address.create!(street: "Calle 50", number: "1234", city: city) }
  let!(:shelter) { Shelter.create!(name: "Refugio Patitas", email: "patitas@refugio.org", phone: "+542214445566", address: address) }
  let!(:breed) { Breed.create!(name: "Labrador", species: :dog) }
  let!(:pet) { Pet.create!(name: "Firulais", age_months: 12, gender: :male, size: :medium, status: :available, breed: breed, shelter: shelter) }
  let!(:adopter) do
    User.create!(
      first_name: "María",
      last_name: "Pérez",
      email_address: "maria@test.com",
      password: "password123",
      role: :adopter
    )
  end

  let(:headers) do
    token = JsonWebToken.encode(sub: adopter.id, role: adopter.role)
    { "Authorization" => "Bearer #{token}" }
  end

  describe "GET /api/v1/favorites" do
    it "devuelve URLs absolutas en image_url" do
      pet.photos.attach(io: File.open(Rails.root.join("public/icon.png")), filename: "icon.png", content_type: "image/png")
      Favorite.create!(user: adopter, pet: pet)

      get "/api/v1/favorites", headers: headers

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["data"].length).to eq(1)
      expect(json["data"].first["pet"]["image_url"]).to start_with("http://www.example.com/rails/active_storage/blobs/")
    end
  end
end
