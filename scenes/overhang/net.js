// Client side of a room. Runs the same rules as the server, a little ahead of it: every server state is taken as the truth,
// then the inputs the server has not seen yet are replayed on top. No DOM in here, so the tests can use it.
import { step, IDLE } from "./sim.js";

export class Predictor {
  constructor(id) { this.id = id; this.game = null; this.pending = []; this.seq = 0; this.others = {}; this.offset = {}; this.prev = {}; }
  local(input) {   // one 1/60 s tick; returns the message for the server
    const m = { t: "i", s: ++this.seq, i: input }; this.pending.push(m); if (this.pending.length > 120) this.pending.shift();
    if (this.game) { this.prev = this.places(); step(this.game, { ...this.others, [this.id]: input }); }
    return m;
  }
  places() { return Object.fromEntries(this.game.players.map((p) => [p.id, { x: p.x, y: p.y }])); }
  receive({ g, ack, inputs }) {
    const old = this.game, before = old && this.places(); this.game = g; this.others = inputs;
    this.pending = this.pending.filter((m) => m.s > ack);
    for (const m of this.pending) { this.prev = this.places(); step(g, { ...inputs, [this.id]: m.i }); }
    if (!old || old.course !== g.course || old.tick > g.tick + 60) { this.offset = {}; this.prev = this.places(); return; }
    for (const p of g.players) {   // hide the correction: start from where the player was drawn and ease the difference away
      const b = before[p.id]; if (!b) continue;
      const o = this.offset[p.id] ||= { x: 0, y: 0 }, dx = b.x - p.x, dy = b.y - p.y;
      if (Math.hypot(dx, dy) > 3) { o.x = o.y = 0; this.prev[p.id] = { x: p.x, y: p.y }; } else { o.x += dx; o.y += dy; }
    }
  }
  view(alpha, dt) {   // smoothed draw positions
    const k = Math.exp(-dt * 14), out = {};
    for (const p of this.game?.players ?? []) {
      const o = this.offset[p.id] ||= { x: 0, y: 0 }, a = this.prev[p.id] || p; o.x *= k; o.y *= k;
      const jump = Math.hypot(p.x - a.x, p.y - a.y) > 2;
      out[p.id] = { x: (jump ? p.x : a.x + (p.x - a.x) * alpha) + o.x, y: (jump ? p.y : a.y + (p.y - a.y) * alpha) + o.y };
    }
    return out;
  }
}

export function cleanInput(i) {   // never trust the wire
  const n = (v) => (Number.isFinite(v) ? v : 0);
  return i && typeof i === "object" ? { mx: Math.sign(n(i.mx)), my: Math.sign(n(i.my)), aim: Math.max(-7, Math.min(7, n(i.aim))), hook: i.hook === true, pal: i.pal === true } : IDLE;
}
