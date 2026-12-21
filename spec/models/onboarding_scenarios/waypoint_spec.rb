require "rails_helper"

RSpec.describe OnboardingScenarios::Waypoint do
  let(:scenario) { described_class.new(create(:identity)) }

  it "is addressable from the dedicated join URL" do
    expect(described_class.slug).to eq("waypoint")
  end

  it "creates a two-channel guest without the general Slack tutorial" do
    expect(scenario.slack_user_type).to eq(:multi_channel_guest)
    expect(scenario.slack_channels).to eq([ "C0ASG1GCBA8", "C0AT6MV6SN4" ])
    expect(scenario.slack_onboarding_flow).to eq(:external_program)
    expect(scenario.add_existing_slack_user_to_channels?).to be(true)
    expect(scenario.next_action).to eq(:slack)
  end

  it "uses Waypoint's supplied branding" do
    expect(scenario.logo_path).to eq("images/waypoint/waypoint-star.png")
    expect(scenario.background_path).to eq("images/waypoint/waypoint-banner.png")
  end
end
