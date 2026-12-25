require "rails_helper"

RSpec.describe "Content security policy", type: :request do
  it "gives every inline script this response's nonce" do
    get welcome_path
    nonce = response.headers["Content-Security-Policy-Report-Only"][/'nonce-([^']+)'/, 1]
    scripts = Nokogiri::HTML(response.body).css("script:not([src]):not([type='application/json'])")

    expect(scripts).not_to be_empty
    expect(scripts.map { |script| script["nonce"] }).to all(eq(nonce))
  end
end
