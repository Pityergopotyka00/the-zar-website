// THE ZAR source-level checks. Run: node scripts/audit.mjs
import { readFileSync } from 'node:fs';
import { Script } from 'node:vm';
import assert from 'node:assert/strict';

const read = path => readFileSync(new URL('../' + path, import.meta.url), 'utf8');
const admin = read('public/admin.html');
const home = read('public/index.html');
const arena = read('public/pixel-arena.html');
const worker = read('src/index.js');
const server = read('roblox/TheZARCodeRedeem.server.lua');
const client = read('roblox/TheZARAccess.client.lua');

for (const [name, html] of [['admin', admin], ['homepage', home], ['pixel arena', arena]]) {
  const scripts = [...html.matchAll(/<script(?:\s[^>]*)?>([\s\S]*?)<\/script>/g)];
  assert(scripts.length > 0, name + ' must contain inline JavaScript');
  scripts.forEach(([, source], i) => new Script(source, { filename: name + '-inline-' + i + '.js' }));
}
for (const id of ['dashboard', 'codes', 'orders', 'giveaways', 'game', 'launch', 'registrations']) {
  assert(admin.includes('id="view-' + id + '"'), 'Missing admin section: ' + id);
  assert(admin.includes('data-view="' + id + '"'), 'Missing navigation: ' + id);
}
for (const mode of ['open', 'closed', 'code']) {
  assert(worker.includes('"' + mode + '"'), 'Missing access mode in worker: ' + mode);
}
assert(worker.includes('CREATE TABLE IF NOT EXISTS registrations'), 'Registration table must be initialized');
assert(server.includes('/api/game/config') && server.includes('/api/game/redeem'), 'Roblox server must call access API');
assert(client.includes('ZAR_Access'), 'Client access screen must use server remote');
assert(admin.includes('adminDensityToggle') && admin.includes('adminNavSearch'), 'Simplified admin controls missing');
assert(home.includes('href="/pixel-arena.html"'), 'Homepage must link to the pixel arena');
for (const id of ['arena', 'overlay', 'startButton', 'score', 'wave', 'health', 'best', 'pauseButton']) {
  assert(arena.includes('id="' + id + '"'), 'Missing pixel arena UI element: ' + id);
}
console.log('THE ZAR static audit passed: inline JS syntax, arena UI/navigation, admin sections, registration schema, access gate.');
