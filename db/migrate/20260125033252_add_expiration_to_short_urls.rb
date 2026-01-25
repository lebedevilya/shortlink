class AddExpirationToShortUrls < ActiveRecord::Migration[8.1]
  def change
    add_column :short_urls, :expires_at, :datetime
    add_column :short_urls, :discarded_at, :datetime

    remove_index :short_urls, :original_url
    add_index :short_urls, :original_url, unique: true, where: "discarded_at IS NULL"
    add_index :short_urls, :expires_at
    add_index :short_urls, :discarded_at
  end
end
