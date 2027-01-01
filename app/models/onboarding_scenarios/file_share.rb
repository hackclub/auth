# frozen_string_literal: true

module OnboardingScenarios
  class FileShare < DefaultJoin
    def self.slug = "file-share"
    def self.direct_join? = false

    def accepts_adults = true
    def should_create_slack? = @identity.age < 19
    def next_action = :home
  end
end
