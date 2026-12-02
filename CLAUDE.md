# Working in glass-skeleton

Instructions for agents, not a README: keep this file as rules for working on the repo without breaking it. When a change affects it (new files, build, workflow, conventions), update it in the same commit.

MIT Swift package plus app template to start iOS 26 SwiftUI apps. Modules `GlassCore`, `GlassUI`, `GlassCalendar`, `GlassLock`, `GlassMail`, `GlassStorage`, `GlassExport`, a `Showcase/` app and a `Template/` app.

## Rules
- The repo is public. Never write private, personal or unreleased information into code, comments, commits, the README or this file.
- In the README and release notes, describe only what the package does today. No promises about upcoming features.

## Build and test
- Do not expect a local Swift or Xcode toolchain. GitHub Actions `macos-26` is the only build. Its `concurrency` group keeps it to one macOS runner at a time: runs queue, and a newer queued run replaces an older queued one.
- After a push: `gh run list --limit 1`, `gh run watch <id> --exit-status`, on failure `gh run view <id> --log-failed`.

## Conventions
- No third-party dependencies.
- Pure logic in free functions with tests, thin views. Every string in `en` and `de`.
- No branding in the package: apps pass a `Brand`.
- Only generic, app independent code goes into the package. Never name or describe apps built on it.

## Releases
- Release: tag `vX.Y.Z` annotated, `git push origin main vX.Y.Z`, `gh release create`.
