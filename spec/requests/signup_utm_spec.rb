require "rails_helper"

RSpec.describe "Signup UTM capture", type: :request do
  before do
    allow(SlackService).to receive(:find_by_email).and_return(nil)
    allow(IdentityMailer).to receive_message_chain(:v2_login_code, :deliver_later)
  end

  def signup_params(overrides = {})
    {
      identity: {
        first_name: "Fiona",
        last_name: "Hackworth",
        primary_email: "fiona#{SecureRandom.hex(4)}@example.com",
        birthday: "2008-03-15",
        country: "US"
      }
    }.deep_merge(overrides)
  end

  describe "POST /signup with UTM params" do
    it "stores utm params on the identity" do
      post signup_path, params: signup_params.merge(
        utm_source: "twitter",
        utm_medium: "social",
        utm_campaign: "winter2026"
      )

      identity = Identity.last
      expect(identity.initial_utm).to eq(
        "utm_source" => "twitter",
        "utm_medium" => "social",
        "utm_campaign" => "winter2026"
      )
    end

    it "ignores blank utm values" do
      post signup_path, params: signup_params.merge(
        utm_source: "twitter",
        utm_medium: "",
        utm_campaign: nil
      )

      identity = Identity.last
      expect(identity.initial_utm).to eq("utm_source" => "twitter")
    end

    it "truncates oversized utm values" do
      post signup_path, params: signup_params.merge(
        utm_source: "a" * 1000
      )

      identity = Identity.last
      expect(identity.initial_utm["utm_source"].length).to eq(200)
    end

    it "stores nil when no utm params present" do
      post signup_path, params: signup_params

      identity = Identity.last
      expect(identity.initial_utm).to be_nil
    end
  end

  describe "POST /signup with UTMs in OAuth return_to" do
    it "extracts utm params from the return_to query string" do
      return_to = "/oauth/authorize?client_id=abc&utm_source=partner&utm_campaign=launch"

      post signup_path, params: signup_params.merge(return_to: return_to)

      identity = Identity.last
      expect(identity.initial_utm).to eq(
        "utm_source" => "partner",
        "utm_campaign" => "launch"
      )
    end

    it "prefers top-level utm params over return_to ones" do
      return_to = "/oauth/authorize?client_id=abc&utm_source=partner"

      post signup_path, params: signup_params.merge(
        return_to: return_to,
        utm_source: "direct"
      )

      identity = Identity.last
      expect(identity.initial_utm).to eq("utm_source" => "direct")
    end
  end

  describe "GET /signup passes UTMs through as hidden fields" do
    it "renders hidden fields for utm params" do
      get signup_path, params: { utm_source: "twitter", utm_medium: "social" }

      expect(response.body).to include('name="utm_source"')
      expect(response.body).to include('value="twitter"')
      expect(response.body).to include('name="utm_medium"')
      expect(response.body).to include('value="social"')
    end
  end
end
