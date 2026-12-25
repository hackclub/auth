require "rails_helper"

RSpec.describe "Rack::Attack throttle keys" do
  # env_for reads a leading // as a host; puma passes the path through as-is
  def keys_for(path)
    env = Rack::MockRequest.env_for("/", method: "POST", params: { "email" => "v@example.com" }).merge("PATH_INFO" => path, "REMOTE_ADDR" => "203.0.113.7")
    request = Rack::Attack::Request.new(env)
    Rack::Attack.throttles.filter_map { |name, throttle| [ name, throttle.block.call(request) ] if throttle.block.call(request) }.to_h
  end

  {
    "/login" => %w[//login /login/ /%6Cogin /login.json],
    "/login/ABC/verify" => %w[//login/ABC/verify /login//ABC/verify /login/%41BC/verify /login/ABC//verify],
    "/login/ABC/totp" => %w[//login/ABC/totp /login/%41BC/totp],
    "/login/ABC/backup_code" => %w[//login/ABC/backup_code],
    "/step_up/verify" => %w[//step_up/verify],
    "/signup" => %w[//signup],
    "/oauth/token" => %w[//oauth/token]
  }.each do |canonical, variants|
    variants.each do |variant|
      it "throttles #{variant} under the same keys as #{canonical}" do
        expect(keys_for(canonical)).to be_present
        expect(keys_for(variant)).to eq(keys_for(canonical))
      end
    end
  end
end
