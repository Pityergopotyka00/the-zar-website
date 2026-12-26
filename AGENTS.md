# Codex instructions — THE ZAR

This repository is the **Cloudflare Workers website**, not the Roblox Studio place. There is NO `.rbxl` / `.rbxlx` project or Rojo game tree here yet. Editing `roblox/*.lua` does **not** publish scripts to the running game. Never claim the Roblox place was changed without an actual Roblox Studio / Open Cloud / Rojo deployment and a verified test.

## Roblox event work
- Primary task specification: `roblox/CODEX_INSTALL_20_EVENTS.md`.
- Use the user-provided `THE_ZAR_20_FPS_Events_Starter.zip` as the **source** for five modules; do not generate empty placeholders. If the ZIP is not available in the Codex environment, ask for it or for its extracted folder. Do not silently pretend it's committed to GitHub.
- Preserve the existing game's scripts, guns, damage pipeline, player spawn system, access gate, website, D1 database and UI. Integrate with them; do not replace them wholesale or expose secrets.
- The server alone validates damage/kills and triggers modes. Never add client-admin remotes or publish `GAME_API_KEY` to client scripts.
- First work in a private/test place or a Rojo-managed copy. Do not publish directly to the live Roblox experience without permission and passing test checks.
- Prefer small, reviewable commits and keep both website and Roblox interfaces backward-compatible.
- Run automated syntax/contract checks and Roblox Studio multi-client playtests where available. Explicitly report tests that could not be run.
