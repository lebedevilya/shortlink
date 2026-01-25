# Runbook

## Requirements

- Ruby 3.4.1 (rbenv recommended)
- Bundler
- SQLite3

## Setup

```bash
bundle install
rails db:prepare
```

## Run the app

```bash
rails s
```

Open `http://localhost:3000` for the UI.

## Tailwind

For live rebuilds, run Tailwind in another terminal:

```bash
rails tailwindcss:watch
```

If you have `foreman` installed, you can also use:

```bash
bin/dev
```

## Run tests

```bash
rspec
```
