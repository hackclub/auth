Rails.application.configure do
  # reports to sentry; enforce it once those go quiet
  config.content_security_policy_report_only = true
  config.content_security_policy_nonce_generator = ->(_request) { SecureRandom.base64(16) }
  config.content_security_policy_nonce_directives = %w[script-src]

  config.content_security_policy do |policy|
    vite = ViteRuby.config.host_with_port if Rails.env.development?

    policy.default_src :self
    # alpine's standard build evals every expression; the @alpinejs/csp build is what lets this go
    policy.script_src :self, :unsafe_eval, "https://maps.googleapis.com", "https://*.gstatic.com", *("http://#{vite}" if vite)
    policy.style_src :self, :unsafe_inline, "https://fonts.googleapis.com"
    policy.font_src :self, :data, "https://cdn.jsdelivr.net", "https://fonts.gstatic.com"
    policy.img_src :self, :data, :blob, :https
    policy.media_src :self, :blob
    policy.connect_src :self, "https://*.googleapis.com", "https://*.withpersona.com", *([ "http://#{vite}", "ws://#{vite}" ] if vite)
    policy.frame_src :self, "https://*.withpersona.com", "https://are-we-there-yet.hackclub.com"
    policy.worker_src :self, :blob
    policy.object_src :none
    policy.base_uri :self
    policy.frame_ancestors :self
    # no form-action: chrome applies it to the redirect after a submit, and oauth and saml end at every client's own url

    policy.report_uri Sentry::DSN.new(ENV["SENTRY_DSN"]).csp_report_uri if ENV["SENTRY_DSN"].present?
  end
end
