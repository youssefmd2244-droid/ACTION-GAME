---
name: godot-ci-debugging
description: Diagnose and repair failing Godot 4.4.1 GitHub Actions workflows without hiding regressions. Use when CI, smoke tests, import, or Android export fails.
---

# Godot CI debugging

1. Read repository instructions and identify the exact commit SHA and failed workflow/job.
2. Fetch the complete failing step log. Record the first actionable error and all related assertions.
3. Reproduce with the repository's pinned Godot version (4.4.1); do not silently switch engine versions.
4. Separate parse/import errors, test setup errors, incorrect assertions, runtime defects, and Android export configuration.
5. Fix the underlying cause. Never remove tests, lower coverage, or change expected behavior without explaining why the old expectation was wrong.
6. Add a focused regression test and run it first, then the full workflow.
7. Verify APK export separately from test success.
8. Report exact commit, workflow status, and any unverified device behavior.
