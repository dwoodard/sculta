// Halcyon Night Run rules. No rendering, no DOM, no wall clock: step(input, dt) advances the game and queues events.
// Road coordinates: s = metres along the centreline, d = metres right of it. World is Y-up; heading 0 drives along +X.
export const LANE_W = 3.6, LANES = 4, HALF_ROAD = 8.3, SECTOR = 2000, V_MAX = 72, V_BOOST = 92;
export const BIKE = { hw: 0.32, hl: 1.25 };
export const KINDS = { sedan: { hw: 0.93, hl: 2.25 }, van: { hw: 1.0, hl: 2.6 }, truck: { hw: 1.25, hl: 5.5 } };
export const laneD = (lane) => (lane - (LANES - 1) / 2) * LANE_W;
const LANE_V = [31, 28, 25, 22];   // fast lane on the left
const VIEW = 420, BEHIND = 70, G = 9.81;
const clamp = (x, a, b) => Math.min(b, Math.max(a, x));
const near = (x, to, step) => x + clamp(to - x, -step, step);

export function rng(seed) {   // mulberry32
  let a = seed >>> 0;
  return () => { a = (a + 0x6d2b79f5) | 0; let t = Math.imul(a ^ (a >>> 15), 1 | a); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
}

// Endless centreline. Heading is a bounded sum of sines, so the road can never curl back over itself.
export class Track {
  constructor(seed) {
    const r = rng(seed); this.p = [0, 1, 2].map(() => r() * 6.28); this.DS = 4;
    this.xs = [0]; this.zs = [0];
  }
  heading(s) {
    const t = clamp(s / 700, 0, 1), w = t * t * (3 - 2 * t);   // straight at the start line
    return w * (0.6 * Math.sin(s / 300 + this.p[0]) + 0.28 * Math.sin(s / 140 + this.p[1]));
  }
  curve(s) { return this.heading(s - 0.5) - this.heading(s + 0.5); }   // 1/m, + bends right
  height(s) { const w = clamp(s / 500, 0, 1); return w * (5 * Math.sin(s / 170 + this.p[2]) + 3 * Math.sin(s / 95)); }
  at(s, d = 0) {
    const DS = this.DS, i = Math.max(0, Math.floor(s / DS));
    while (this.xs.length < i + 2) {
      const n = this.xs.length - 1, h = this.heading((n + 0.5) * DS);
      this.xs.push(this.xs[n] + Math.cos(h) * DS); this.zs.push(this.zs[n] - Math.sin(h) * DS);
    }
    const u = s / DS - i, h = this.heading(s);   // u < 0 extrapolates behind the start line
    return {
      x: this.xs[i] + (this.xs[i + 1] - this.xs[i]) * u + Math.sin(h) * d,
      z: this.zs[i] + (this.zs[i + 1] - this.zs[i]) * u + Math.cos(h) * d,
      y: this.height(s), h, slope: (this.height(s + 1) - this.height(s - 1)) / 2,
    };
  }
}

export class Game {
  constructor(seed = 1) {
    this.track = new Track(seed); this.rand = rng(seed ^ 0x9e3779b9);
    Object.assign(this, {
      time: 0, s: 0, d: laneD(1), v: 24, vd: 0, lean: 0, accel: 0, steer: 0,
      battery: 100, boost: 30, boosting: false, score: 0, combo: 1, comboT: 0, sector: 1,
      nearMisses: 0, cellsTaken: 0, crashes: 0, topSpeed: 0, bestCombo: 1,
      crashT: 0, safeT: 2, scrapeT: 0, over: false, cars: [], cells: [], events: [], nextCell: 220, nextId: 1,
    });
    this.spawn();
  }
  emit(type, data = {}) { this.events.push({ type, ...data }); }
  drain() { const e = this.events; this.events = []; return e; }

  spawn() {
    const r = this.rand, hard = Math.min(1, (this.sector - 1) / 6);
    for (let lane = 0; lane < LANES; lane++) {
      let front = this.s + 60;
      for (const c of this.cars) if (c.lane === lane) front = Math.max(front, c.s);
      for (;;) {
        const s = front + (55 - 17 * hard) + r() * (130 - 60 * hard);
        if (s > this.s + VIEW) break;
        const roll = r(), kind = roll < 0.6 ? "sedan" : roll < 0.83 || lane === 0 ? "van" : "truck";
        this.cars.push({ id: this.nextId++, kind, lane, s, d: laneD(lane), v: LANE_V[lane], tint: r(), ahead: true, blink: 0, turnT: 0, to: lane });
        front = s;
      }
    }
    while (this.nextCell < this.s + VIEW) {
      this.cells.push({ id: this.nextId++, s: this.nextCell, d: laneD(Math.floor(r() * LANES)) });
      this.nextCell += 170 + r() * 130;
    }
  }

  addCombo() { this.combo = Math.min(8, this.combo + 1); this.comboT = 5; this.bestCombo = Math.max(this.bestCombo, this.combo); }
  dropCombo() { if (this.combo > 1) this.emit("comboLost"); this.combo = 1; this.comboT = 0; }

  // input: { steer -1..1 (+ right), gas, brake, boost }
  step(input, dt) {
    if (this.over) return;
    this.time += dt;
    const power = this.battery > 0 && this.crashT <= 0;
    this.safeT = Math.max(0, this.safeT - dt); this.scrapeT = Math.max(0, this.scrapeT - dt);

    // speed
    const v0 = this.v;
    const wasBoosting = this.boosting;
    this.boosting = !!(power && input.boost && !input.brake && this.boost > (wasBoosting ? 0 : 10));
    if (this.boosting && !wasBoosting) this.emit("boost");
    if (this.crashT > 0) {
      this.v = Math.max(0, this.v - 60 * dt); this.crashT -= dt;
      if (this.crashT <= 0) this.respawn();
    } else if (input.brake) this.v = Math.max(0, this.v - 26 * dt);
    else if (this.boosting) { this.v = Math.min(V_BOOST, this.v + 26 * dt); this.boost = Math.max(0, this.boost - 26 * dt); }
    else if (this.v > V_MAX) this.v = Math.max(V_MAX, this.v - 9 * dt);
    else if (power && input.gas) this.v = Math.min(V_MAX, this.v + 17 * (1 - 0.8 * this.v / V_MAX) * dt);
    else this.v = Math.max(0, this.v - (1.5 + 0.002 * this.v * this.v) * dt);
    this.accel = (this.v - v0) / dt; this.topSpeed = Math.max(this.topSpeed, this.v);

    // steering: a lateral speed target, plus the push toward the outside of the bend that the player has to hold against
    const k = this.track.curve(this.s), steer = this.crashT > 0 ? 0 : clamp(input.steer || 0, -1, 1);
    this.steer = near(this.steer, steer, 6 * dt);
    const grip = (5 + 0.12 * this.v) * Math.min(1, this.v / 12), push = 0.28 * this.v * this.v * k;
    this.vd += (this.steer * grip - push - this.vd) * Math.min(1, 7 * dt);
    this.d += this.vd * dt;
    const lean = clamp(Math.atan(this.v * this.v * k / (1.7 * G)) + this.steer * 0.55 * Math.min(1, this.v / 15), -0.95, 0.95);
    this.lean += (lean - this.lean) * Math.min(1, 7 * dt);
    if (Math.abs(this.d) > HALF_ROAD) {
      const side = Math.sign(this.d); this.d = side * HALF_ROAD; this.vd = -side * 1.5;
      this.v *= Math.exp(-1.6 * dt);
      if (this.scrapeT <= 0 && this.v > 8) { this.v *= 0.9; this.scrapeT = 0.35; this.battery -= 2; this.dropCombo(); this.emit("scrape", { side }); }
    }
    const ds = this.v * dt / (1 - this.d * k); this.s += ds;

    // battery, combo, score
    if (this.crashT <= 0) this.battery -= (1.5 + 2.3 * (Math.min(this.v, V_MAX) / V_MAX) ** 2) * (1 + 0.07 * (this.sector - 1)) * dt;
    this.battery = clamp(this.battery, 0, 100);
    if (this.comboT > 0 && (this.comboT -= dt) <= 0) this.dropCombo();
    this.score += ds * this.combo * (this.boosting ? 2 : 1);

    this.traffic(dt);
    for (const c of this.cells) if (!c.taken && Math.abs(c.s - this.s) < 2 && Math.abs(c.d - this.d) < 1.3 && this.crashT <= 0) {
      c.taken = true; this.cellsTaken++; this.battery = Math.min(100, this.battery + 16); this.score += 50 * this.combo; this.emit("cell", { s: c.s, d: c.d });
    }
    if (this.s >= this.sector * SECTOR) {
      this.sector++; this.battery = Math.min(100, this.battery + 25); this.score += 500 * this.combo; this.emit("sector", { sector: this.sector });
    }
    this.cars = this.cars.filter((c) => c.s > this.s - BEHIND); this.cells = this.cells.filter((c) => !c.taken && c.s > this.s - 20);
    this.spawn();
    if (this.battery <= 0 && this.v < 3 && this.crashT <= 0) { this.over = true; this.emit("over"); }
  }

  traffic(dt) {
    const lanes = Array.from({ length: LANES }, () => []);
    for (const c of this.cars) { lanes[c.lane].push(c); if (c.to !== c.lane) lanes[c.to].push(c); }
    for (const l of lanes) l.sort((a, b) => a.s - b.s);
    for (const c of this.cars) {
      // follow whoever is in front, including the player, so nobody rear-ends a slow or parked bike
      let want = LANE_V[c.to];
      for (const lane of c.to === c.lane ? [c.lane] : [c.lane, c.to]) {
        const lead = lanes[lane][lanes[lane].indexOf(c) + 1];
        if (lead) { const gap = lead.s - c.s - KINDS[lead.kind].hl - KINDS[c.kind].hl; if (gap < 6 + c.v * 0.6) want = Math.min(want, gap < 5 ? lead.v * 0.8 : lead.v); }
      }
      const pg = this.s - c.s - KINDS[c.kind].hl - BIKE.hl;
      if (pg > -1 && pg < 8 + c.v * 1.2 && Math.abs(this.d - c.d) < 2) want = Math.min(want, pg < 6 ? 0 : this.v);
      c.v = near(c.v, want, (want < c.v ? 22 : 5) * dt); c.s += c.v * dt;

      // lane changes from sector 2 on: indicate for 1.2 s, then move over
      if (c.to === c.lane && !c.blink && this.sector >= 2 && c.kind !== "truck" && c.s > this.s + 90 && this.rand() < 0.02 * Math.min(4, this.sector) * dt) {
        const to = c.lane + (this.rand() < 0.5 ? -1 : 1);
        if (to >= 0 && to < LANES && lanes[to].every((o) => Math.abs(o.s - c.s) > 26)) { c.blink = to - c.lane; c.turnT = 1.2; }
      }
      if (c.blink && c.to === c.lane && (c.turnT -= dt) <= 0) {
        const to = c.lane + c.blink;
        if (lanes[to].every((o) => Math.abs(o.s - c.s) > 18)) { c.to = to; lanes[to].push(c); lanes[to].sort((a, b) => a.s - b.s); } else c.blink = 0;
      }
      if (c.to !== c.lane) { c.d = near(c.d, laneD(c.to), 2.4 * dt); if (c.d === laneD(c.to)) { c.lane = c.to; c.blink = 0; } }

      const size = KINDS[c.kind], along = Math.abs(c.s - this.s) - size.hl - BIKE.hl, across = Math.abs(c.d - this.d) - size.hw - BIKE.hw;
      if (this.crashT <= 0 && this.safeT <= 0 && along < 0 && across < 0) { this.crash(c); continue; }
      const ahead = c.s > this.s;
      if (c.ahead && !ahead && this.crashT <= 0 && across < 1.0 && this.v - c.v > 8) {
        this.nearMisses++; this.addCombo(); this.score += 100 * this.combo;
        this.battery = Math.min(100, this.battery + 2); this.boost = Math.min(100, this.boost + 14);
        this.emit("near", { side: Math.sign(c.d - this.d), gap: across, points: 100 * this.combo });
      }
      c.ahead = ahead;
    }
  }

  crash(car) {
    this.crashes++; this.crashT = 1.5; this.battery = Math.max(0, this.battery - 25); this.boosting = false;
    this.v = Math.min(this.v, Math.max(8, car.v * 0.9)); this.vd = 0; this.dropCombo(); this.emit("crash", { s: this.s, d: this.d });
  }
  respawn() {
    if (this.battery <= 0) return;
    this.cars = this.cars.filter((c) => Math.abs(c.s - this.s) > 45);
    this.v = 24; this.safeT = 2.5; this.crashT = 0; this.lean = 0; this.d = clamp(this.d, -6, 6); this.emit("respawn");
  }
}

// Autopilot for the title screen and for balance tests: picks the line with the best mix of free road and energy cells.
export function pilot(g) {
  let best = -1e9, goal = g.d;
  for (let d = -7; d <= 7; d += 0.5) {
    let score = -Math.abs(d - g.d) * 1.5;
    for (const c of g.cars) {
      const gap = c.s - g.s; if (gap < -4 || gap > 170) continue;
      const w = KINDS[c.kind].hw + BIKE.hw + 0.45, lo = Math.min(c.d, laneD(c.lane + c.blink)) - w, hi = Math.max(c.d, laneD(c.lane + c.blink)) + w;
      const t = Math.max(0, gap - 8) / Math.max(1, g.v - c.v);
      if (d > lo && d < hi) score -= 400 / (0.4 + t);
      else if (gap < 14 && ((c.d > g.d && d > hi) || (c.d < g.d && d < lo))) score -= 500;   // the car is in the way of getting there
    }
    for (const c of g.cells) { const gap = c.s - g.s; if (gap > 0 && gap < 160 && Math.abs(c.d - d) < 0.9) score += 300; }
    if (score > best) { best = score; goal = d; }
  }
  const push = 0.28 * g.v * g.v * g.track.curve(g.s), grip = 5 + 0.12 * g.v;
  const blocked = g.cars.some((c) => c.s > g.s && c.s - g.s < (g.v - c.v) * 1.1 + 8 && Math.abs(c.d - g.d) < KINDS[c.kind].hw + 0.6);
  return { steer: clamp(((goal - g.d) * 3 + push) / grip, -1, 1), gas: !blocked, brake: blocked, boost: false };
}
