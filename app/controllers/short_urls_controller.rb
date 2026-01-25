class ShortUrlsController < ApplicationController
  protect_from_forgery with: :exception
  skip_before_action :verify_authenticity_token, if: -> { request.format.json? }

  def index
  end

  def encode
    short_url = ShortUrl::Encoder.new(
      url: params[:url],
      expires_at: params[:expires_at],
      expires_in_days: params[:expires_in_days]
    ).call

    render_success(short_url)
  rescue ShortUrl::InvalidUrl
    render_error("url is required or invalid")
  rescue ShortUrl::InvalidExpiration
    render_error("expires_at is invalid")
  end

  def decode
    short_url = ShortUrl::Decoder.new(short_url: params[:short_url]).call

    render_success(short_url)
  rescue ShortUrl::InvalidShortUrl
    render_error("short_url is required or invalid")
  rescue ShortUrl::Expired
    render_error("short_url expired", status: :gone)
  rescue ShortUrl::NotFound
    render_error("short_url not found", status: :not_found)
  end

  private

  def render_success(short_url)
    payload = {
      url: short_url.original_url,
      short_url: full_short_url(short_url.short_code),
      expires_at: short_url.expires_at&.iso8601
    }

    respond_to do |format|
      format.json { render json: payload }
      format.html do
        @result = payload
        render :index, status: :ok
      end
    end
  end

  def render_error(message, status: :unprocessable_entity)
    respond_to do |format|
      format.json { render json: { error: message }, status: status }
      format.html do
        flash.now[:alert] = message
        render :index, status: status
      end
    end
  end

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

  def full_short_url(code)
    "#{short_url_host}/#{code}"
  end

  def short_url_host
    AppConfig.short_url_host.presence || request.base_url
  end
end
