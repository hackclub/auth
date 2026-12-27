module IdentityAware
  extend ActiveSupport::Concern

  private

  # staff powers outside /backend need what /backend needs: an active account on a session that
  # passed totp or a passkey (a Backend::User user only exists once /backend has checked both)
  def backend_user
    case user
    when Backend::User then user
    when Identity then user.backend_user if user.backend_user&.active? && Current.two_factor_session?
    end
  end

  def identity
    case user
    when Identity then user
    when Backend::User then user.identity
    end
  end

  def owns?
    record.respond_to?(:identity) && record.identity == identity
  end

  def super_admin? = backend_user&.super_admin?

  def program_manager? = backend_user&.program_manager?
end
