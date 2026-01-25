require "rails_helper"

RSpec.describe ShortUrl, type: :model do
  describe "validations" do
    it "validates presence of original_url" do
      short_url = ShortUrl.new(original_url: nil)
      expect(short_url).not_to be_valid
      expect(short_url.errors[:original_url]).to include("can't be blank")
    end

    it "validates format of original_url" do
      short_url = ShortUrl.new(original_url: "not-a-url")
      expect(short_url).not_to be_valid
      expect(short_url.errors[:original_url]).to include("must be a valid HTTP/HTTPS URL")
    end

    it "validates uniqueness of short_code" do
      ShortUrl.create!(original_url: "https://example.com", short_code: "taken")
      duplicate = ShortUrl.new(original_url: "https://example.org", short_code: "taken")
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:short_code]).to include("has already been taken")
    end

    it "allows same original_url if previous was discarded" do
      first = ShortUrl.create!(original_url: "https://example.com/unique", short_code: "first")
      first.discard!

      second = ShortUrl.new(original_url: "https://example.com/unique", short_code: "second")
      expect(second).to be_valid
    end
  end

  describe ".normalize_url" do
    it "strips whitespace" do
      expect(ShortUrl.normalize_url("  https://test.com  ")).to eq("https://test.com")
    end

    it "returns nil for invalid urls" do
      expect(ShortUrl.normalize_url("ftp://test.com")).to be_nil
      expect(ShortUrl.normalize_url("just-text")).to be_nil
    end
  end

  describe "#expired?" do
    it "returns true if expires_at is in the past" do
      short_url = ShortUrl.new(expires_at: 1.minute.ago)
      expect(short_url).to be_expired
    end

    it "returns false if expires_at is in the future" do
      short_url = ShortUrl.new(expires_at: 1.minute.from_now)
      expect(short_url).not_to be_expired
    end

    it "returns false if expires_at is nil" do
      short_url = ShortUrl.new(expires_at: nil)
      expect(short_url).not_to be_expired
    end
  end
end
