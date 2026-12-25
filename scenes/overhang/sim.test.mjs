// npm test
import test from "node:test";
import assert from "node:assert/strict";
import WebSocket from "ws";
import { newGame, step, clone, target, anchorOf, hookLive, frontX, roundOver, ranking, awards, makePilot, TUNE, DT, HH, IDLE, BREAK_AFTER, REGROW } from "./sim.js";
import { COURSES } from "./courses.js";
import { Predictor, cleanInput } from "./net.js";
import { serve } from "./server.mjs";

const start = (course = 0, ids = ["a"]) => { const g = newGame(course, ids); g.tick = 0; return g; };
const run = (g, inputs, n, each) => { for (let i = 0; i < n; i++) { step(g, typeof inputs === "function" ? inputs(g) : inputs); each?.(g); } return g; };
const air = (g, i, x, y, more = {}) => Object.assign(g.players[i], { x, y, vx: 0, vy: 0, ground: false, ...more });
const at = (g, i, h) => { const p = g.players[i], a = anchorOf(g, h); return Math.atan2(a.y - p.y, a.x - p.x); };

test("nobody moves during the countdown, then running works and there is no jump", () => {
  const g = newGame(0, ["a"]), p = g.players[0]; run(g, { a: { ...IDLE, mx: 1, my: 1 } }, Math.round(TUNE.countdown / DT)); assert.equal(p.x, 0);
  run(g, { a: { ...IDLE, mx: 1, my: 1 } }, 40); assert.ok(p.x > 3); assert.ok(Math.abs(p.y - HH) < 1e-6);
});
test("the same inputs replay identically", () => {
  const go = () => { const pilot = makePilot(); return run(start(1), (g) => ({ a: pilot(g, "a") }), 900); }; assert.deepEqual(go(), go());
});
test("the rope never stretches past its length", () => {
  const g = start(), p = g.players[0]; air(g, 0, 28, 6); const aim = at(g, 0, { h: 1 }); let latched = 0;
  run(g, { a: { mx: 1, my: 0, aim, hook: true } }, 240, () => { if (p.hook && p.fly <= 0) { latched++; const a = anchorOf(g, p.hook); assert.ok(Math.hypot(p.x - a.x, p.y - a.y) < p.rope + 0.02); } });
  assert.ok(latched > 200);
});
test("letting go keeps the speed of the swing", () => {
  const g = start(), p = g.players[0]; air(g, 0, 28, 6); const on = { mx: 1, my: 0, aim: at(g, 0, { h: 1 }), hook: true };
  run(g, { a: on }, 300, () => {}); while (!(p.vy > 2 && p.vx > 4)) step(g, { a: on });
  const v = Math.hypot(p.vx, p.vy); step(g, { a: IDLE }); assert.equal(p.hook, null); assert.ok(Math.hypot(p.vx, p.vy) > v * 0.97);
});
test("falling returns you to the last lantern reached", () => {
  const g = start(), p = g.players[0]; air(g, 0, 57, 1 + HH, { ground: true }); step(g, { a: IDLE }); assert.equal(p.cp, 1);
  air(g, 0, 80, -13); run(g, { a: IDLE }, 90 + TUNE.respawn / DT); assert.equal(p.falls, 1); assert.ok(Math.abs(p.x - 57) < 0.1);
});
test("the collapse catches a player who waits, moves them ahead of it, and stops before the last lantern", () => {
  const g = start(), p = g.players[0]; run(g, { a: IDLE }, 40 / DT); assert.ok(p.falls >= 1); assert.ok(p.x > frontX(g));
  g.tick = 1e6; assert.ok(frontX(g) < COURSES[0].checkpoints.at(-1).x);
});
test("fragile rings drop after a grab and grow back", () => {
  const g = start(2); g.broken[0] = 0; const live = (s) => { g.tick = Math.round(s / DT); return hookLive(g, 0); };
  assert.ok(live(BREAK_AFTER - 0.1)); assert.ok(!live(BREAK_AFTER + 0.1)); assert.ok(live(BREAK_AFTER + REGROW + 0.1));
});
const pair = () => { const g = start(0, ["a", "b"]); air(g, 0, 40, 4); air(g, 1, 40, 0); const h = { h: 2 }; run(g, { a: { mx: 0, my: 0, aim: at(g, 0, h), hook: true } }, 12); g.players[1].x = g.players[0].x; g.players[1].y = g.players[0].y - 4; g.players[1].vy = 0; return g; };
test("you can swing from a friend, and it ends after a moment", () => {
  const g = pair(), [a, b] = g.players, hold = { mx: 0, my: 0, aim: a.aim, hook: true }, up = { mx: 0, my: 0, aim: Math.PI / 2, pal: true };
  run(g, { a: hold, b: up }, 20); assert.deepEqual(b.hook, { p: "a" }); assert.ok(b.y > -8 && a.hook);
  let ticks = 20; while (b.hook?.p && ticks < 600) { step(g, { a: hold, b: up }); ticks++; } assert.ok(Math.abs(ticks * DT - TUNE.holdMax) < 0.5); assert.ok(a.immune > 0);
});
test("the ring wins on the main button even when a friend is in the way", () => {
  const g = pair(); assert.deepEqual(target(g, g.players[1], Math.PI / 2), { h: 2 }); assert.deepEqual(target(g, g.players[1], Math.PI / 2, true), { p: "a" });
});
test("a friend can shake loose", () => {
  const g = pair(), [a, b] = g.players, up = { mx: 0, my: 0, aim: Math.PI / 2, pal: true }; let n = 0;
  run(g, { a: { mx: 0, my: 0, aim: a.aim, hook: true }, b: up }, 10); assert.ok(b.hook);
  while (b.hook?.p && n < 60) { step(g, { a: { mx: Math.floor(n / 5) % 2 ? 1 : -1, my: 0, aim: a.aim, hook: true }, b: up }); n++; } assert.ok(n < 40); assert.equal(target(g, b, Math.PI / 2)?.p, undefined);
});
test("places decide the points, and unfinished players get one", () => {
  const g = start(0, ["a", "b", "c"]); g.players[0].done = 500; g.players[1].done = 400; g.players[2].x = 30; g.firstDone = 400;
  assert.deepEqual(ranking(g).map((p) => p.id), ["b", "a", "c"]); assert.deepEqual(awards(g), { b: 10, a: 7, c: 1 });
  g.tick = 401; assert.ok(!roundOver(g)); g.tick = 400 + TUNE.lastCall / DT + 1; assert.ok(roundOver(g));
});
for (const [i, c] of COURSES.entries()) test(`${c.name} can be finished`, () => {
  const g = start(i), pilot = makePilot(), p = g.players[0]; while (p.done === null && g.tick < 60 / DT) step(g, { a: pilot(g, "a") });
  assert.ok(p.done !== null, `stuck at ${p.x}`); assert.ok(p.falls <= 2);
});
test("a pilot can be used for one round after another", () => {
  const pilot = makePilot(); for (const i of [0, 1]) { const g = start(i); run(g, () => ({ a: pilot(g, "a") }), 600); assert.ok(g.players[0].x > 60); }
});
test("bad input from the wire is made safe", () => {
  assert.deepEqual(cleanInput({ mx: 99, my: "x", aim: Infinity, hook: 1 }), { mx: 1, my: 0, aim: 0, hook: false, pal: false }); assert.deepEqual(cleanInput(null), IDLE);
});
test("prediction matches the server when nothing unexpected happens", () => {
  const real = start(), me = new Predictor("a"), pilot = makePilot(); me.receive({ g: clone(real), ack: 0, inputs: {} }); const wire = []; let worst = 0;
  for (let i = 0; i < 900; i++) {
    wire.push(me.local(pilot(me.game, "a")));
    if (i >= 6) step(real, { a: wire[i - 6].i });
    if (i >= 6 && i % 3 === 0) { const b = { ...me.game.players[0] }; me.receive({ g: clone(real), ack: wire[i - 6].s, inputs: {} }); worst = Math.max(worst, Math.hypot(b.x - me.game.players[0].x, b.y - me.game.players[0].y)); }
  }
  assert.ok(real.players[0].x > 80); assert.ok(worst < 0.01, `worst correction ${worst}`);
});

const client = (port, room, name, token) => new Promise((ok) => {
  const ws = new WebSocket(`ws://127.0.0.1:${port}/ws`), c = { ws, log: [], wait: async (t, ms = 3000) => { for (let i = 0; i < ms / 10; i++) { const m = c.log.findLast((m) => m.t === t); if (m) return m; await new Promise((r) => setTimeout(r, 10)); } throw new Error("no " + t); } };
  ws.on("message", (m) => { m = JSON.parse(m); c.log.push(m); if (m.t === "hello") { c.id = m.id; c.token = m.token; ok(c); } }); ws.on("open", () => ws.send(JSON.stringify({ t: "join", room, name, token })));
});
test("two players share a room, play, and one can drop out and return", async () => {
  const s = await serve({ port: 0 });
  try {
    const a = await client(s.port, "ABCD", "Ann"), b = await client(s.port, "ABCD", "Bo<b>"), room = s.rooms.get("ABCD");
    assert.deepEqual(room.seats.map((p) => p.name), ["Ann", "Bob"]);
    b.ws.send(JSON.stringify({ t: "start" })); await new Promise((r) => setTimeout(r, 60)); assert.equal(room.phase, "lobby");   // only the host starts
    a.ws.send(JSON.stringify({ t: "start" })); const st = await b.wait("s"); assert.equal(st.g.players.length, 2);
    room.game.tick = 0; for (let i = 1; i <= 25; i++) b.ws.send(JSON.stringify({ t: "i", s: i, i: { mx: 1, my: 0, aim: 1, hook: false } })); b.ws.send("junk{");
    await new Promise((r) => setTimeout(r, 600)); assert.ok(room.game.players[1].x > 1); assert.ok(Math.abs(room.game.players[0].x) < 0.01);
    b.ws.close(); await new Promise((r) => setTimeout(r, 60)); const again = await client(s.port, "ABCD", "Bo", b.token); assert.equal(again.id, b.id); assert.equal(room.seats.length, 2);
    for (const p of room.game.players) p.done = 100; const res = await a.wait("results"); assert.equal(res.rows.length, 2);
  } finally { s.close(); }
});
