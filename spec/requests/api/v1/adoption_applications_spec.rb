require 'rails_helper'

RSpec.describe "Api::V1::AdoptionApplications", type: :request do
  let!(:state) { State.create!(name: "Buenos Aires") }
  let!(:city) { City.create!(name: "La Plata", state: state) }
  let!(:other_city) { City.create!(name: "Mar del Plata", state: state) }
  let!(:shelter_address) { Address.create!(street: "Calle 50", number: "1234", city: city) }
  let!(:shelter) { Shelter.create!(name: "Refugio Patitas", email: "patitas@refugio.org", phone: "+542214445566", address: shelter_address) }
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

  describe "POST /api/v1/adoption_applications" do
    let(:valid_payload) do
      {
        pet_id: pet.id,
        housing_type: "house",
        has_another_pet: false,
        notes: "Tengo patio cerrado",
        address: {
          street: "Calle 7",
          number: "850",
          city_id: city.id
        }
      }
    end

    context "cuando el usuario no tiene dirección previa y envía la dirección en la solicitud" do
      it "crea la dirección del usuario y registra la solicitud con status 201" do
        pet.photos.attach(io: File.open(Rails.root.join("public/icon.png")), filename: "icon.png", content_type: "image/png")

        expect {
          post "/api/v1/adoption_applications", params: valid_payload, headers: headers
        }.to change(AdoptionApplication, :count).by(1)
         .and change(Address, :count).by(1)

        expect(response).to have_http_status(:created)
        json = JSON.parse(response.body)
        expect(json["status"]).to eq(201)
        expect(json["data"]["housing_type"]).to eq("house")
        expect(json["data"]["pet"]["image_url"]).to start_with("http://www.example.com/rails/active_storage/blobs/")

        adopter.reload
        expect(adopter.address).to be_present
        expect(adopter.address.street).to eq("Calle 7")
        expect(adopter.address.number).to eq("850")
        expect(adopter.address.city_id).to eq(city.id)
      end
    end

    context "cuando el usuario ya tiene dirección previa" do
      before do
        adopter.update!(address: Address.create!(street: "Calle 1", number: "100", city: city))
      end

      it "permite crear la solicitud sin reenviar la dirección" do
        payload_without_address = valid_payload.except(:address)

        post "/api/v1/adoption_applications", params: payload_without_address, headers: headers

        expect(response).to have_http_status(:created)
        expect(AdoptionApplication.count).to eq(1)
      end

      it "actualiza la dirección existente si se envía una nueva" do
        updated_payload = valid_payload.merge(
          address: { street: "Av. Colón", number: "500", city_id: other_city.id }
        )

        expect {
          post "/api/v1/adoption_applications", params: updated_payload, headers: headers
        }.not_to change(Address, :count)

        expect(response).to have_http_status(:created)
        adopter.reload
        expect(adopter.address.street).to eq("Av. Colón")
        expect(adopter.address.city_id).to eq(other_city.id)
      end
    end

    context "cuando el usuario no tiene dirección ni la envía en la solicitud" do
      it "rechaza la solicitud con status 422 VALIDATION_ERROR" do
        payload_without_address = valid_payload.except(:address)

        expect {
          post "/api/v1/adoption_applications", params: payload_without_address, headers: headers
        }.not_to change(AdoptionApplication, :count)

        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json["code"]).to eq("VALIDATION_ERROR")
        expect(json["errors"]).to have_key("address")
      end
    end

    context "cuando la dirección enviada es inválida o incompleta" do
      it "no guarda ni la dirección ni la solicitud y devuelve 422" do
        invalid_payload = valid_payload.merge(
          address: { street: "Calle 7", number: "", city_id: city.id }
        )
        initial_address_count = Address.count

        expect {
          post "/api/v1/adoption_applications", params: invalid_payload, headers: headers
        }.not_to change(AdoptionApplication, :count)

        expect(Address.count).to eq(initial_address_count)
        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json["code"]).to eq("VALIDATION_ERROR")
        expect(json["errors"]).to have_key("number")
      end
    end
  end
end
