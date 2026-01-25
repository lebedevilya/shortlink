## Plan

1. Initialize Rails app (solid stack, sqlite) and configure for JSON-only endpoints.
2. Implement URL persistence model, encoder/decoder service, and `/encode`/`/decode` controllers/routes.
3. Add tests for both endpoints and core encoding/decoding behavior, including persistence across restart.
4. Document setup/run instructions, security + scaling notes in README, and answer open questions in a separate file.

## Questions

- What base short URL should we use in responses (e.g., `https://short.est`)?
- Do you want a JSON-only API app (`--api`) or full Rails with views (even though we won't use them)?
