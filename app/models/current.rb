class Current < ActiveSupport::CurrentAttributes
  attribute :session

  def two_factor_session?
    attempt = session&.login_attempt
    !!(attempt&.authenticated_with_totp || attempt&.authenticated_with_webauthn)
  end
end
