// node --test scenes/halcyon-run/sim.test.mjs
import test from "node:test";
import assert from "node:assert/strict";
import { Game, Track, pilot, laneD, KINDS, HALF_ROAD, SECTOR, V_MAX } from "./sim.js";

const DT = 1 / 60;
const run = (g, input, seconds, each) => { for (let t = 0; t < seconds && !g.over; t += DT) { g.step(typeof input === "function" ? input(g) : input, DT); each?.(g); } return g; };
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
  assert.deepEqual([a.s, a.d, a.score, a.battery], [b.s, b.d, b.score, b.battery]);
});
test("steering right raises d, and the barrier holds the bike on the road", () => {
  const g = empty(), d0 = g.d; run(g, { steer: 1, gas: true }, 0.5); assert.ok(g.d > d0 + 1);
  run(g, { steer: 1, gas: true }, 5, (x) => assert.ok(Math.abs(x.d) <= HALF_ROAD));
  assert.ok(g.drain().some((e) => e.type === "scrape"));
});
test("hitting a car crashes, costs battery, and respawns", () => {
  const g = empty(); g.v = 60; g.cars = [car({ s: 40 })]; run(g, { steer: 0, gas: true }, 2);
  assert.equal(g.crashes, 1); assert.ok(g.battery < 75);
  run(g, { gas: true }, 2); assert.equal(g.crashes, 1); assert.ok(g.v > 20);
});
test("a close pass pays combo, battery and boost; a wide pass pays nothing", () => {
  for (const [gap, hits] of [[0.6, 1], [2.5, 0]]) {
    const g = empty(); g.v = 60; g.cars = [car({ s: 40, d: g.d + KINDS.sedan.hw + 0.32 + gap })]; const boost = g.boost;
    run(g, { gas: true }, 2); assert.equal(g.nearMisses, hits); assert.equal(g.crashes, 0); assert.equal(g.boost > boost, hits === 1);
  }
});
test("traffic behind brakes for a stopped bike", () => {
  const g = empty(); g.v = 0; g.s = 100; g.cars = [car({ s: 20 })]; run(g, { brake: true }, 8); assert.equal(g.crashes, 0);
});
test("cars never drive through each other", () => {
  for (const seed of [1, 2, 3, 4]) run(new Game(seed), (g) => { g.battery = 100; return pilot(g); }, 180, (g) => {
    for (const a of g.cars) for (const b of g.cars) if (a.id < b.id && Math.abs(a.d - b.d) < 1.8)
      assert.ok(Math.abs(a.s - b.s) > KINDS[a.kind].hl + KINDS[b.kind].hl - 0.3, `seed ${seed} t=${g.time.toFixed(1)}`);
  });
});
test("every run ends: an idle rider runs out of battery", () => { assert.ok(run(new Game(1), {}, 120).over); });
test("balance: a careful rider clears at least two sectors, and nobody rides forever", () => {
  const far = [], stats = [];
  for (let seed = 1; seed <= 12; seed++) {
    const g = run(new Game(seed), pilot, 1500);
    far.push(g.s); stats.push(`${(g.s / 1000).toFixed(1)}km/${g.time.toFixed(0)}s/${g.crashes}x/${g.cellsTaken}c/${Math.round(g.score)}`); assert.ok(g.topSpeed <= V_MAX + 0.01); assert.ok(g.over, "run must end");
  }
  console.log(stats.join("  ")); far.sort((a, b) => a - b); assert.ok(far[6] > 2 * SECTOR, `median ${far[6]}`);
});
