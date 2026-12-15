# EggVerse — CI/CD

| Field | Value |
|---|---|
| Document ID | EV-ENG-006 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Continuous integration (`.github/workflows/ci.yml`)

Triggers: push to `main`, pull requests, manual dispatch. Runner: `ubuntu-latest`. Permissions: `contents: read`. Concurrency cancels superseded runs.

| Step | Command | Fails when |
|---|---|---|
| Checkout | `actions/checkout@v7` | — |
| Cache | `actions/cache@v6` for `~/.rokit/tool-storage` and `.luau-lsp` (key: OS + Rokit version + hash of `rokit.toml`) | — |
| Install Rokit | download official `rokit-1.2.0-linux-x86_64.zip` release → `rokit self-install` | download/unzip fails |
| Install tools | `rokit authenticate github` (built-in `GITHUB_TOKEN`, avoids API rate limits) → `rokit install --no-trust-check` → print versions | pin missing |
| Format | `scripts/check.sh format` (`stylua --check src tests`) | any unformatted file |
| Lint | `scripts/check.sh lint` (`selene src`) | any error |
| Type check | `scripts/check.sh typecheck` (Rojo sourcemap + pinned Roblox definitions from luau-lsp 1.70.1 + `luau-lsp analyze`) | any type error |
| Tests | `scripts/check.sh test` (`lune run tests/run.luau`) | any failure / zero specs |
| Build | `scripts/check.sh build` (`rojo build` → `build/EggVerse.rbxlx`) | project invalid |
| Artifact | `actions/upload-artifact@v7` (7 days) | — |

Local parity: `scripts/check.sh` runs the identical steps.

> Status: the workflow file is committed; its **first GitHub run has not been observed** by the agent at the time of writing. All steps were executed locally on macOS arm64 with the same tool versions (see PROJECT_STATUS / final report).

## 2. Hardening backlog

- Pin actions by commit SHA before any secrets are added.
- Add Dependabot for GitHub Actions.
- Branch protection on `main` requiring CI (GitHub settings — owner).

## 3. Continuous delivery (deferred)

Publishing stays manual from Studio during development. Later options: `rojo upload` or Open Cloud Place Publishing API from a protected workflow with an API key secret limited to the development experience; production publishing remains a manual, owner-approved action.
