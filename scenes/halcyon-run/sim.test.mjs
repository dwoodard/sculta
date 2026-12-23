// node --test scenes/halcyon-run/sim.test.mjs
import test from "node:test";
import assert from "node:assert/strict";
import { Game, Track, pilot, laneD, KINDS, HALF_ROAD, V_MAX } from "./sim.js";

const DT = 1 / 60;
const run = (g, input, seconds, each) => { for (let t = 0; t < seconds; t += DT) { g.step(typeof input === "function" ? input(g) : input, DT); each?.(g); } return g; };
const empty = (seed = 1) => { const g = new Game(seed); g.spawn = () => {}; g.cars = []; g.cells = []; g.safeT = 0; return g; };
const car = (o) => ({ id: 1, kind: "sedan", lane: 1, to: 1, d: laneD(1), v: 28, ahead: true, blink: 0, turnT: 0, tint: 0, ...o });

test("track is continuous and never bends tighter than 200 m", () => {
  for (const seed of [1, 2, 3]) {
    const t = new Track(seed); let p = t.at(0);
    for (let s = 1; s < 20000; s++) {
      const q = t.at(s); assert.ok(Math.abs(Math.hypot(q.x - p.x, q.z - p.z) - 1) < 0.02); p = q;
      assert.ok(Math.abs(t.curve(s)) < 1 / 200);
    }
  }
});
test("the centreline agrees with the sign of curve: + bends right", () => {
  const t = new Track(1); let s = 1000; while (t.curve(s) < 0.002) s++;
  const a = t.at(s), b = t.at(s + 20);
  assert.ok((b.x - a.x) * Math.sin(a.h) + (b.z - a.z) * Math.cos(a.h) > 0);
});
test("same seed and input replay identically", () => {
  const a = run(new Game(5), pilot, 40), b = run(new Game(5), pilot, 40);
  assert.deepEqual([a.s, a.d, a.score, a.boost], [b.s, b.d, b.score, b.boost]);
});
test("steering right raises d, and the barrier holds the bike on the road", () => {
  const g = empty(), d0 = g.d; run(g, { steer: 1, gas: true }, 0.5); assert.ok(g.d > d0 + 1);
  run(g, { steer: 1, gas: true }, 5, (x) => assert.ok(Math.abs(x.d) <= HALF_ROAD));
  assert.ok(g.drain().some((e) => e.type === "scrape"));
});
test("hitting a car crashes, resets the combo, and respawns", () => {
  const g = empty(); g.v = 60; g.combo = 4; g.comboT = 5; g.cars = [car({ s: 40 })]; run(g, { steer: 0, gas: true }, 2);
  assert.equal(g.crashes, 1); assert.equal(g.combo, 1);
  run(g, { gas: true }, 2); assert.equal(g.crashes, 1); assert.ok(g.v > 20);
});
test("a close pass pays combo and boost; a wide pass pays nothing", () => {
  for (const [gap, hits] of [[0.6, 1], [2.5, 0]]) {
    const g = empty(); g.v = 60; g.cars = [car({ s: 40, d: g.d + KINDS.sedan.hw + 0.32 + gap })]; const boost = g.boost;
    run(g, { gas: true }, 2); assert.equal(g.nearMisses, hits); assert.equal(g.crashes, 0); assert.equal(g.boost > boost, hits === 1);
  }
});
test("traffic behind brakes for a stopped bike", () => {
  const g = empty(); g.v = 0; g.s = 100; g.cars = [car({ s: 20 })]; run(g, { brake: true }, 8); assert.equal(g.crashes, 0);
});
test("cars never drive through each other", () => {
  for (const seed of [1, 2, 3, 4]) run(new Game(seed), pilot, 180, (g) => {
    for (const a of g.cars) for (const b of g.cars) if (a.id < b.id && Math.abs(a.d - b.d) < 1.8)
      assert.ok(Math.abs(a.s - b.s) > KINDS[a.kind].hl + KINDS[b.kind].hl - 0.3, `seed ${seed} t=${g.time.toFixed(1)}`);
  });
});
test("the ride never ends: a parked bike can always ride off again", () => {
  const g = run(new Game(1), {}, 120); assert.ok(g.v < 1); const s = g.s; run(g, { gas: true }, 5); assert.ok(g.s > s + 50);
});
test("cells charge boost", () => {
  const g = empty(); g.boost = 0; g.cells = [{ id: 1, s: 30, d: g.d }]; run(g, { gas: true }, 2); assert.equal(g.cellsTaken, 1); assert.equal(g.boost, 20);
});
test("a ten minute ride stays sane", () => {
  for (const seed of [1, 2, 3]) { const g = run(new Game(seed), pilot, 600); assert.ok(g.s > 20000 && Number.isFinite(g.score)); assert.ok(g.topSpeed <= V_MAX + 0.01); assert.ok(g.cars.length < 60); }
});
test("traffic leaves open lanes: gaps vary instead of settling on the minimum", () => {
  let looks = 0, open = 0, cars = 0;
  for (let seed = 1; seed <= 6; seed++) { let i = 0; run(new Game(seed), pilot, 28, (g) => {
    if (++i < 600 || i % 30) return; const near = g.cars.filter((c) => c.s > g.s && c.s < g.s + 150); looks++; cars += near.length; open += 4 - new Set(near.map((c) => c.lane)).size;
  }); }
  assert.ok(open / looks > 0.5, `open lanes ${open / looks}`); assert.ok(cars / looks > 2 && cars / looks < 7, `cars ${cars / looks}`);
});
