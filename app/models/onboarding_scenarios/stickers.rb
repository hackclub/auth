module OnboardingScenarios
  class Stickers < Base
    def self.slug = "stickers"

    def title = "Welcome to Stickers"

    def form_fields = [ :first_name, :last_name, :primary_email, :birthday, :country ]

    def slack_user_type = :full_member

    def slack_channels = chans(:stickers, :stickers_bulletin, :stickers_help, :identity_help, :help, :welcome_to_hack_club, :slack_guide, :library, :lounge, :welcome, :happenings, :community, :announcements, :news_wire)

    def slack_onboarding_flow = :internal_tutorial

    def first_step = :welcome

    def next_action = :home

    def logo_path = "images/stickers/logo.webp"
    def background_path = "images/stickers/bg_light.webp"
    def dark_mode_background_path = "images/stickers/bg_dark.webp"
    def stylesheet_path = "scenario_stickers.scss"

    def card_attributes = { wide_logo: true }
  end
end
