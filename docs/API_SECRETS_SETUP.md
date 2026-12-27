# Secure API credentials for the asset pipeline

## Important
Never commit API tokens, paste them into issues, or send them in ChatGPT. Add credentials only in the repository's GitHub Actions secrets UI.

Open: **Settings → Secrets and variables → Actions → New repository secret**.

## Gemini Interactions API smoke test
The optional workflow `.github/workflows/gemini-connection-check.yml` performs a real, text-only request to the Gemini Interactions API using `gemini-helium`.

To enable that test, create this repository Actions secret:

- Name: `GEMINI_API_KEY`
- Value: your Gemini API key from Google AI Studio.

The workflow never prints the key. It reports the provider's HTTP error code/status/message if the request fails, and only passes when the interaction completes and returns the expected text. A successful run proves that this key can invoke this model through the Interactions API at that time; it does not prove other models, paid quotas, or game-runtime integration.

## Current no-key asset path
The Poly Haven downloader uses its public API and does not require a private API key. Keep using the `Free CC0 Asset Import (Poly Haven)` workflow for this path. Do not create a fake secret for it.

## Optional generator credentials
No generator secret is required until a specific hosted inference provider and its exact API endpoint are selected and tested. The Gemini smoke-test key is not an asset-generation key and is not used by the Poly Haven workflow. Do not add guessed names or empty values.

## Recommended handling
- Prefer repository Actions secrets for this private project; use environment secrets if you later add approval gates.
- Grant tokens the narrowest available scope.
- Rotate a token immediately if it is exposed.
- Never print secrets in workflow logs. Do not use `echo`, shell tracing (`set -x`), or upload environment dumps.
- A missing optional secret should fail only the Gemini smoke-test workflow; it must not block the free CC0 asset pipeline.
