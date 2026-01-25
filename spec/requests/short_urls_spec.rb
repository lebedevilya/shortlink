require "rails_helper"

RSpec.describe "ShortUrls", type: :request do
  before(:all) do
    ShortUrlsController.rate_limit to: 5,
                                   within: 60.seconds,
                                   only: %i[encode decode],
                                   with: -> { render_error("rate limit exceeded", status: :too_many_requests) }
  end

  before do
    Rails.cache.clear
  end

  describe "POST /encode" do
    it "returns a shortened url" do
      post "/encode", params: { url: "https://example.com/docs" }, as: :json

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["url"]).to eq("https://example.com/docs")
      expect(body["short_url"]).to match(%r{/[A-Za-z0-9_-]+$})
      expect(body["expires_at"]).not_to be_nil
    end

    it "rejects invalid urls" do
      post "/encode", params: { url: "not-a-url" }, as: :json

      expect(response).to have_http_status(422)
      body = JSON.parse(response.body)
      expect(body["error"]).to eq("url is required or invalid")
    end

    it "supports never expiring urls" do
      post "/encode", params: { url: "https://example.com/docs", expires_in_days: "never" }, as: :json

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["expires_at"]).to be_nil
    end

    it "rate limits repeated requests" do
      limit = 5

      limit.times do
        post "/encode", params: { url: "https://example.com/docs" }, as: :json
      end

      post "/encode", params: { url: "https://example.com/docs" }, as: :json

      expect(response).to have_http_status(:too_many_requests)
      body = JSON.parse(response.body)
      expect(body["error"]).to eq("rate limit exceeded")
    end
  end

  describe "POST /decode" do
    it "returns the original url" do
      post "/encode", params: { url: "https://example.com/docs" }, as: :json
      short_url = JSON.parse(response.body)["short_url"]

      post "/decode", params: { short_url: short_url }, as: :json

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["url"]).to eq("https://example.com/docs")
      expect(body["short_url"]).to eq(short_url)
    end

    it "rejects unknown codes" do
      post "/decode", params: { short_url: "https://short.est/unknown" }, as: :json

      expect(response).to have_http_status(:not_found)
      body = JSON.parse(response.body)
      expect(body["error"]).to eq("short_url not found")
    end

    it "rejects expired urls and discards them" do
      expired = ShortUrl.create!(
        original_url: "https://example.com/old",
        short_code: "expired1",
        expires_at: 2.days.from_now
      )

      travel_to(3.days.from_now) do
        post "/decode", params: { short_url: "http://localhost:3000/#{expired.short_code}" }, as: :json
      end

      expect(response).to have_http_status(:gone)
      body = JSON.parse(response.body)
      expect(body["error"]).to eq("short_url expired")
      expect(expired.reload.discarded_at).not_to be_nil
    end
  end
end
