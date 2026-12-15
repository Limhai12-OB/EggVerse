# EggVerse — Development Setup

| Field | Value |
|---|---|
| Document ID | EV-ENG-001 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Purpose

Get a working EggVerse development environment on macOS (Apple Silicon) — and know how CI reproduces it on Linux.

## 2. Requirements

| Tool | Version | Install method | Paid? |
|---|---|---|---|
| macOS on Apple Silicon | tested on macOS 26.6 (arm64) | — | — |
| Git | any recent (tested 2.54) | Xcode Command Line Tools | Free |
| Roblox Studio | latest (auto-updates) | create.roblox.com | Free |
| VS Code | latest | code.visualstudio.com | Free |
| Rokit | **1.2.0** | official GitHub release (see §3) | Free |
| rojo / StyLua / selene / lune / luau-lsp | pinned in `rokit.toml` | `rokit install` | Free |

## 3. Install Rokit (once per machine)

Rokit is installed from its **official GitHub release**, not via a piped script:

```bash
# Apple Silicon
curl -sSfL -o /tmp/rokit.zip \
  https://github.com/rojo-rbx/rokit/releases/download/v1.2.0/rokit-1.2.0-macos-aarch64.zip
unzip -o /tmp/rokit.zip -d /tmp/rokit && /tmp/rokit/rokit self-install
```

`self-install` places Rokit in `~/.rokit/bin` and adds `. "$HOME/.rokit/env"` to `~/.zshenv` (and `~/.profile`). Open a new terminal, then:

```bash
rokit --version   # rokit 1.2.0
```

No `sudo` is needed. To uninstall: delete `~/.rokit` and remove that line from `~/.zshenv`/`~/.profile`.

## 4. Install the project toolchain

```bash
cd EggVerse
rokit install          # reads rokit.toml; asks to trust each tool the first time
rojo --version         # Rojo 7.7.1
stylua --version       # stylua 2.6.0
selene --version       # selene 0.33.0
lune --version         # lune 0.11.2
luau-lsp --version     # 1.70.1
```

Tools resolve only inside the project directory (Rokit reads the nearest `rokit.toml`).

## 5. VS Code

Open the folder; accept the recommended extensions (`.vscode/extensions.json`): **Luau Language Server** (JohnnyMorganz.luau-lsp), **StyLua**, **Selene**, EditorConfig. Settings in `.vscode/settings.json` enable sourcemap auto-generation via Rojo and format-on-save.

## 6. Everyday commands

| Task | Command |
|---|---|
| All checks (same as CI) | `scripts/check.sh` |
| Format code | `scripts/check.sh format-fix` |
| Format check | `scripts/check.sh format` |
| Lint | `scripts/check.sh lint` |
| Type check (strict) | `scripts/check.sh typecheck` (downloads pinned Roblox type definitions to `.luau-lsp/` on first run) |
| Unit tests | `scripts/check.sh test` or `lune run tests/run.luau [filter]` |
| Build place file | `scripts/check.sh build` → `build/EggVerse.rbxlx` |
| Live sync to Studio | `rojo serve` (see §7) |

## 7. Connect Roblox Studio (manual)

1. **Install the Rojo plugin** (once): `rojo plugin install` — copies `RojoManagedPlugin.rbxm` to `~/Documents/Roblox/Plugins/` (done on this machine on 2026-12-15). Restart Studio.
2. Open your EggVerse place in Studio (or create a new Baseplate place and *File → Save to Roblox* as the development place).
3. Terminal: `rojo serve` (listens on `127.0.0.1:34872`).
4. Studio: *Plugins → Rojo → Connect*. Code appears under `ReplicatedStorage.Shared`, `ServerScriptService.Server`, `StarterPlayer.StarterPlayerScripts.Client`. Workspace is untouched.
5. Press **Play**. Output should show `[EggVerse][INFO][Server] Booting …` and the bottom-left dev badge should turn green: *EggVerse 0.2.0 • Studio • server ready ✓*.

See [ROBLOX_STUDIO_INTEGRATION](ROBLOX_STUDIO_INTEGRATION.md) for the one-time Studio settings (StreamingEnabled, API access, opt-in attribute).

## 8. Troubleshooting

| Symptom | Fix |
|---|---|
| `Failed to find tool 'x' in any project manifest` | Run from inside the repo; run `rokit install` |
| `command not found: rojo` | Open a new terminal (Rokit env), or `export PATH="$HOME/.rokit/bin:$PATH"` |
| Rokit GitHub rate limit during install | `rokit authenticate github --token <PAT with no scopes>` |
| Rojo plugin can't connect | Is `rojo serve` running? Port 34872 free? Plugin version matches 7.7.x? |
| Type check reports missing Roblox types | Delete `.luau-lsp/` and re-run `scripts/check.sh typecheck` |
| Dev badge stays "connecting…" or shows "connection failed" | Server boot failed: check Output for `Boot failed`; attribute `EggVerseBootError` on ReplicatedStorage (non-production) |
| `stylua --check` fails | `scripts/check.sh format-fix`, then commit |
