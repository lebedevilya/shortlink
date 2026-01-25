class ShortUrl::Encoder
  extend Dry::Initializer[undefined: false]

  option :url
  option :expires_at, optional: true
  option :expires_in_days, optional: true
  option :now, default: proc { Time.current }

  def call
    normalized = ShortUrl.normalize_url(url)
    raise ShortUrl::InvalidUrl unless normalized

    ShortUrl.expire_stale!(now)

    record = ShortUrl.active.find_by(original_url: normalized)
    if record
      return record unless record.expired?(now)

      record.discard!(now)
    end

    ShortUrl.create!(original_url: normalized, expires_at: parse_expiration)
  end

  private

  def parse_expiration
    return parse_expires_at if expires_at.present?
    return parse_expires_in_days if expires_in_days.present?

    default_expiration
  end

  def parse_expires_at
    value = expires_at.to_s.strip
    return nil if never?(value)
    return default_expiration if value.empty?

    Time.iso8601(value)
  rescue ArgumentError
    raise ShortUrl::InvalidExpiration
  end

  def parse_expires_in_days
    value = expires_in_days.to_s.strip
    return nil if never?(value)
    return default_expiration if value.empty?

    days = Integer(value, 10)
    raise ShortUrl::InvalidExpiration if days <= 0

    now + days.days
  rescue ArgumentError
    raise ShortUrl::InvalidExpiration
  end

  def default_expiration
    days = Integer(AppConfig.default_expiration_days, 10)
    now + days.days
  rescue ArgumentError, TypeError
    now + 1.month
  end

  def never?(value)
    value.casecmp("never").zero? || value.casecmp("infinity").zero?
  end
end
