# frozen_string_literal: true

module SpecialAppCards
  class Embassy < Base
    def visible?
      identity.ysws_eligible != false && Flipper.enabled?(:app_card_embassy_2026_12_24, identity)
    end

    def friendly_name = "Embassy"

    def tagline = "Build projects, earn stamps, get your very own Hack Club passport!"

    def icon = "embassy.png"

    def icon_background = "#A9B8DC"

    def url = "https://embassy.hackclub.com/?utm_source=hca"

    def launch_text = "Get your passport"
  end
end
