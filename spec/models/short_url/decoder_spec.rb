require "rails_helper"

RSpec.describe ShortUrl::Decoder do
  describe "#call" do
    let!(:short_url) { ShortUrl.create!(original_url: "https://example.com", short_code: "valid") }

    it "finds by code" do
      decoder = described_class.new(short_url: "valid")
      expect(decoder.call).to eq(short_url)
    end

    it "finds by full url" do
      decoder = described_class.new(short_url: "http://host/valid")
      expect(decoder.call).to eq(short_url)
    end

    it "raises NotFound for non-existent code" do
      decoder = described_class.new(short_url: "missing")
      expect { decoder.call }.to raise_error(ShortUrl::NotFound)
    end

    it "raises Expired if link is expired" do
      expired = ShortUrl.create!(original_url: "https://example.com/unique", short_code: "expired", expires_at: 1.day.from_now)
      expired.update_columns(expires_at: 1.day.ago)

      decoder = described_class.new(short_url: "expired")

      expect { decoder.call }.to raise_error(ShortUrl::Expired)
      expect(expired.reload).to be_discarded
    end
  end
end
