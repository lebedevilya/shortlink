class AppConfig < ApplicationConfig
  attr_config :short_url_host, default_expiration_days: 30
end
