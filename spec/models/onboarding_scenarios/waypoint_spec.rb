require "rails_helper"

RSpec.describe OnboardingScenarios::Waypoint do
  let(:scenario) { described_class.new(create(:identity)) }

  it "is addressable from the dedicated join URL" do
    expect(described_class.slug).to eq("waypoint")
  end

  it "uses the standard full-member onboarding flow with Waypoint channels" do
    expect(scenario.slack_user_type).to eq(:full_member)
    expect(scenario.slack_channels).to eq([ "C0ASG1GCBA8", "C0AT6MV6SN4" ])
    expect(scenario.slack_onboarding_flow).to eq(:internal_tutorial)
    expect(scenario.next_action).to eq(:home)
  end

  it "uses Waypoint's supplied branding" do
    expect(scenario.logo_path).to eq("images/waypoint/waypoint-star.webp")
    expect(scenario.background_path).to eq("images/waypoint/waypoint-banner.webp")
  end
end
