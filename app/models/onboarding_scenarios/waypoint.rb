# frozen_string_literal: true

module OnboardingScenarios
  class Waypoint < Base
    def self.slug = "waypoint"

    def title = "Welcome to Waypoint!"

    def form_fields = [ :first_name, :last_name, :primary_email, :birthday, :country ]

    # Waypoint is a self-contained YSWS community. Joining it must not put a
    # participant through the general Slack tutorial or grant broad workspace
    # membership.
    def slack_user_type = :multi_channel_guest
    def slack_channels = chans(:waypoint, :waypoint_announcements)
    def slack_onboarding_flow = :external_program
    def add_existing_slack_user_to_channels? = true
    def next_action = :slack

    # Joining Waypoint is not a final-YSWS eligibility decision.
    def accepts_adults = true

    def logo_path = "images/waypoint/waypoint-star.png"
    def background_path = "images/waypoint/waypoint-banner.png"
    def dark_mode_background_path = "images/waypoint/waypoint-banner.png"
  end
end
