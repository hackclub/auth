# frozen_string_literal: true

# Base controller for mounted engines (Audits1984) that can't use Pundit's
# verify_authorized but still need super-admin + 2FA at the controller level,
# not just the route constraint.
module Backend
  class EngineBaseController < Backend::ApplicationController
    skip_after_action :verify_authorized

    before_action :require_super_admin!

    private

    def require_super_admin!
      head :not_found unless current_user&.super_admin?
    end
  end
end
