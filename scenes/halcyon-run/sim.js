// Halcyon Night Run rules. No rendering, no DOM, no wall clock: step(input, dt) advances the game and queues events.
// Road coordinates: s = metres along the centreline, d = metres right of it. World is Y-up; heading 0 drives along +X.
export const LANE_W = 3.6, LANES = 4, HALF_ROAD = 8.3, SECTOR = 2000, V_MAX = 72, V_BOOST = 92;
export const BIKE = { hw: 0.32, hl: 1.25 };
export const KINDS = { sedan: { hw: 0.93, hl: 2.25 }, van: { hw: 1.0, hl: 2.6 }, truck: { hw: 1.25, hl: 5.5 }, ramp: { hw: 1.25, hl: 5.5 } };
const ROOF = { sedan: 1.36, van: 2.14, truck: 3.5, ramp: 2.4 };
// ramp truck deck: rises from z0 at the tail (x0) to z1 at the lip (x1), measured from the truck centre
export const RAMP = { x0: -5.5, x1: 2.6, z0: 0.15, z1: 2.4 };
export const AIR_G = 10, SPIN_RATE = 7.4, FLIP_RATE = 7;   // m/s^2, rad/s, rad/s
const TAU = Math.PI * 2;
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
      boost: 30, boosting: false, score: 0, combo: 1, comboT: 0, sector: 1,
      nearMisses: 0, cellsTaken: 0, crashes: 0, topSpeed: 0, bestCombo: 1,
      crashT: 0, safeT: 2, scrapeT: 0, cars: [], cells: [], events: [], nextCell: 220, nextId: 1, gaps: [],
      air: false, z: 0, vz: 0, charge: 0, spin: 0, flip: 0, grabs: {}, grab: null, armed: {}, ramp: null, wheelie: 0, nextRamp: 160, lastRun: "", landings: 0, bestTrick: 0,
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
        // roll each gap once and keep it until it is used: re-rolling every step would always settle on the shortest gap
        const s = front + (this.gaps[lane] ??= (60 - 15 * hard) + r() * (210 - 60 * hard));
        if (s > this.s + VIEW) break;
        this.gaps[lane] = undefined;
        const roll = r(), isRamp = s > this.nextRamp, kind = isRamp ? "ramp" : roll < 0.6 ? "sedan" : roll < 0.83 || lane === 0 ? "van" : "truck";
        if (isRamp) this.nextRamp = s + 260 + r() * 260;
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

  // ---- stunts. In the air the steering and throttle keys turn into spin and flip; a key only counts once it has been
  // let go since take-off, so holding the throttle over a ramp does not throw a front flip.
  launch(vz, ramp) {
    Object.assign(this, { air: true, vz, spin: 0, flip: 0, grabs: {}, grab: null, armed: {}, ramp: null, charge: 0, wheelie: 0 }); this.emit("launch", { ramp });
  }
  tricks() {   // names and points of what has been completed in this jump
    const out = [], turns = (a) => Math.floor((Math.abs(a) + 0.35) / TAU), n = turns(this.spin), f = turns(this.flip);
    if (n) out.push([`${n * 360}`, 200 * n * n]);
    if (f) out.push([(f > 1 ? ["", "", "Double ", "Triple "][Math.min(f, 3)] : "") + (this.flip > 0 ? "Backflip" : "Frontflip"), 300 * f * f]);
    for (const [name, t] of Object.entries(this.grabs)) if (t > 0.25) out.push([name, Math.round((100 + 250 * t) / 10) * 10]);
    return out;
  }
  fly(input, dt) {
    const keys = { left: input.steer < 0, right: input.steer > 0, gas: input.gas, brake: input.brake }, on = {};
    for (const k in keys) { if (!keys[k]) this.armed[k] = true; on[k] = keys[k] && this.armed[k]; }
    // hold to rotate; let go and the bike settles: past a third of a turn it finishes the turn, otherwise it comes back
    const turn = (a, dir, rate) => {
      if (dir) return a + dir * rate * dt;
      const whole = Math.trunc(a / TAU), part = a / TAU - whole, goal = (whole + (Math.abs(part) > 1 / 3 ? Math.sign(part) : 0)) * TAU;
      return near(a, goal, rate * 0.9 * dt);
    };
    this.spin = turn(this.spin, (on.right ? 1 : 0) - (on.left ? 1 : 0), SPIN_RATE);
    this.flip = turn(this.flip, (on.brake ? 1 : 0) - (on.gas ? 1 : 0), FLIP_RATE);
    this.grab = input.superman ? "Superman" : input.nohands ? "No-hander" : null;
    if (this.grab) this.grabs[this.grab] = (this.grabs[this.grab] || 0) + dt;
    this.vz -= AIR_G * dt; this.z += this.vz * dt;
    if (this.z <= 0) this.land();
  }
  land() {
    const off = (a) => Math.abs(a - Math.round(a / TAU) * TAU), miss = Math.max(off(this.spin), off(this.flip)), list = this.tricks();
    const grab = this.grab; this.air = false; this.z = 0; this.vz = 0; this.grab = null; this.spin = this.flip = 0;
    if (miss > 0.85) { this.crash({ v: this.v }, true); return; }
    this.landings++;
    if (!list.length) { this.emit("touch"); return; }
    const sketchy = miss > 0.4 || !!grab, run = list.map((t) => t[0]).join(" + "), stale = run === this.lastRun; this.lastRun = run;
    // every extra trick in the same jump multiplies the lot; repeating the last jump or landing messy halves it
    const base = Math.round(list.reduce((n, t) => n + t[1], 0) * list.length * (sketchy ? 0.5 : 1) * (stale ? 0.5 : 1));
    if (!sketchy) for (let i = 0; i < list.length; i++) this.addCombo();
    const boost = Math.min(70, 10 + base / 25), points = base * this.combo;
    this.score += points; this.boost = Math.min(100, this.boost + boost); this.bestTrick = Math.max(this.bestTrick, points); if (!sketchy) this.v = Math.min(V_BOOST, this.v + 5);
    this.emit("land", { run, points, boost: Math.round(boost), sketchy, stale });
  }

  // input: { steer -1..1 (+ right), gas, brake, boost, jump, nohands, superman }. On the ground nohands is a wheelie.
  step(input, dt) {
    this.time += dt;
    const power = this.crashT <= 0;
    this.safeT = Math.max(0, this.safeT - dt); this.scrapeT = Math.max(0, this.scrapeT - dt);

    // speed
    const v0 = this.v;
    const wasBoosting = this.boosting;
    this.boosting = !!(power && input.boost && (this.air || !input.brake) && this.boost > (wasBoosting ? 0 : 10));
    if (this.boosting && !wasBoosting) this.emit("boost");
    if (this.crashT > 0) {
      this.v = Math.max(0, this.v - 60 * dt); this.crashT -= dt;
      if (this.crashT <= 0) this.respawn();
    } else if (this.air && !this.boosting) {   // no drive and no brakes in the air
    } else if (input.brake) this.v = Math.max(0, this.v - 33.8 * dt);
    else if (this.boosting) { this.v = Math.min(V_BOOST, this.v + 26 * dt); this.boost = Math.max(0, this.boost - 26 * dt); }
    else if (this.v > V_MAX) this.v = Math.max(V_MAX, this.v - 9 * dt);
    else if (power && input.gas) this.v = Math.min(V_MAX, this.v + 17 * (1 - 0.8 * this.v / V_MAX) * dt);
    else this.v = Math.max(0, this.v - (1.5 + 0.002 * this.v * this.v) * dt);
    this.accel = (this.v - v0) / dt; this.topSpeed = Math.max(this.topSpeed, this.v);

    // steering: a lateral speed target, plus the push toward the outside of the bend that the player has to hold against
    const k = this.track.curve(this.s), steer = this.crashT > 0 || this.air ? 0 : clamp(input.steer || 0, -1, 1);
    this.steer = near(this.steer, steer, 6 * dt);
    const grip = (5 + 0.12 * this.v) * Math.min(1, this.v / 12) * (this.wheelie > 0.5 ? 0.6 : 1), push = this.air ? 0 : 0.28 * this.v * this.v * k;
    this.vd += (this.steer * grip - push + (this.air ? 0 : this.rampPull(push)) - this.vd) * Math.min(1, (this.air ? 1.5 : 7) * dt);
    this.d += this.vd * dt;
    const lean = this.air ? 0 : clamp(Math.atan(this.v * this.v * k / (1.7 * G)) + this.steer * 0.55 * Math.min(1, this.v / 15), -0.95, 0.95);
    this.lean += (lean - this.lean) * Math.min(1, 7 * dt);
    if (Math.abs(this.d) > HALF_ROAD) {
      const side = Math.sign(this.d); this.d = side * HALF_ROAD; this.vd = -side * 1.5;
      this.v *= Math.exp(-1.6 * dt);
      if (this.scrapeT <= 0 && this.v > 8) { this.v *= 0.9; this.scrapeT = 0.35; this.dropCombo(); this.emit("scrape", { side }); }
    }
    const ds = this.v * dt / (1 - this.d * k); this.s += ds;

    // stunts: hold jump to load the suspension, let go to pop; a wheelie keeps the combo alive and trickles boost
    const grounded = !this.air && !this.ramp && this.crashT <= 0;
    if (this.air) this.fly(input, dt);
    else if (grounded && input.jump) this.charge = Math.min(1, this.charge + dt / 0.5);
    else if (grounded && this.charge > 0) this.launch(4.8 + 2.8 * this.charge, false);
    const lift = grounded && !this.air && input.nohands && !input.brake && this.v > 10;
    this.wheelie = near(this.wheelie, lift ? 1 : 0, 4 * dt);
    if (lift && this.wheelie > 0.5) { this.boost = Math.min(100, this.boost + 6 * dt); this.score += 60 * this.combo * dt; }

    // combo, score
    if (this.comboT > 0 && !this.air && !this.ramp && this.wheelie < 0.5 && (this.comboT -= dt) <= 0) this.dropCombo();
    this.score += ds * this.combo * (this.boosting ? 2 : 1);

    this.traffic(dt);
    for (const c of this.cells) if (!c.taken && Math.abs(c.s - this.s) < 2 && Math.abs(c.d - this.d) < 1.3 && this.crashT <= 0 && this.z < 2.2) {
      c.taken = true; this.cellsTaken++; this.boost = Math.min(100, this.boost + 20); this.score += 50 * this.combo; this.emit("cell", { s: c.s, d: c.d });
    }
    if (this.s >= this.sector * SECTOR) {
      this.sector++; this.boost = Math.min(100, this.boost + 25); this.score += 500 * this.combo; this.emit("sector", { sector: this.sector });
    }
    this.cars = this.cars.filter((c) => c.s > this.s - BEHIND); this.cells = this.cells.filter((c) => !c.taken && c.s > this.s - 20);
    this.spawn();
  }

  rampPull(push) {   // gentle magnet toward a ramp truck the rider is already lined up with; it also cancels the push of the bend
    if (this.steer) return 0;
    const c = this.cars.find((c) => c.kind === "ramp" && (c.id === this.ramp || (c.s > this.s && c.s - this.s < 45)) && Math.abs(c.d - this.d) < 1.9 && this.v - c.v > 6);
    return c ? (c.d - this.d) * 3 + push : 0;
  }
  // returns true while this ramp truck is something to ride rather than something to hit
  rideRamp(c, across) {
    const x = this.s - c.s, over = across < 0 && x > RAMP.x0 - 0.5;
    if (this.ramp === c.id) {
      if (this.air) return true;
      if (x >= RAMP.x1) { this.z = RAMP.z1; this.launch(8.5 + clamp((this.v - c.v - 20) * 0.04, 0, 1.5) + (this.boosting ? 1.5 : 0), true); this.ramp = null; this.cleared = c.id; return true; }
      if (!over) { this.ramp = null; if (this.z > 0.5) { this.launch(1, false); this.cleared = c.id; } else this.z = 0; return true; }   // slid off the side or back
      this.z = this.deck(x); return true;
    }
    if (this.cleared === c.id) return x < KINDS.ramp.hl + BIKE.hl + 1 && this.z > 0.4;
    if (this.air) {   // dropping onto the deck counts as a landing on it
      if (over && x < RAMP.x1 && this.z <= this.deck(x)) { this.land(); if (this.crashT <= 0) { this.ramp = c.id; this.z = this.deck(x); } return true; }
      return over && x < RAMP.x1;
    }
    if (across < 0 && x > RAMP.x0 - BIKE.hl && x < RAMP.x0 + 2 && this.v - c.v > 4) { if (x > RAMP.x0) { this.ramp = c.id; this.charge = 0; this.z = this.deck(x); } return true; }
    return false;
  }
  deck(x) { return RAMP.z0 + (RAMP.z1 - RAMP.z0) * clamp((x - RAMP.x0) / (RAMP.x1 - RAMP.x0), 0, 1); }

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
      if (c.to === c.lane && !c.blink && this.sector >= 2 && c.kind !== "truck" && c.kind !== "ramp" && c.s > this.s + 90 && this.rand() < 0.02 * Math.min(4, this.sector) * dt) {
        const to = c.lane + (this.rand() < 0.5 ? -1 : 1);
        if (to >= 0 && to < LANES && lanes[to].every((o) => Math.abs(o.s - c.s) > 26)) { c.blink = to - c.lane; c.turnT = 1.2; }
      }
      if (c.blink && c.to === c.lane && (c.turnT -= dt) <= 0) {
        const to = c.lane + c.blink;
        if (lanes[to].every((o) => Math.abs(o.s - c.s) > 18)) { c.to = to; lanes[to].push(c); lanes[to].sort((a, b) => a.s - b.s); } else c.blink = 0;
      }
      if (c.to !== c.lane) { c.d = near(c.d, laneD(c.to), 2.4 * dt); if (c.d === laneD(c.to)) { c.lane = c.to; c.blink = 0; } }

      const size = KINDS[c.kind], along = Math.abs(c.s - this.s) - size.hl - BIKE.hl, across = Math.abs(c.d - this.d) - size.hw - BIKE.hw;
      const riding = c.kind === "ramp" && this.crashT <= 0 && this.rideRamp(c, across);
      if (!riding && this.crashT <= 0 && along < 0 && across < 0 && this.z < ROOF[c.kind]) {
        if (this.air && this.vz < 0 && this.z > ROOF[c.kind] - 0.9) { this.z = ROOF[c.kind]; this.vz = 6; this.addCombo(); this.score += 150 * this.combo; this.boost = Math.min(100, this.boost + 10); this.emit("bounce", { points: 150 * this.combo }); }
        else if (this.safeT <= 0) { this.crash(c); continue; }
      }
      const ahead = c.s > this.s;
      if (c.ahead && !ahead && !riding && this.cleared !== c.id && this.crashT <= 0 && across < 1.0 && this.v - c.v > 8) {
        this.nearMisses++; this.addCombo(); this.score += 100 * this.combo;
        this.boost = Math.min(100, this.boost + 14);
        this.emit("near", { side: Math.sign(c.d - this.d), gap: across, over: this.air && across < 0, points: 100 * this.combo });
      }
      c.ahead = ahead;
    }
  }

  crash(car, bail = false) {
    this.crashes++; this.crashT = 1.5; Object.assign(this, { air: false, z: 0, vz: 0, spin: 0, flip: 0, grab: null, ramp: null, charge: 0, wheelie: 0, lastRun: "" }); this.boosting = false;
    this.v = Math.min(this.v, Math.max(8, car.v * 0.9 * (bail ? 0.5 : 1))); this.vd = 0; this.dropCombo(); this.emit("crash", { s: this.s, d: this.d, bail });
  }
  respawn() {
    this.cars = this.cars.filter((c) => Math.abs(c.s - this.s) > 45);
    this.v = 24; this.safeT = 2.5; this.crashT = 0; this.lean = 0; this.d = clamp(this.d, -6, 6); this.emit("respawn");
  }
}

// Autopilot for the title screen and for balance tests: picks the line with the best mix of free road and energy cells.
export function pilot(g) {
  if (g.air) {   // start a turn whenever there is time to finish it, alternating between spins and flips
    const left = (g.vz + Math.sqrt(g.vz * g.vz + 2 * AIR_G * g.z)) / AIR_G, part = (a) => Math.abs(a / TAU - Math.round(a / TAU)) > 0.01;
    const mode = g.landings % 3, go = mode < 2 && (part(g.spin) || part(g.flip) ? left > 0.35 : left > 1.05), key = mode ? g.armed.brake : g.armed.right;
    return { steer: go && mode === 0 && key ? 1 : 0, gas: false, brake: !!(go && mode === 1 && key), boost: false, superman: mode === 2 && left > 0.4 };
  }
  let best = -1e9, goal = g.d;
  for (let d = -7; d <= 7; d += 0.5) {
    let score = -Math.abs(d - g.d) * 1.5;
    for (const c of g.cars) {
      const gap = c.s - g.s; if (gap < -4 || gap > 170) continue;
      if (c.kind === "ramp" && gap > 12 && g.v - c.v > 10) { if (Math.abs(c.d - d) < 0.6) score += 600; else if (Math.abs(c.d - d) < 1.9) score -= 300; continue; }
      const w = KINDS[c.kind].hw + BIKE.hw + 0.45, lo = Math.min(c.d, laneD(c.lane + c.blink)) - w, hi = Math.max(c.d, laneD(c.lane + c.blink)) + w;
      const t = Math.max(0, gap - 8) / Math.max(1, g.v - c.v);
      if (d > lo && d < hi) score -= 400 / (0.4 + t);
      else if (gap < 14 && ((c.d > g.d && d > hi) || (c.d < g.d && d < lo))) score -= 500;   // the car is in the way of getting there
    }
    for (const c of g.cells) { const gap = c.s - g.s; if (gap > 0 && gap < 160 && Math.abs(c.d - d) < 0.9) score += 300; }
    if (score > best) { best = score; goal = d; }
  }
  const push = 0.28 * g.v * g.v * g.track.curve(g.s), grip = 5 + 0.12 * g.v;
  const blocked = !g.ramp && g.cars.some((c) => !(c.kind === "ramp" && Math.abs(c.d - g.d) < 1.2) && c.s > g.s && c.s - g.s < (g.v - c.v) * 1.1 + 8 && Math.abs(c.d - g.d) < KINDS[c.kind].hw + 0.6);
  return { steer: clamp(((goal - g.d) * 3 + push) / grip, -1, 1), gas: !blocked, brake: blocked, boost: false };
}
