require "rails_helper"

# a route without an action answers 500 in production
RSpec.describe "Routes", type: :routing do
  it "all lead to an action or a template" do
    dead = Rails.application.routes.routes.filter_map do |route|
      controller, action = route.defaults.values_at(:controller, :action)
      next unless controller && Rails.root.join("app/controllers/#{controller}_controller.rb").exist?

      klass = "#{controller.camelize}Controller".constantize
      next if klass.action_methods.include?(action) || klass.new.template_exists?(action, klass._prefixes)

      "#{controller}##{action}"
    end

    expect(dead.uniq).to be_empty, dead.uniq.join("\n")
  end
end
