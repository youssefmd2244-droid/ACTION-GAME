# Secure API credentials for the asset pipeline

## Important
Never commit API tokens, paste them into issues, or send them in ChatGPT. Add credentials only in the repository's GitHub Actions secrets UI.

Open: **Settings → Secrets and variables → Actions → New repository secret**.

## Current no-key path
The Poly Haven downloader uses its public API and does not require a private API key. Keep using the `Free CC0 Asset Import (Poly Haven)` workflow for this path. Do not create a fake secret for it.

## Optional generator credentials
No generator secret is required until a specific hosted inference provider and its exact API endpoint are selected and tested. Do not add guessed names or empty values. Once a provider is selected, its integration change will document the exact secret name and wire it into a workflow using the `secrets` context.

## Recommended handling
- Prefer repository Actions secrets for this private project; use environment secrets if you later add approval gates.
- Grant tokens the narrowest available scope.
- Rotate a token immediately if it is exposed.
- Never print secrets in workflow logs. Do not use `echo`, shell tracing (`set -x`), or upload environment dumps.
- A missing optional secret should cause the optional generator step to be skipped, not fail the free CC0 pipeline.
