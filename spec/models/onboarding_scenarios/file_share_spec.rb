require "rails_helper"

RSpec.describe OnboardingScenarios::FileShare do
  let(:scenario) { OnboardingScenarios::Base.find_by_slug("file-share") }

  it "can be selected for OAuth apps and uses the standard signup form" do
    expect(OnboardingScenarios::Base.available_slugs).to include("file-share")
    expect(scenario).to eq(described_class)
    expect(scenario.new(nil).form_fields).to eq(OnboardingScenarios::DefaultJoin.new(nil).form_fields)
  end

  it "accepts adults without directing them to Slack or creating a Slack account" do
    [ 19, 40 ].each do |age|
      flow = scenario.new(instance_double(Identity, age: age))
      expect(flow.accepts_adults).to be(true)
      expect(flow.should_create_slack?).to be(false)
      expect(flow.next_action).to eq(:home)
    end
  end

  it "preserves the lower age limit and teen onboarding" do
    flow = scenario.new(instance_double(Identity, age: 18))
    expect(flow.accepts_under13).to be(false)
    expect(flow.should_create_slack?).to be(true)
  end

  it "leaves the default adult policy unchanged" do
    expect(OnboardingScenarios::DefaultJoin.new(nil).accepts_adults).to be(false)
  end

  it "only applies through OAuth" do
    expect(scenario.direct_join?).to be(false)
    expect(OnboardingScenarios::DefaultJoin.direct_join?).to be(true)
  end
end
