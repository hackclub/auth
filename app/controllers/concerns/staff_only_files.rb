# every stored file is an identity document or evidence and only the backend shows them, so the
# gate is the backend's: an active staff account on a session that passed totp or a passkey.
# 404 rather than a login redirect, since these are image and iframe sources, not pages
module StaffOnlyFiles
  extend ActiveSupport::Concern

  include SessionsHelper

  included do
    prepend_before_action :require_staff_session
  end

  private

  def require_staff_session
    head :not_found unless current_identity&.backend_user&.active? && two_factor_session?
  end

  def two_factor_session?
    attempt = current_session&.login_attempt
    !!(attempt&.authenticated_with_totp || attempt&.authenticated_with_webauthn)
  end
end
