# frozen_string_literal: true

module OnboardingScenarios
  class Waypoint < Base
    def self.slug = "waypoint"

    def title = "Welcome to Waypoint!"

    def form_fields = [ :first_name, :last_name, :primary_email, :birthday, :country ]

    def slack_user_type = :full_member
    def slack_channels = chans(:waypoint, :waypoint_announcements)
    def slack_onboarding_flow = :internal_tutorial
    def next_action = :home

    def logo_path = "images/waypoint/waypoint-star.webp"
    def background_path = "images/waypoint/waypoint-banner.webp"
    def dark_mode_background_path = "images/waypoint/waypoint-banner.webp"
  end
end
