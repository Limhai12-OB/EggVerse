# AGENTS.md — instructions for AI coding agents

EggVerse is a Roblox creature-collection game (Luau, Rojo). Read before working:
`README.md` → `docs/05-management/PROJECT_STATUS.md` → the relevant `docs/06-architecture/*` doc.
Full workflow: `docs/07-engineering/AI_AGENT_WORKFLOW.md`.

## Rules
- **Server-authoritative.** Clients send requests; the server decides currency, rewards, outcomes, ownership. Never trust client values.
- **Code lives in Git.** Edit `src/` only; Rojo syncs to Studio. Never edit synced scripts inside Studio or via MCP `multi_edit`.
- **World lives in Studio.** Workspace, terrain, models, lighting are Studio-managed; never add them to `default.project.json`.
- **Data safety.** Never enable production DataStores; Studio uses in-memory data by default (ADR-0007).
- **No publishing, purchases, or credential requests.** Save places locally only. Never upload or insert assets to Roblox without explicit owner authorization; never invent Roblox asset ids.
- **Content is data.** Species/eggs/abilities/puzzles/quests are in `src/shared/Content`; `ContentValidator` must pass (Two-Solution Rule).
- **Strict Luau** (`--!strict`), StyLua formatting, no Toolbox scripts, no `require(assetId)`, player text via localization keys.
- **Report honestly.** Never claim a test, playtest, or CI run passed without its actual output.

## Commands
```bash
scripts/check.sh            # format · lint · strict typecheck · Lune tests · Rojo build (CI parity)
scripts/check.sh format-fix # apply StyLua
lune run tests/run.luau X   # run specs matching X
rojo serve                  # live sync (localhost:34872)
python3 assets/blender/scripts/evtool.py doctor|build <ID>|build --all|validate|test|clean
                            # Blender asset pipeline (docs/08-art-production/BLENDER_AGENT_WORKFLOW.md)
```

## Workflow
1. Read the relevant docs/ADRs. 2. Change code + tests together. 3. `scripts/check.sh` green.
4. Record new decisions in `docs/05-management/DECISION_LOG.md` / an ADR. 5. Commit with a type prefix (`feat:`, `fix:`, `docs:`, …) and push to `origin/main`.
