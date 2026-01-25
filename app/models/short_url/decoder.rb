require "uri"

class ShortUrl::Decoder
  extend Dry::Initializer[undefined: false]

  option :short_url
  option :now, default: proc { Time.current }

  def call
    code = extract_code(short_url)
    raise ShortUrl::InvalidShortUrl if code.blank?

    record = ShortUrl.find_by(short_code: code)
    raise ShortUrl::NotFound unless record

    if record.discarded_at.present? || record.expired?(now)
      record.discard!(now) if record.discarded_at.nil?
      raise ShortUrl::Expired
    end

    record
  end

  private

  def extract_code(raw_short_url)
    text = raw_short_url.to_s.strip
    return if text.empty?
    return text if text.match?(/\A[0-9A-Za-z]+\z/)

    uri = URI.parse(text)
    path = uri.path.to_s
    return if path.empty?

    path.split("/").reject(&:empty?).last
  rescue URI::InvalidURIError
    nil
  end
end
