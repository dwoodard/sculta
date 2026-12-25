// Overhang server: serves this folder and runs the rooms. The game state here is the real one.
//   npm start      this computer only
//   npm run lan    everyone on the local network
import http from "node:http";
import { readFile } from "node:fs/promises";
import { networkInterfaces } from "node:os";
import { randomUUID } from "node:crypto";
import { pathToFileURL } from "node:url";
import { WebSocketServer } from "ws";
import { newGame, addPlayer, step, roundOver, ranking, awards, DT, IDLE } from "./sim.js";
import { cleanInput } from "./net.js";

const FILES = { "/": "index.html", ...Object.fromEntries(["index.html", "sim.js", "courses.js", "net.js", "crew.js", "world.js", "audio.js", "crew.glb", "kit.glb"].map((f) => ["/" + f, f])) };
const TYPES = { html: "text/html; charset=utf-8", js: "text/javascript; charset=utf-8", glb: "model/gltf-binary" };
// what a match is made of: [mode, course] per round
const MATCHES = { mix: [["race", 0], ["tether", 1], ["rivet", 3], ["race", 2]], race: [["race", 0], ["race", 1], ["race", 2]], tether: [["tether", 0], ["tether", 1], ["tether", 2]], rivet: [["rivet", 3], ["rivet", 3]] };
const MAX = 6, KEEP = 30, RESULTS = 8, SEND_EVERY = 3;   // players, seconds a dropped player keeps their place, seconds, ticks

class Room {
  constructor(code, close) { Object.assign(this, { code, close, seats: [], phase: "lobby", match: "mix", rounds: [], round: 0, game: null, timer: 0, idle: 0 }); }
  tell(m) { const s = JSON.stringify(m); for (const p of this.seats) p.ws?.readyState === 1 && p.ws.send(s); }
  lobby() { this.tell({ t: "room", code: this.code, phase: this.phase, match: this.match, round: this.round, host: this.seats.find((p) => p.ws)?.id, seats: this.seats.map(({ id, name, color, score, ws }) => ({ id, name, color, score, here: !!ws })) }); }
  join(ws, name, token) {
    let p = this.seats.find((p) => p.token === token && token);
    if (p) { const old = p.ws; p.ws = ws; old?.close(4001, "opened elsewhere"); }
    else {
      if (this.seats.length >= MAX) return null;
      const color = [0, 1, 2, 3, 4, 5].find((c) => !this.seats.some((p) => p.color === c));
      p = { id: "p" + randomUUID().slice(0, 6), token: randomUUID(), ws, color, score: 0 }; this.seats.push(p);
      if (this.phase === "race") addPlayer(this.game, p.id);
    }
    Object.assign(p, { name: name || p.name || "Crew " + (p.color + 1), gone: 0, queue: [], last: IDLE, ack: 0 });
    ws.send(JSON.stringify({ t: "hello", id: p.id, token: p.token })); if (this.phase === "race") ws.send(JSON.stringify(this.roundInfo()));
    this.lobby(); return p;
  }
  drop(p, ws) { if (p.ws !== ws) return; p.ws = null; p.last = IDLE; p.queue = []; if (this.phase === "lobby") this.seats = this.seats.filter((q) => q !== p); this.lobby(); }
  roundInfo() { return { t: "round", mode: this.game.mode, course: this.game.course, n: this.round + 1, of: this.rounds.length }; }
  hosts(p) { return this.phase === "lobby" && p.id === this.seats.find((q) => q.ws)?.id; }
  pick(p, match) { if (this.hosts(p) && Object.hasOwn(MATCHES, match)) { this.match = match; this.lobby(); } }
  start(p) {
    if (!this.hosts(p)) return;
    this.rounds = this.seats.length > 1 ? MATCHES[this.match] : MATCHES.race;   // alone, only racing makes sense
    for (const q of this.seats) q.score = 0; this.round = 0; this.begin();
  }
  begin() {
    const [mode, course] = this.rounds[this.round], ids = this.seats.map((p) => p.id);
    if (mode === "tether") for (let i = ids.length - 1; i > 0; i--) { const j = Math.floor(Math.random() * (i + 1)); [ids[i], ids[j]] = [ids[j], ids[i]]; }   // new partners every time
    this.phase = "race"; this.game = newGame(course, ids, mode, Math.floor(Math.random() * 1e6)); for (const p of this.seats) p.queue = []; this.tell(this.roundInfo());
    this.lobby();
  }
  tick() {
    for (const p of [...this.seats]) if (!p.ws && ++p.gone * DT > KEEP) { this.seats = this.seats.filter((q) => q !== p); if (this.game) this.game.players = this.game.players.filter((q) => q.id !== p.id); this.lobby(); }
    if (!this.seats.some((p) => p.ws)) { if (++this.idle * DT > KEEP) this.close(); } else this.idle = 0;
    if (this.phase === "race") {
      const inputs = {};
      for (const p of this.seats) {   // one input per tick; catch up when a burst arrives
        for (let n = p.queue.length > 5 ? 2 : 1; n-- && p.queue.length; ) { const m = p.queue.shift(); p.last = m.i; p.ack = m.s; }
        inputs[p.id] = p.last;
      }
      step(this.game, inputs);
      if (this.game.tick % SEND_EVERY === 0) {
        const g = JSON.stringify(this.game, (k, v) => (typeof v === "number" ? Math.round(v * 1e4) / 1e4 : v)), i = JSON.stringify(inputs);
        for (const p of this.seats) if (p.ws?.readyState === 1 && p.ws.bufferedAmount < 1e5) p.ws.send(`{"t":"s","ack":${p.ack},"inputs":${i},"g":${g}}`);
      }
      if (roundOver(this.game)) {
        const won = awards(this.game); for (const p of this.seats) p.score += won[p.id] ?? 0;
        this.phase = "results"; this.timer = RESULTS / DT;
        this.tell({ t: "results", next: this.rounds[this.round + 1] ?? null, rows: ranking(this.game).map((p) => ({ id: p.id, burns: p.burns, time: p.done === null ? null : p.done * DT, falls: p.falls, won: won[p.id] })) }); this.lobby();
      }
    } else if (this.phase === "results" && --this.timer <= 0) {
      if (++this.round < this.rounds.length) this.begin(); else { this.phase = "lobby"; this.game = null; this.seats = this.seats.filter((p) => p.ws); this.lobby(); }
    }
  }
}

export function serve({ port = 8787, host = "127.0.0.1", lag = 0 } = {}) {
  const rooms = new Map();
  const server = http.createServer(async (req, res) => {
    const file = FILES[new URL(req.url, "http://x").pathname]; if (!file) { res.writeHead(404).end("Not found"); return; }
    try { res.writeHead(200, { "content-type": TYPES[file.split(".").pop()], "cache-control": "no-cache" }).end(await readFile(new URL(file, import.meta.url))); } catch { res.writeHead(500).end(); }
  });
  const wss = new WebSocketServer({ server, path: "/ws", maxPayload: 1024 });
  wss.on("connection", (ws, req) => {
    // only pages served from here may connect
    const origin = req.headers.origin; if (origin && new URL(origin).host !== req.headers.host) { ws.close(4003, "wrong origin"); return; }
    let room = null, me = null; ws.on("error", () => {});
    if (lag) { const send = ws.send.bind(ws); ws.send = (m) => setTimeout(() => ws.readyState === 1 && send(m), lag); }   // test aid: one-way delay in ms
    const handle = (raw) => {
      let m; try { m = JSON.parse(raw); } catch { return; } if (!m || typeof m !== "object") return;
      if (m.t === "join" && !me) {
        const code = String(m.room || "").toUpperCase(); if (!/^[A-Z]{4}$/.test(code)) return ws.close(4000, "bad room");
        if (!rooms.has(code)) { if (rooms.size >= 200) return ws.close(4004, "server full"); rooms.set(code, new Room(code, () => rooms.delete(code))); }
        room = rooms.get(code); me = room.join(ws, String(m.name || "").replace(/[^\p{L}\p{N} _.-]/gu, "").trim().slice(0, 14), typeof m.token === "string" ? m.token : null);
        if (!me) ws.close(4002, "room full");
      } else if (me && m.t === "i" && Number.isSafeInteger(m.s)) { me.queue.push({ s: m.s, i: cleanInput(m.i) }); if (me.queue.length > 30) me.queue.splice(0, me.queue.length - 30); }
      else if (me && m.t === "match") room.pick(me, m.match);
      else if (me && m.t === "start") room.start(me);
    };
    ws.on("message", (raw) => (lag ? setTimeout(handle, lag, raw) : handle(raw)));
    ws.on("close", () => me && room.drop(me, ws));
  });
  let next = performance.now();
  const loop = setInterval(() => { const now = performance.now(); if (now - next > 250) next = now; while (next <= now) { next += DT * 1000; for (const r of [...rooms.values()]) r.tick(); } }, 4);
  return new Promise((ok, fail) => { server.on("error", fail); server.listen(port, host, () => ok({ port: server.address().port, rooms, close: () => { clearInterval(loop); for (const c of wss.clients) c.terminate(); wss.close(); server.close(); } })); });
}

if (import.meta.url === pathToFileURL(process.argv[1] ?? "").href) {
  const host = process.env.HOST || "127.0.0.1", { port } = await serve({ port: Number(process.env.PORT) || 8787, host, lag: Number(process.env.LAG) || 0 });
  console.log(`Overhang: http://localhost:${port}`);
  if (host === "0.0.0.0") for (const a of Object.values(networkInterfaces()).flat()) if (a.family === "IPv4" && !a.internal) console.log(`Friends on this network: http://${a.address}:${port}`);
}
