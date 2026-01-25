class AppConfig < ApplicationConfig
  attr_config :short_url_host,
              :default_expiration_days,
              :rate_limit_max_requests,
              :rate_limit_window_seconds

  def default_expiration_days
    super || 30
  end

  def rate_limit_max_requests
    super || 100
  end

  def rate_limit_window_seconds
    super || 60
  end
end
