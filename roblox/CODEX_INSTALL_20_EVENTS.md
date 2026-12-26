# Codex task: install ALL 20 THE ZAR FPS events into the actual Roblox game

## Goal
Install and integrate **all 20 playable event modes** (1 Gun Game Roulette; 2 Floor is Lava; 3 Glass Cannon; 4 Juggernaut Heist; 5 Blackout; 6 One in Chamber; 7 Moonwalk; 8 Community Milestone; 9 Bounty; 10 Scavenger Drop; 11 Ricochet Only; 12 Hot Potato; 13 Prop Hunt; 14 Fog; 15 Double-Edged; 16 No HUD; 17 Moving Zone; 18 Extraction Rush; 19 Reverse Gun Game; 20 Vampire) into the user's existing Roblox experience, while preserving all current THE ZAR systems.

### Step 0 — obtain real game access
1. Inspect this GitHub repo. It contains Cloudflare website files and `roblox` reference scripts but **no Roblox place file or Rojo-managed place project**. You cannot publish gameplay from this repository alone.
2. Locate a locally mounted `.rbxlx` / `.rbxl`, a Roblox Studio workspace, or an existing Rojo project and its `default.project.json`. If none exists, ask for the actual game file / sync connection or direct the user to open the existing place in Roblox Studio. Do **not** create an unrelated empty Roblox game and call it integrated.
3. Locate `THE_ZAR_20_FPS_Events_Starter.zip` supplied by the user. Extract the five files. If not available, request it; do not substitute a sketch.
4. Save/commit a backup of the current playable place before modifications. Inspect existing combat, respawn, HUD, anti-cheat, round manager, event assets, and `ZAR_Authorized` access gate.

### Step 1 — install correct Explorer instances
From the ZIP, put full source code into:
```
ReplicatedStorage/ZAR_Events/EventConfig            [ModuleScript: ReplicatedStorage/ZAR_Events/EventConfig.lua]
ServerScriptService/ZAR_Events/Janitor              [ModuleScript: ServerScriptService/ZAR_Events/Janitor.lua]
ServerScriptService/ZAR_Events/EventModes           [ModuleScript: ServerScriptService/ZAR_Events/EventModes.lua]
ServerScriptService/ZAR_Events/EventServer          [Script: ServerScriptService/ZAR_Events/EventServer.server.lua]
StarterPlayer/StarterPlayerScripts/EventClient     [LocalScript: StarterPlayer/StarterPlayerScripts/EventClient.client.lua]
```
EventServer creates `ReplicatedStorage.ZAR_Events.EventRemote` (RemoteEvent) and `ServerScriptService.ZAR_WebModeCommand` (BindableEvent) if missing.
Preserve existing `ServerScriptService` scripts, notably `TheZARCodeRedeem` and `ZARLiveEvents`.
Create `Workspace.ZAR_Map` and place invisible anchored non-colliding marker Parts at correct map coordinates:
`ArenaCenter`, `ZoneStart`, `ZoneEnd`, `SupplyDrop`, `ExtractionItem`, `ExtractionPad`. Optional `PropTargets` folder must map to actual prop geometry.

### Step 2 — adapt to actual game (not just paste)
- Audit existing weapons and server damage logic. The ZIP includes **fictional arcade blaster** test weapons. Hook the server-confirmed shots/kills to the existing weapon system or safely disable duplicate weapon/damage scripts. Do not allow both combat systems to apply damage for one hit.
- Respect teams, spawns, existing 150 HP rules when not in special modes, round timers, anti-cheat and score/XP. Do not make client-supplied damage, kills, payouts, inventory or win conditions authoritative.
- Prevent fighting before website access is granted: respect `player:GetAttribute("ZAR_Authorized")`; watch `Players.CharacterAutoLoads=false` and avoid duplicate LoadCharacter.
- Replace temporary/placeholder art with existing map parts when available. Create necessary in-Studio assets for crates, objective, extraction marker, player markers, projectile and lighting effects as needed.
- Implement remaining production gaps explicitly: Gun Game HUD/modifier control effects, throwing/flashbang abilities where desired, usable NVG toggle, proper Juggernaut visual/objective, weekend global contribution/entitlements, K/D bounty indicator, mythic crate pickup, prop roles/disguises and hunter penalty, side-scrolling storm presentation, real extraction teams/elevator, inventory-backed rewards.
- For each mode, verify timeout, win/death handling, player leaving, rejoining/late join, mid-event respawn, overlap/retrigger and full cleanup. Do not claim a mode completed simply because it has a handler name.

### Step 3 — connect website Admin Abuse (AA)
Already committed on the website `main` branch:
- `public/admin.html` has 20 `mode_01` … `mode_20` options under **Admin → Game Integration → LIVE ADMIN ABUSE / EVENT CONTROL**.
- `src/index.js` validates admin session and records commands in `zar_live_events`.
- `roblox/ZARLiveEvents.server.lua` polls `GET https://the-zar-website.pityergopotyka.workers.dev/api/game/events?after=<id>` with server-only `Authorization: Bearer GAME_API_KEY`. It forwards `mode_NN` to `ServerScriptService.ZAR_WebModeCommand:Fire(id,duration)`.
- Put the **latest actual file contents** of `roblox/ZARLiveEvents.server.lua` into ServerScriptService as a Script and `roblox/ZARLiveEvents.client.lua` into StarterPlayerScripts as LocalScript. This is separate from the five ZIP files. Keep the four existing website AA events working: disco, low_gravity, speed_boost, announcement.
- In Roblox Studio enable **Game Settings → Security → Allow HTTP Requests**. Put `GAME_API_KEY` only in the trusted server Script and Cloudflare secret store; **never commit the secret** or send it to ReplicatedStorage/LocalScript.
- Confirm website event → queued D1 record → Roblox server fetch → `ZAR_WebModeCommand` → `EventServer` changes the real gameplay. Queue success alone is insufficient proof.

### Step 4 — test with actual Studio server
Use private/test place and run at least 2 clients. Check Output and observe every event:
- 1 gun progression + 10s modifiers, 2 rising gas, 3 1HP respawn, 4 transfer Juggernaut, 5 lights/flashlights, 6 one-bullet replenishment and miss ping, 7 gravity/recoil, 8 persisted milestone, 9 past-round bounty, 10 mythic crate, 11 bounce-only damage, 12 weapon swaps, 13 disguise penalties, 14 fog, 15 kill-damage/HP tradeoff, 16 no HUD, 17 sweeping zone, 18 extraction and zero-respawn, 19 reverse progression, 20 life-steal.
- Simulate late join, death during event, exit, access-denied join, repeated/overlapping AA commands and internet/API downtime. Confirm no unintended double damage, dangling events, infinite respawns, leaked event connections, or permanent gravity/speed/lighting changes.
- Test spoofed client remote requests, malformed vectors, rapid-fire spam and remote abuse in a **local Studio environment**; all damage, timers and victory decisions remain server-side.
- Run the website's `node scripts/audit.mjs`, `node scripts/smoke.mjs` as appropriate, fix regressions, confirm Cloudflare preview check. Do not expose production customer data in previews.

### Completion criteria
Report: (a) files and Roblox Studio instances changed, (b) real project/place used, (c) all 20 event status with any missing assets/unfinished features, (d) website AA verified round trip, (e) tests passed/failed, (f) exact changes requiring user action. Only mark **INSTALLED IN GAME** after deployment to a Roblox place is independently confirmed. Do not claim published/live without publishing and playtesting. Keep a rollback copy.
