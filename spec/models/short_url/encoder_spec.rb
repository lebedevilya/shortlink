require "rails_helper"

RSpec.describe ShortUrl::Encoder do
  describe "#call" do
    it "creates a new short url" do
      encoder = described_class.new(url: "https://example.com")
      short_url = encoder.call

      expect(short_url).to be_persisted
      expect(short_url.original_url).to eq("https://example.com")
      expect(short_url.short_code).to be_present
    end

    it "returns existing active short url for same original url" do
      existing = ShortUrl.create!(original_url: "https://example.com", short_code: "exist")

      encoder = described_class.new(url: "https://example.com")
      result = encoder.call

      expect(result.id).to eq(existing.id)
      expect(result.short_code).to eq("exist")
    end

    it "creates new if existing is expired" do
      existing = ShortUrl.create!(original_url: "https://example.com", short_code: "expired", expires_at: 1.day.from_now)
      existing.update_columns(expires_at: 1.day.ago) # bypass validation

      encoder = described_class.new(url: "https://example.com")
      result = encoder.call

      expect(result.id).not_to eq(existing.id)
      expect(existing.reload).to be_discarded
    end

    it "raises InvalidUrl for bad URLs" do
      encoder = described_class.new(url: "bad-url")
      expect { encoder.call }.to raise_error(ShortUrl::InvalidUrl)
    end
  end
end
