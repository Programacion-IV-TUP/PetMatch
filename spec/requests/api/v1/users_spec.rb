require 'rails_helper'

RSpec.describe "Api::V1::Users", type: :request do
  let!(:state) { State.create!(name: "Buenos Aires") }
  let!(:city) { City.create!(name: "La Plata", state: state) }

  describe "POST /api/v1/signup" do
    let(:valid_attributes) do
      {
        first_name: "Santiago",
        last_name: "Matheu",
        email: "santiago@test.com",
        password: "password123",
        phone: "+542211234567"
      }
    end

    context "con datos básicos sin dirección" do
      it "registra al usuario, devuelve status 201 y un token JWT" do
        post "/api/v1/signup", params: valid_attributes, headers: { "Accept-Language" => "es" }

        expect(response).to have_http_status(:created)
        json = JSON.parse(response.body)

        expect(json["status"]).to eq(201)
        expect(json["data"]["token"]).to be_present
        expect(json["data"]["user"]["email"]).to eq("santiago@test.com")
        expect(json["data"]["user"]["address"]).to be_nil
      end
    end

    context "cuando se envía dirección opcional" do
      it "registra al usuario junto con su dirección" do
        params_with_address = valid_attributes.merge(
          address: {
            street: "Calle 7",
            number: "850",
            city_id: city.id
          }
        )

        post "/api/v1/signup", params: params_with_address

        expect(response).to have_http_status(:created)
        json = JSON.parse(response.body)

        expect(json["data"]["user"]["address"]["street"]).to eq("Calle 7")
        expect(json["data"]["user"]["address"]["city_id"]).to eq(city.id)
      end
    end

    context "cuando faltan datos obligatorios de usuario" do
      it "rechaza la petición con status 422 Unprocessable Entity" do
        invalid_attributes = valid_attributes.except(:email)

        post "/api/v1/signup", params: invalid_attributes

        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)

        expect(json["code"]).to eq("VALIDATION_ERROR")
        expect(json["errors"]).to have_key("email_address")
      end
    end
  end
end
