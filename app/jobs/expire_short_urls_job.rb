class ExpireShortUrlsJob < ApplicationJob
  queue_as :background

  def perform
    ShortUrl.expire_stale!
  end
end
