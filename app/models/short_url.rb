require "uri"

class ShortUrl < ApplicationRecord
  InvalidUrl = Class.new(StandardError)
  InvalidExpiration = Class.new(StandardError)
  InvalidShortUrl = Class.new(StandardError)
  NotFound = Class.new(StandardError)
  Expired = Class.new(StandardError)

  normalizes :original_url, with: ->(url) { normalize_url(url) }
  normalizes :short_code, with: ->(code) { code.to_s.strip }

  validates :original_url, presence: true, uniqueness: { conditions: -> { where(discarded_at: nil) } }
  validates :short_code, presence: true, uniqueness: true
  validate :original_url_format
  validate :expires_at_in_future

  before_validation :assign_short_code, on: :create

  def self.normalize_url(raw_url)
    url = raw_url.to_s.strip
    return nil if url.empty?

    uri = URI.parse(url)
    return nil unless uri.is_a?(URI::HTTP) && uri.host.present?

    uri.to_s
  rescue URI::InvalidURIError
    nil
  end

  def self.active
    where(discarded_at: nil)
  end

  def self.expire_stale!(timestamp = Time.current)
    active.where("expires_at IS NOT NULL AND expires_at <= ?", timestamp)
          .update_all(discarded_at: timestamp)
  end

  def expired?(timestamp = Time.current)
    expires_at.present? && expires_at <= timestamp
  end

  def discard!(timestamp = Time.current)
    update_columns(discarded_at: timestamp, updated_at: Time.current)
  end

  def discarded?
    discarded_at.present?
  end

  private

  def assign_short_code
    return if short_code.present?

    loop do
      self.short_code = ShortUrl::CodeGenerator.new.call
      break unless self.class.exists?(short_code: short_code)
    end
  end

  def original_url_format
    return if self.class.normalize_url(original_url)

    errors.add(:original_url, "must be a valid HTTP/HTTPS URL")
  end

  def expires_at_in_future
    return if expires_at.blank?
    return if expires_at > Time.current

    errors.add(:expires_at, "must be in the future")
  end
end
