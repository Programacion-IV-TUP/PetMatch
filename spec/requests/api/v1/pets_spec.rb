require 'rails_helper'

RSpec.describe "Api::V1::Pets", type: :request do
  let(:buenos_aires) { State.create!(name: "Buenos Aires") }
  let(:santa_fe) { State.create!(name: "Santa Fe") }

  let(:la_plata) { City.create!(name: "La Plata", state: buenos_aires) }
  let(:mar_del_plata) { City.create!(name: "Mar del Plata", state: buenos_aires) }
  let(:rosario) { City.create!(name: "Rosario", state: santa_fe) }

  let(:address_lp) { Address.create!(street: "Calle 7", number: "850", city: la_plata) }
  let(:address_mdp) { Address.create!(street: "Av. Pedro Luro", number: "2300", city: mar_del_plata) }
  let(:address_ros) { Address.create!(street: "Av. Pellegrini", number: "1500", city: rosario) }

  let(:shelter_lp) { Shelter.create!(name: "Refugio Patitas", email: "patitas@refugio.org", phone: "+542214445566", address: address_lp) }
  let(:shelter_mdp) { Shelter.create!(name: "Refugio Costa", email: "costa@refugio.org", phone: "+542234445566", address: address_mdp) }
  let(:shelter_ros) { Shelter.create!(name: "Protectora Rosario", email: "rosario@refugio.org", phone: "+543414445566", address: address_ros) }

  let(:dog_breed) { Breed.create!(name: "Labrador", species: :dog) }
  let(:cat_breed) { Breed.create!(name: "Siamés", species: :cat) }

  let!(:milo) { Pet.create!(name: "Milo", age_months: 24, gender: :male, size: :large, status: :available, breed: dog_breed, shelter: shelter_lp) }

  before do
    milo.photos.attach(io: File.open(Rails.root.join("public/icon.png")), filename: "icon.png", content_type: "image/png")
    Pet.create!(name: "Luna", age_months: 6, gender: :female, size: :small, status: :available, breed: cat_breed, shelter: shelter_mdp)
    Pet.create!(name: "Toby", age_months: 12, gender: :male, size: :small, status: :available, breed: dog_breed, shelter: shelter_ros)
  end

  describe "GET /api/v1/pets" do
    context "con filtros aplicados" do
      it "retorna las mascotas que coinciden con especie, género y tamaño" do
        get "/api/v1/pets", params: { species: "dog", gender: "male", size: "large" }

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)

        expect(json["data"]).to be_an(Array)
        expect(json["data"].length).to eq(1)
        expect(json["data"].first["name"]).to eq("Milo")
        expect(json["data"].first["image_url"]).to start_with("http://www.example.com/rails/active_storage/blobs/")
      end

      it "filtra mascotas por state_id a través de la ubicación del refugio" do
        get "/api/v1/pets", params: { state_id: buenos_aires.id }

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)

        names = json["data"].map { |p| p["name"] }
        expect(names).to contain_exactly("Milo", "Luna")
      end

      it "permite combinar state_id y city_id" do
        get "/api/v1/pets", params: { state_id: buenos_aires.id, city_id: mar_del_plata.id }

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)

        expect(json["data"].length).to eq(1)
        expect(json["data"].first["name"]).to eq("Luna")
      end

      it "retorna un array vacío si no hay coincidencias" do
        get "/api/v1/pets", params: { species: "cat", size: "large" }

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)

        expect(json["data"]).to be_empty
      end
    end
  end

  describe "GET /api/v1/pets/:id" do
    it "devuelve URLs absolutas en el arreglo images" do
      get "/api/v1/pets/#{milo.id}"

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)

      expect(json["data"]["images"]).to be_an(Array)
      expect(json["data"]["images"].length).to eq(1)
      expect(json["data"]["images"].first).to start_with("http://www.example.com/rails/active_storage/blobs/")
    end
  end
end
