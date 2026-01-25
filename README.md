# ShortLink

ShortLink is a URL shortening service built with Ruby on Rails. It provides a
minimal UI plus a JSON API for encoding and decoding URLs. Short links are
persisted in SQLite so they survive restarts.

![Uploading image.png…]()

## API

`POST /encode`

Request:

```json
{ "url": "https://codesubmit.io/library/react" }
```

Optional expiration:

```json
{ "url": "https://codesubmit.io/library/react", "expires_in_days": 90 }
```

Use `"never"` or `"infinity"` to disable expiration:

```json
{ "url": "https://codesubmit.io/library/react", "expires_in_days": "never" }
```

Response:

```json
{ "url": "https://codesubmit.io/library/react", "short_url": "http://localhost:3000/GeAi9K", "expires_at": "2025-02-25T10:20:30Z" }
```

`POST /decode`

Request:

```json
{ "short_url": "http://localhost:3000/GeAi9K" }
```

Response:

```json
{ "url": "https://codesubmit.io/library/react", "short_url": "http://localhost:3000/GeAi9K", "expires_at": "2025-02-25T10:20:30Z" }
```

Expired links return `410 Gone`.

The base short URL defaults to the request host. Override it with
`APP_SHORT_URL_HOST` to return a custom domain.
Expiration defaults to 1 month. Override it with `APP_DEFAULT_EXPIRATION_DAYS`,
use `expires_in_days`/`expires_at` per request, or `"never"`/`"infinity"` for
non-expiring links.

## Run Instructions

See `RUNBOOK.md`.

## Security Notes (Attack Vectors)

- **Enumeration**: predictable short codes invite scraping. Mitigate with longer
  codes, rate limiting, and monitoring.
- **Abuse & phishing**: shortened links can hide malicious destinations. Add
  abuse reporting, allow/deny lists, and optional link previews.
- **Input validation**: accept only HTTP/HTTPS URLs and reject malformed input.
- **Denial of service**: large payloads or rapid POSTs can overwhelm the app.
  Add throttling, request size limits, and WAF rules.
- **Open redirect reputational risk**: if you add a redirect endpoint later,
  you become a vector for spam campaigns. Add abuse checks and optionally
  safe-browsing integrations.

## Scalability Notes

- Move persistence to Postgres and add read replicas for high decode traffic.
- Add a Redis cache for hot short codes and set TTLs to reduce DB reads.
- Partition/shard by short_code prefix if the table grows large.
- Use background jobs for analytics, link checks, and abuse scanning.
- Put the API behind a CDN/edge cache for popular short URLs.
