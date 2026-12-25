// Overhang rules, shared by the browser and the server. No rendering, no clock, no randomness: step(game, inputs) is one 1/60 s tick.
// The game is plain JSON, so it can be sent, cloned and replayed. World is x right, y up, metres. A player's x, y is the body centre.
import { COURSES } from "./courses.js";

export const DT = 1 / 60, HW = 0.4, HH = 0.85;
export const TUNE = {
  gravity: 22, run: 7.5, runAccel: 45, air: 9, airMax: 9, pump: 8, vmax: 18,
  range: 11, cone: 0.6, claw: 75, reel: 6, autoReel: 11, takeUp: 0.82, minRope: 1.6, maxRope: 12,
  release: 1.06, releaseUp: 1.5, countdown: 6, respawn: 1.2, caught: 4, timeUp: 150, lastCall: 30,
  holdMax: 2.5, immune: 2.5, shakes: 4,
};
export const IDLE = { mx: 0, my: 0, aim: 1.1, hook: false, pal: false };   // hook takes the best ring, or a friend if there is none; pal only takes friends
export const POINTS = [10, 7, 5, 4, 3, 2];
const clamp = (v, a, b) => Math.min(b, Math.max(a, v)), TAU = Math.PI * 2;
const near = (v, to, step) => v + clamp(to - v, -step, step);
const angDiff = (a, b) => Math.abs(Math.atan2(Math.sin(a - b), Math.cos(a - b)));
const mod = (a, b) => ((a % b) + b) % b;

// ---- course elements whose position depends only on time
export function hookPos(h, t) {
  if (h.kind === "tram") return { x: h.x + h.sweep * Math.sin((TAU * t) / h.period + (h.phase || 0)), y: h.y };
  if (h.kind === "wheel") { const a = (TAU * t) / h.period + h.phase; return { x: h.x + h.r * Math.cos(a), y: h.y + h.r * Math.sin(a) }; }
  if (h.kind === "sign") { const a = 0.75 * Math.sin((TAU * t) / h.period + (h.phase || 0)); return { x: h.x + h.len * Math.sin(a), y: h.y + h.len * (1 - Math.cos(a)) }; }
  return { x: h.x, y: h.y };
}
export const BREAK_AFTER = 1.6, REGROW = 3.5;   // seconds a fragile ring holds after the first grab, then stays gone
export function hookLive(g, i) {
  const h = COURSES[g.course].hooks[i], t = g.tick * DT;
  if (h.kind === "snap") return mod(t + h.phase, h.period) < h.on;
  if (h.kind === "fragile" && g.broken[i] !== undefined) { const age = (g.tick - g.broken[i]) * DT; return age < BREAK_AFTER || age > BREAK_AFTER + REGROW; }
  return true;
}
export const ventOn = (v, t) => mod(t + v.phase, v.period) < v.on;
export function frontX(g) {   // the collapse. It stops short of the last checkpoint, so the finish is always reachable
  const c = COURSES[g.course], t = g.tick * DT;
  return Math.min(-30 + c.collapse.speed * Math.max(0, t - c.collapse.delay), c.checkpoints.at(-1).x - 6);
}

// ---- game
export function newGame(course, ids) {
  const g = { course, tick: -Math.round(TUNE.countdown / DT), players: [], broken: {}, firstDone: null };
  ids.forEach((id) => addPlayer(g, id)); return g;
}
export function addPlayer(g, id) {
  const c = COURSES[g.course].checkpoints[0], n = g.players.length;
  g.players.push({ id, x: c.x - 0.9 * n, y: c.y + HH, vx: 0, vy: 0, ground: true, face: 1, aim: 1.1, hook: null, fly: 0, rope: 0, take: 0, down: false,
    held: 0, immune: 0, shake: 0, lastMx: 0, cp: 0, dead: 0, falls: 0, done: null, miss: 0, bounce: -999 });
}
export const clone = (g) => ({ ...g, broken: { ...g.broken }, players: g.players.map((p) => ({ ...p, hook: p.hook && { ...p.hook } })) });
export const progress = (g, p) => clamp((p.done ? COURSES[g.course].finish : p.x) / COURSES[g.course].finish, 0, 1);

export function anchorOf(g, hook, t = g.tick * DT) {
  if (hook.p !== undefined) { const q = g.players.find((q) => q.id === hook.p); return q && { x: q.x, y: q.y }; }
  return hookPos(COURSES[g.course].hooks[hook.h], t);
}
// The ring or player the claw would take right now. Rings win over players at a similar angle.
export function target(g, p, aim = p.aim, pal = false) {
  let best = null, score = Infinity; const c = COURSES[g.course], t = g.tick * DT;
  const consider = (hook, a, bias) => {
    const dx = a.x - p.x, dy = a.y - p.y, d = Math.hypot(dx, dy); if (d > TUNE.range || d < 0.9) return;
    const off = angDiff(Math.atan2(dy, dx), aim); if (off > TUNE.cone) return;
    const s = off + d * 0.015 + bias; if (s < score) { score = s; best = hook; }
  };
  if (!pal) for (let i = 0; i < c.hooks.length; i++) if (Math.abs(c.hooks[i].x - p.x) < 24 && hookLive(g, i)) consider({ h: i }, hookPos(c.hooks[i], t), 0);
  for (const q of g.players) if (q !== p && !q.dead && !q.done && !q.immune && q.hook?.p !== p.id) consider({ p: q.id }, q, pal ? 0 : 0.6);
  return best;
}

function letGo(g, p, boost) {
  if (!p.hook) return; const live = p.fly <= 0;
  if (p.hook.p !== undefined && live) { const q = g.players.find((q) => q.id === p.hook.p); if (q) { q.immune = Math.round(TUNE.immune / DT); q.shake = 0; } }
  p.hook = null; p.held = 0;
  if (boost && live && !p.ground) { p.vx *= TUNE.release; p.vy = p.vy * TUNE.release + (p.vy > 0 ? TUNE.releaseUp : 0); }
}
function knockOut(g, p, seconds) { letGo(g, p); for (const q of g.players) if (q.hook?.p === p.id) letGo(g, q); p.dead = Math.round(seconds / DT); p.vx = p.vy = 0; p.falls++; }

function move(g, c, p, dx, dy) {
  p.x += dx;
  for (const s of c.solids) if (Math.abs(p.y - (s.y - s.h / 2)) < HH + s.h / 2 - 0.01 && p.x + HW > s.x0 && p.x - HW < s.x1) {
    if (dx > 0) p.x = s.x0 - HW; else if (dx < 0) p.x = s.x1 + HW; p.vx = 0;
  }
  const feet = p.y - HH; p.y += dy; p.ground = false;
  if (p.y > c.ceiling - 1) { p.y = c.ceiling - 1; p.vy = Math.min(0, p.vy); }
  for (const s of c.solids) if (p.x + HW > s.x0 + 0.01 && p.x - HW < s.x1 - 0.01 && p.y - HH < s.y && p.y + HH > s.y - s.h) {
    if (feet >= s.y - 0.3 && dy <= 0) { p.y = s.y + HH; p.ground = true; } else if (dy > 0) p.y = s.y - s.h - HH; p.vy = 0;
  }
  if (dy < 0) for (const b of c.bouncers) if (p.x > b.x0 && p.x < b.x1 && feet >= b.y - 0.05 && p.y - HH < b.y) { p.y = b.y + HH; p.vy = clamp(-p.vy * 0.9, b.v, 18); p.bounce = g.tick; }
}
export function step(g, inputs) {
  const c = COURSES[g.course], t = g.tick * DT;
  if (g.tick < 0) { for (const p of g.players) p.aim = (inputs[p.id] || IDLE).aim; g.tick++; return g; }
  const front = frontX(g);
  for (const p of g.players) {
    const inp = inputs[p.id] || IDLE;
    if (p.done !== null) continue;
    if (p.immune) p.immune--; if (p.miss) p.miss--;
    if (p.dead) {
      if (--p.dead === 0) {   // come back at the furthest lantern reached, or the first one ahead of the collapse
        while (p.cp < c.checkpoints.length - 1 && c.checkpoints[p.cp].x < front + 3) p.cp++;
        const k = c.checkpoints[p.cp]; p.x = k.x; p.y = k.y + HH; p.vx = p.vy = 0; p.ground = true; p.immune = Math.round(1 / DT);
      }
      continue;
    }
    p.aim = inp.aim; if (inp.mx) p.face = inp.mx;
    // claw
    const grab = inp.hook || inp.pal;
    if (grab && !p.hook) {
      const h = target(g, p, p.aim, !inp.hook);
      if (h) { const a = anchorOf(g, h); p.hook = h; p.rope = Math.hypot(a.x - p.x, a.y - p.y); p.fly = Math.max(1, Math.round(p.rope / TUNE.claw / DT)); p.held = 0; }
      else if (!p.down) p.miss = 14;
    } else if (!grab && p.hook) letGo(g, p, true);
    p.down = grab;
    if (p.hook && ((p.hook.h !== undefined && !hookLive(g, p.hook.h)) || !anchorOf(g, p.hook))) letGo(g, p);
    if (p.hook && p.fly > 0 && --p.fly === 0) {   // latched
      const a = anchorOf(g, p.hook), d = Math.hypot(a.x - p.x, a.y - p.y);
      if (d > TUNE.maxRope + 1) letGo(g, p);
      else { p.rope = d; p.take = Math.max(TUNE.minRope, d * TUNE.takeUp); if (p.hook.h !== undefined && c.hooks[p.hook.h].kind === "fragile") { const b = g.broken[p.hook.h]; if (b === undefined || (g.tick - b) * DT > BREAK_AFTER) g.broken[p.hook.h] = g.tick; } }
    }
    const on = p.hook && p.fly <= 0;
    // being held by someone: wiggle left and right to break free
    const holder = g.players.find((q) => q.hook?.p === p.id && q.fly <= 0);
    if (holder) { if (inp.mx && inp.mx !== p.lastMx) { p.lastMx = inp.mx; p.shake++; } if (p.shake >= TUNE.shakes || ++holder.held > TUNE.holdMax / DT) letGo(g, holder); }
    // forces
    if (p.ground && !on) p.vx = near(p.vx, inp.mx * TUNE.run, TUNE.runAccel * DT);
    else if (on) p.vx += inp.mx * TUNE.pump * DT;
    else if (inp.mx && inp.mx * p.vx < TUNE.airMax) p.vx += inp.mx * TUNE.air * DT;
    p.vy -= TUNE.gravity * DT;
    for (const v of c.vents) if (ventOn(v, t) && Math.abs(p.x - v.x) < 1.3 && p.y > v.y && p.y < v.y + v.h && p.vy < 13) p.vy += 62 * DT;
    const sp = Math.hypot(p.vx, p.vy); if (sp > TUNE.vmax) { p.vx *= TUNE.vmax / sp; p.vy *= TUNE.vmax / sp; }
    move(g, c, p, p.vx * DT, p.vy * DT);
    if (on) {
      const want = inp.my > 0 ? TUNE.minRope : inp.my < 0 ? TUNE.maxRope : null, old = p.rope;
      if (want !== null) { p.rope = near(p.rope, want, TUNE.reel * DT); p.take = p.rope; } else if (p.rope > p.take) p.rope = near(p.rope, p.take, TUNE.autoReel * DT);
      constrain(g, c, p, old);
    }
    // checkpoints, finish, falling, collapse
    c.checkpoints.forEach((k, i) => { if (i > p.cp && p.ground && Math.abs(p.x - k.x) < 4 && Math.abs(p.y - HH - k.y) < 0.5) p.cp = i; });
    if (p.x >= c.finish) { p.done = g.tick; letGo(g, p); for (const q of g.players) if (q.hook?.p === p.id) letGo(g, q); g.firstDone ??= g.tick; }
    else if (p.y < c.floor) knockOut(g, p, TUNE.respawn);
    else if (p.x < front) knockOut(g, p, TUNE.caught);
  }
  g.tick++; return g;
}

// Rope: pull back onto the circle and drop the outward part of the velocity. Shortening the rope speeds the swing up.
function constrain(g, c, p, old) {
  const t = (g.tick + 1) * DT, a = anchorOf(g, p.hook, t); let av = { x: 0, y: 0 }, q = null, share = 0;
  if (p.hook.p !== undefined) { q = g.players.find((q) => q.id === p.hook.p); av = { x: q.vx, y: q.vy }; share = q.ground ? 0.15 : q.hook && q.fly <= 0 ? 0.2 : 0.5; }
  else { const b = anchorOf(g, p.hook, t - DT); av = { x: (a.x - b.x) / DT, y: (a.y - b.y) / DT }; }
  const dx = p.x - a.x, dy = p.y - a.y, d = Math.hypot(dx, dy); if (d <= p.rope || d < 1e-6) return;
  const nx = dx / d, ny = dy / d, over = d - p.rope;
  const out = (p.vx - av.x) * nx + (p.vy - av.y) * ny, drop = Math.max(0, out);
  p.vx -= nx * drop * (1 - share); p.vy -= ny * drop * (1 - share);
  if (p.rope < old) { const k = Math.min(1.05, old / p.rope), tv = (p.vx - av.x) * -ny + (p.vy - av.y) * nx; p.vx += -ny * tv * (k - 1); p.vy += nx * tv * (k - 1); }
  const vy = p.vy, vx = p.vx, wasGround = p.ground; move(g, c, p, -nx * over * (1 - share), -ny * over * (1 - share));
  if (p.vy !== 0) p.vy = vy; if (p.vx !== 0) p.vx = vx; p.ground ||= wasGround && ny > -0.2;
  if (q) { q.vx += nx * drop * share; q.vy += ny * drop * share; const gx = q.ground; move(g, c, q, nx * over * share, ny * over * share); q.ground ||= gx && ny <= 0.2; }
}

export const roundOver = (g) => g.players.length > 0 && (g.players.every((p) => p.done !== null) || g.tick * DT > TUNE.timeUp || (g.firstDone !== null && (g.tick - g.firstDone) * DT > TUNE.lastCall));
export function ranking(g) { return [...g.players].sort((a, b) => (a.done ?? 1e9) - (b.done ?? 1e9) || b.x - a.x); }
export const awards = (g) => Object.fromEntries(ranking(g).map((p, i) => [p.id, p.done !== null ? POINTS[i] ?? 1 : 1]));

// ---- pilot: a short look-ahead search. The tests use it to prove every course can be finished.
export function makePilot() {
  let plan = null, until = 0;
  return (g, id) => {
    const p = g.players.find((q) => q.id === id); if (!p || p.done !== null || p.dead || g.tick < 0) return IDLE;
    if (plan && g.tick < until && until - g.tick <= 5) return plan;   // the second check drops a plan left over from an earlier round
    const solo = clone(g); solo.players = [solo.players.find((q) => q.id === id)];
    const c = COURSES[g.course], t = g.tick * DT, options = [];
    for (const mx of [1, 0, -1]) options.push({ mx, my: 0, aim: 1, hook: false });
    if (p.hook) for (const mx of [1, -1]) for (const my of [0, 1]) options.push({ mx, my, aim: p.aim, hook: true });
    else c.hooks.forEach((h, i) => { const a = hookPos(h, t), d = Math.hypot(a.x - p.x, a.y - p.y); if (d < TUNE.range && d > 1 && hookLive(g, i)) for (const my of [0, 1]) options.push({ mx: 1, my, aim: Math.atan2(a.y - p.y, a.x - p.x), hook: true }); });
    let best = -Infinity;
    const look = (s, o, n) => { for (let i = 0; i < n; i++) step(s, { [id]: o }); return s.players[0]; };
    // a spot is worth its distance, plus momentum, plus whether the next ring ahead is in reach
    const rate = (s, q, base) => {
      if (q.done !== null) return 1e4 - q.done; if (q.falls > base) return -1e4 + q.x;
      const tt = s.tick * DT, reach = c.hooks.some((h, i) => { const a = hookPos(h, tt); return a.x > q.x + 1 && Math.hypot(a.x - q.x, a.y - q.y) < TUNE.range - 0.5 && hookLive(s, i); });
      const drop = q.ground || q.hook ? 0 : Math.max(0, 1 - q.y - Math.max(0, q.vy) * 0.3);
      return q.x + 0.35 * q.vx + 0.1 * Math.min(q.y, 8) + (reach ? 5 : 0) + (q.ground ? 1 : 0) - 1.5 * drop;
    };
    for (const o of options) {
      const a = clone(solo); look(a, o, 10); let score = -Infinity;
      const q = a.players[0], tt = a.tick * DT, next = [{ mx: 1, my: 0, aim: 1, hook: false }];
      if (q.hook) next.push({ ...o, mx: 1, my: 0 }, { ...o, mx: 1, my: 1 }, { ...o, mx: -1, my: 0 });
      else c.hooks.forEach((h, i) => { const b = hookPos(h, tt), d = Math.hypot(b.x - q.x, b.y - q.y); if (d < TUNE.range && d > 1 && b.x > q.x - 3 && hookLive(a, i)) next.push({ mx: 1, my: 0, aim: Math.atan2(b.y - q.y, b.x - q.x), hook: true }); });
      for (const n of next) for (const len of n.hook ? [14, 26, 40] : [30]) {
        const b = clone(a); look(b, n, len); if (n.hook) look(b, { mx: 1, my: 0, aim: 1, hook: false }, 22);
        score = Math.max(score, rate(b, b.players[0], p.falls));
      }
      if (score > best) { best = score; plan = o; }
    }
    until = g.tick + 5; return plan;
  };
}
