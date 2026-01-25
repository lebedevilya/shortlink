class ShortUrlsController < ApplicationController
  rate_limit to: AppConfig.rate_limit_max_requests.to_i,
             within: AppConfig.rate_limit_window_seconds.to_i.seconds,
             only: %i[encode decode],
             with: -> { render_error("rate limit exceeded", status: :too_many_requests) }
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
    @result = {
      url: short_url.original_url,
      short_url: full_short_url(short_url.short_code),
      expires_at: short_url.expires_at&.iso8601
    }

    respond_to do |format|
      format.turbo_stream { render action_name }
      format.json { render json: @result }
      format.html { render :index, status: :ok }
    end
  end

  def render_error(message, status: :unprocessable_entity)
    respond_to do |format|
      format.turbo_stream do
        @error_message = message
        render "error", status: status
      end
      format.json { render json: { error: message }, status: status }
      format.html do
        flash.now[:alert] = message
        render :index, status: status
      end
    end
  end

  def full_short_url(code)
    "#{short_url_host}/#{code}"
  end

  def short_url_host
    AppConfig.short_url_host.presence || request.base_url
  end
end
