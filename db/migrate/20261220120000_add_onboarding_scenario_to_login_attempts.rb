class AddOnboardingScenarioToLoginAttempts < ActiveRecord::Migration[8.0]
  def change
    add_column :login_attempts, :onboarding_scenario, :string
  end
end
