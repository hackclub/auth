module OnboardingScenarios
  class SlackJoin < Base
    def self.slug = "slack"

    def title = "Join the Hack Club Slack!"

    def form_fields = [ :first_name, :last_name, :primary_email, :birthday, :country ]

    def next_action = :slack

    def slack_onboarding_flow = :internal_tutorial

    def first_step = :welcome

    def slack_channels = chans(:welcome_to_hack_club) + promotion_channels

    def send_ephemeral_in_channel? = true

    def ephemeral_channel = Rails.configuration.slack_channels[:welcome_to_hack_club]
  end
end
