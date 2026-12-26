import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
const source = readFileSync(new URL("../src/index.js", import.meta.url), "utf8");
const worker = (await import("data:text/javascript," + encodeURIComponent(source))).default;

const state = { registrations: new Set(), tableReady: false };
const DB = {
  prepare(sql) {
    let args = [];
    return {
      bind(...values) { args = values; return this; },
      async run() {
        if (sql.includes("CREATE TABLE IF NOT EXISTS registrations")) state.tableReady = true;
        if (sql.includes("INSERT INTO registrations")) {
          if (!state.tableReady) throw new Error("Missing registrations table");
          state.registrations.add(args[0]);
        }
        return { meta: { changes: 1 } };
      },
      async first() {
        if (sql.includes("FROM zar_game_settings")) return {place_id:"123", universe_id:"", access_mode:"code",remember_mode:"account"};
        if (sql.includes("COUNT(*)") && sql.includes("registrations")) return {count: state.registrations.size};
        return null;
      },
      async all() { return {results: []}; }
    };
  }
};
const env = { DB, GAME_API_KEY:"test-only-key", SESSION_SECRET:"test-only-session", ADMIN_PASSWORD:"test-only-password",
  ASSETS:{ fetch: async () => new Response("asset") } };
const req = (path, method = "GET", payload, headers = {}) => new Request("https://the-zar-website.pityergopotyka.workers.dev"+path,{
  method, headers: payload ? {"content-type":"application/json", ...headers}:headers,
  body: payload && JSON.stringify(payload)
});
let r = await worker.fetch(req("/api/register","POST",{email:"Test@Example.com",consent:true}),env);
assert.equal(r.status,200);
assert.equal(state.tableReady,true);
assert.equal(state.registrations.has("test@example.com"),true);
r = await worker.fetch(req("/api/register","POST",{email:"test@example.com",consent:true}),env);
assert.equal(r.status,200);
assert.equal(state.registrations.size,1);
r = await worker.fetch(req("/api/game/config"),env);
assert.equal(r.status,401);
r = await worker.fetch(req("/api/game/config","GET",undefined,{Authorization:"Bearer test-only-key"}),env);
assert.equal(r.status,200);
assert.equal((await r.json()).access_mode,"code");
r = await worker.fetch(req("/api/admin/me"),env);
assert.equal(r.status,401);
console.log("Worker registration and authorization smoke test passed");
