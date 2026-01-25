# Runbook

## Requirements

- Ruby 3.4.1 (rbenv recommended)
- Bundler
- SQLite3

## Setup

```bash
rbenv exec bundle install
rbenv exec rails db:prepare
```

## Run the app

```bash
APP_SHORT_URL_HOST=http://localhost:3000 APP_DEFAULT_EXPIRATION_DAYS=30 rbenv exec rails server
```

Open `http://localhost:3000` for the UI.

## Tailwind

For live rebuilds, run Tailwind in another terminal:

```bash
rbenv exec rails tailwindcss:watch
```

If you have `foreman` installed, you can also use:

```bash
bin/dev
```

## Run tests

```bash
rbenv exec rspec
```
