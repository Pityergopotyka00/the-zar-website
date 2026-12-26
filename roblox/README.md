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
