# THE ZAR — Roblox access gate

The website admin already supports **OPEN / CLOSED / CODE** under Game Integration. This integration enforces that setting in Roblox.

## Installation
1. In Roblox Studio, enable **Game Settings → Security → Allow HTTP Requests**.
2. Place `TheZARCodeRedeem.server.lua` in **ServerScriptService** as a **Script** (replace the old redemption script).
3. Place `TheZARAccess.client.lua` in **StarterPlayer → StarterPlayerScripts** as a **LocalScript**.
4. Configure `API_BASE` in the server script to match your deployed Cloudflare Worker and set `API_KEY` to the **GAME_API_KEY** Worker secret. **Never commit a real key to GitHub or put it in client code.**
5. Publish the game and test with a separate account. DataStore persistence requires published-game API access; Studio tests may need API Services enabled.
6. In the website admin, select **Open**, **Closed**, or **Code** and save. Servers refresh the setting about every 20 seconds.

## Behavior
- **Open:** all players spawn without a code.
- **Closed:** all players are kicked; the game cannot be joined for gameplay.
- **Code:** players are held without a character until they redeem a valid code or have a previously saved account claim.
- **Remember account:** accepted code grants persistent access via Roblox DataStore. **Remember session:** access lasts for that server session only.

## Important limits
- A live server checks for changes every 20 seconds, not instantly.
- Switching Open → Code holds players without a redeemed code or saved account claim; players who already redeemed a code in this server session remain authorized.
- The script sets `Players.CharacterAutoLoads = false` and controls character spawning. Coordinate with other scripts that call `LoadCharacter()` or handle spawning.
- For game-specific rewards, implement server-side item grants separately; this script handles **entry authorization**, not item rewards.
- A code can be consumed before a Roblox DataStore save fails. In that case the player enters for this session, but permanent access might need manual recovery.
- Do not use only a LocalScript to enforce access; this uses a server-side gate.
- Cloudflare Worker requires `GAME_API_KEY` and the D1 database configured correctly.

## Website-triggered live admin events (AA)

The website's **Admin → Game Integration → LIVE ADMIN ABUSE / EVENT CONTROL** panel can queue a game event. Only a logged-in website admin can create events. The Roblox **server** polls the website every 4 seconds using `GAME_API_KEY`; regular Roblox players never receive that key.

To activate this in your published experience:

1. Put `ZARLiveEvents.server.lua` in Roblox Studio → **ServerScriptService** as a **Script**. It is separate from the access gate; do not overwrite the access gate.
2. Put `ZARLiveEvents.client.lua` in **StarterPlayer → StarterPlayerScripts** as a **LocalScript**. It shows notification banners.
3. Enable **Game Settings → Security → Allow HTTP Requests**.
4. Set `API_KEY` in the **server** Script to the same secret used as `GAME_API_KEY` on your Cloudflare Worker. Do **not** put the secret in the client script.
5. Publish the game, enter a private test server, sign into the website admin panel, then trigger a short **Disco** event to check the connection.

Available events: disco lighting, low gravity, speed boost, global announcement. Durations are limited to **5–120 seconds**. Commands are queued by the website, not pushed through browser-to-Roblox client code. Active servers normally see a command within about 4 seconds when the HTTP service is healthy; a server without this Roblox script does nothing. Changes in website code alone cannot install Roblox Studio scripts. The admin history shows the queue, not proof of execution by each Roblox server. This design sends events to all participating servers, not a particular server or player.

Event API:
- Website admin (cookie-authenticated, same-origin): `POST /api/admin/live-events`, `GET /api/admin/live-events`.
- Roblox server (Bearer `GAME_API_KEY`): `GET /api/game/events?after=<lastId>`.

Use a **separate test environment** before switching to live servers. A configured game script must be deployed in Studio for real gameplay changes.
