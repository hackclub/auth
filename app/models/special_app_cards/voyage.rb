# frozen_string_literal: true

module SpecialAppCards
  class Voyage < Base
    def visible?
      identity.ysws_eligible != false && Flipper.enabled?(:app_card_voyage_2026_12_09, identity)
    end

    def friendly_name = "Voyage"

    def tagline = "Explore Treasure Island, join a campaign, and earn prizes!"

    def icon = "voyage.png"

    def url = "https://voyage.hackclub.com/?utm_source=hca"

    def launch_text = "Start your Voyage!"
  end
end
