// Draws a course: rock ceiling, hanging houses, platforms, rings and machines, and lets everything behind the collapse fall.
import * as THREE from "three";
import { GLTFLoader } from "three/addons/loaders/GLTFLoader.js";
import { COURSES } from "./courses.js";
import { hookPos, hookLive, ventOn, frontX, DT, BREAK_AFTER } from "./sim.js";

const PAINT = [0xf2c179, 0xe98a6d, 0x7fb8ad, 0xf4e3c3, 0xd9738a, 0x8ea6d8, 0xa9c47f].map((c) => new THREE.Color(c)), CLOTH = [0xf6f1e4, 0xe9695c, 0x6db3c8, 0xf2c14e, 0x9b7fc4].map((c) => new THREE.Color(c));
const SKIES = [{ top: 0x4d4f8f, mid: 0xf29a76, low: 0xffd9a0, fog: 0xd99a8c }, { top: 0x2f5f86, mid: 0xf0a860, low: 0xffe0b0, fog: 0xc99a80 }, { top: 0x241f4d, mid: 0xb0486a, low: 0xff9a5c, fog: 0x86466a }];
const rng = (a) => () => { a = (a + 0x6d2b79f5) | 0; let t = Math.imul(a ^ (a >>> 15), 1 | a); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };

export async function loadWorld(scene) {
  const kit = (await new GLTFLoader().loadAsync("kit.glb")).scene, assets = {};
  kit.traverse((o) => { if (o.material?.name === "hook_yellow") o.material.emissiveIntensity = 1.1; if (o.material?.name === "roof") o.material.color.set(0x9a5148); });
  kit.traverse((o) => { if (o.isMesh) (assets[o.name.split("_")[0]] ||= []).push(o); });   // geometry is already relative to each asset's pivot
  const cable = new THREE.CylinderGeometry(0.05, 0.05, 1, 6).translate(0, 0.5, 0), cableMat = new THREE.MeshStandardMaterial({ color: 0x2b2733, roughness: 0.6 });
  assets.cable = [{ geometry: cable, material: cableMat }];

  const sky = new THREE.Mesh(new THREE.SphereGeometry(400, 24, 16), new THREE.ShaderMaterial({ side: THREE.BackSide, depthWrite: false, fog: false, uniforms: { top: { value: new THREE.Color() }, mid: { value: new THREE.Color() }, low: { value: new THREE.Color() }, time: { value: 0 }, off: { value: 0 } },
    vertexShader: "varying vec3 d; void main(){ d = position; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }",
    fragmentShader: `varying vec3 d; uniform vec3 top, mid, low; uniform float time, off;
      float h(vec2 p){ return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
      float n(vec2 p){ vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
      void main(){ vec3 v = normalize(d); float y = v.y; vec3 c = mix(low, mid, smoothstep(-0.22, 0.05, y)); c = mix(c, top, smoothstep(0.02, 0.42, y));
        vec2 p = vec2(v.x / max(0.2, -v.z) * 5.0 + off * 0.004 + time * 0.012, y * 22.0); float f = n(p) * 0.55 + n(p * 2.1) * 0.3 + n(p * 4.3) * 0.15;
        c = mix(c, vec3(1.0, 0.93, 0.86), smoothstep(0.42, 0.75, f) * smoothstep(0.02, -0.2, y) * 0.8);
        gl_FragColor = vec4(c, 1.0);
        #include <tonemapping_fragment>
        #include <colorspace_fragment>
      }` })); sky.renderOrder = -10; sky.frustumCulled = false; scene.add(sky);
  scene.fog = new THREE.Fog(0xd99a8c, 27, 74);
  const hemi = new THREE.HemisphereLight(0xffe2c8, 0x8a6a86, 1.5), sun = new THREE.DirectionalLight(0xffd2a0, 3.0); sun.castShadow = true; sun.shadow.mapSize.set(2048, 2048); sun.shadow.bias = -0.0005; sun.shadow.normalBias = 0.04;
  Object.assign(sun.shadow.camera, { left: -26, right: 26, top: 22, bottom: -22, near: 1, far: 90 }); scene.add(hemi, sun, sun.target);

  let root = null, course = null, batches = {}, items = [], movers = [], lanterns = [], steam = null, vents = [];
  const M = new THREE.Matrix4(), P = new THREE.Vector3(), Q = new THREE.Quaternion(), E = new THREE.Euler(), S = new THREE.Vector3();
  const place = (it, dy = 0, spin = 0) => { M.compose(P.set(it.x, it.y + dy, it.z), Q.setFromEuler(E.set(it.rx || 0, it.ry || 0, (it.rz || 0) + spin)), S.set(...it.s)); for (const m of batches[it.name].meshes) m.setMatrixAt(it.i, M); batches[it.name].dirty = true; };
  function single(name) { const g = new THREE.Group(); for (const a of assets[name]) { const m = new THREE.Mesh(a.geometry, a.material); m.castShadow = m.receiveShadow = true; g.add(m); } root.add(g); return g; }

  function build(index) {
    if (root) { root.traverse((o) => { if (o.isInstancedMesh) o.dispose(); if (o.userData.own) { o.geometry.dispose(); o.material.dispose(); } }); scene.remove(root); }
    root = new THREE.Group(); scene.add(root); course = COURSES[index]; items = []; movers = []; lanterns = []; vents = []; batches = {};
    const c = course, r = rng(index * 97 + 5), x0 = -34, x1 = c.finish + 46, top = c.ceiling;
    const put = (name, x, y, z, o = {}) => items.push({ name, x, y, z, s: [1, 1, 1], ...o }), rope = (x, y, z = 0, up = top + 1) => put("cable", x, y, z, { s: [1, up - y, 1] });
    // rock ceiling and the city hanging from it
    for (let x = x0; x < x1; x += 5) for (const z of [2, -5, -12, -20, -29]) { const k = 4.5 + r() * 2.5; put("rock", x + r() * 3, top + 3.6 + r() * 1.6 + (z < -15 ? -1 : 0), z + r() * 2, { s: [k, 3 + r() * 1.4, k], ry: r() * 6 }); }
    for (const [z, gap, skip] of [[-10, 8.5, 0.25], [-19, 8, 0.08], [-29, 8, 0]]) for (let x = x0 + r() * 5; x < x1; x += gap + r() * 3) if (r() >= skip) { const k = 0.85 + r() * 0.35; put(["housea", "houseb", "housec"][Math.floor(r() * 3)], x, top + 1, z + r() * 2, { s: [k, k * (0.8 + r() * 0.5), k], ry: (r() - 0.5) * 0.3, tint: PAINT[Math.floor(r() * PAINT.length)] }); }
    // platforms on cables
    for (const d of c.solids) { const w = d.x1 - d.x0, n = Math.round(w / 2), k = w / n / 2; for (let i = 0; i < n; i++) put("deck", d.x0 + (i + 0.5) * 2 * k, d.y, 0, { s: [k, 1, 1] }); for (const x of [d.x0 + 0.3, d.x1 - 0.3]) for (const z of [-1.2, 1.2]) rope(x, d.y - 0.1, z); }
    // rings and the machines that carry them
    const wheels = new Set();
    c.hooks.forEach((h, i) => {
      const g = single("ring"); movers.push({ g, x: h.x, update: (game, t, dt) => { const p = hookPos(h, t), live = hookLive(game, i); let shake = 0; if (h.kind === "fragile" && game.broken[i] !== undefined && (game.tick - game.broken[i]) * DT < BREAK_AFTER) shake = Math.sin(t * 70) * 0.06; g.position.set(p.x + shake, p.y, 0.1); const k = live ? 1 : 0; g.scale.setScalar(Math.max(0.001, g.scale.x + (k - g.scale.x) * Math.min(1, dt * 16))); } });
      if (h.kind === "fixed") rope(h.x, h.y + 0.6);
      if (h.kind === "fragile" || h.kind === "snap") {   // red and blue cables warn about unreliable rings
        const m = new THREE.Mesh(cable, new THREE.MeshStandardMaterial({ color: h.kind === "snap" ? 0x3fa7ff : 0xff4a3a, emissive: h.kind === "snap" ? 0x1560b0 : 0xa01a10 })); root.add(m); m.position.set(h.x, h.y + 0.6, 0); m.scale.set(1.4, top + 0.4 - h.y, 1.4);
        movers.push({ g: m, x: h.x, update: (game, t) => { const live = hookLive(game, i), soon = h.kind === "snap" && live && (((t + h.phase) % h.period) + h.period) % h.period > h.on - 0.7; m.visible = live && !(soon && t % 0.16 < 0.08); } });
      }
      if (h.kind === "tram") { const g = single("tram"); movers.push({ g, x: h.x, update: (_, t) => { const p = hookPos(h, t); g.position.set(p.x, p.y, -0.2); } }); put("cable", h.x + h.sweep + 2.4, h.y + 3.0, -0.2, { rz: Math.PI / 2, s: [1.8, h.sweep * 2 + 4.8, 1.8] }); for (const s of [-1, 1]) rope(h.x + s * (h.sweep + 2.2), h.y + 3.0, -0.2); }
      if (h.kind === "sign") { const g = single("sign"), m = new THREE.Mesh(cable, cableMat); root.add(m); m.position.set(h.x, h.y + h.len, -0.1); movers.push({ g, x: h.x, update: (_, t) => { const p = hookPos(h, t), a = Math.atan2(p.x - h.x, h.y + h.len - p.y); g.position.set(p.x, p.y, -0.1); g.rotation.z = a; m.rotation.z = Math.PI + a; m.scale.y = h.len - 1.6; m.visible = g.visible; } }); rope(h.x, h.y + h.len, -0.1); }
      const key = h.x + "," + h.y; if (h.kind === "wheel" && !wheels.has(key)) { wheels.add(key); const g = single("wheel"); g.position.set(h.x, h.y, -0.7); movers.push({ g, x: h.x, update: (_, t) => { g.rotation.z = (Math.PI * 2 * t) / h.period; } }); rope(h.x, h.y, -1.3); }
    });
    for (const b of c.bouncers) {
      if (b.kind === "awning") { const x = (b.x0 + b.x1) / 2; put("awning", x, b.y, 0); for (const s of [-1.2, 1.2]) rope(x + s, b.y - 0.7, -0.9); continue; }
      for (const x of [b.x0 - 0.1, b.x1 + 0.1]) { put("post", x, b.y - 1.9, 0); rope(x, b.y, -0.1); }
      const pts = 24, w = b.x1 - b.x0, geo = new THREE.BufferGeometry().setAttribute("position", new THREE.BufferAttribute(new Float32Array(pts * 3), 3)), l = new THREE.Line(geo, new THREE.LineBasicMaterial({ color: 0x4a2c34 })); l.userData.own = true; l.frustumCulled = false; root.add(l);
      const cloth = [0.18, 0.4, 0.62, 0.84].map((u) => { const g = single(r() < 0.55 ? "shirt" : "sheet"); g.children[0].material = g.children[0].material.clone(); g.children[0].material.color.copy(CLOTH[Math.floor(r() * CLOTH.length)]); g.scale.setScalar(0.8); g.userData.u = u; return g; });
      movers.push({ g: l, x: (b.x0 + b.x1) / 2, extra: cloth, update: (game, t) => {
        let hit = 0, hx = 0.5; for (const p of game.players) if (p.x > b.x0 && p.x < b.x1) { const age = (game.tick - p.bounce) * DT; if (age >= 0 && age < 0.9 && p.vy > -14) { hit = Math.cos(age * 26) * Math.exp(-age * 5) * 1.1; hx = (p.x - b.x0) / w; } }
        const y = (u) => -0.28 * Math.sin(Math.PI * u) - hit * Math.max(0, 1 - Math.abs(u - hx) * 2) * Math.sin(Math.PI * u), pos = geo.attributes.position;
        for (let i = 0; i < pts; i++) { const u = i / (pts - 1); pos.setXYZ(i, b.x0 + w * u, b.y + y(u), 0.15); } pos.needsUpdate = true;
        for (const g of cloth) { const u = g.userData.u; g.position.set(b.x0 + w * u, b.y + y(u), 0.15); g.rotation.x = Math.sin(t * 1.8 + u * 9) * 0.18; g.visible = l.visible; }
      } });
    }
    for (const v of c.vents) { put("vent", v.x, v.y, 0); rope(v.x + 0.6, v.y - 0.2, -0.4); vents.push(v); }
    c.checkpoints.forEach((k, i) => { if (!i) return; const g = single("lantern"); g.position.set(k.x, k.y, -0.9); const l = g.children.find((m) => m.material.name === "lantern_glow"); l.material = l.material.clone(); lanterns.push({ i, m: l.material }); movers.push({ g, x: k.x, update() {} }); });
    const last = c.solids.at(-1); put("anchor", c.finish + 4, last.y, -1.2); rope(c.finish + 4, last.y + 9, -1.2);
    // one instanced mesh per asset part
    for (const it of items) (batches[it.name] ||= { list: [] }).list.push(it);
    for (const [name, b] of Object.entries(batches)) {
      b.meshes = assets[name].map((a) => { const paint = a.material.name === "paint", mat = paint ? (assets.white ||= Object.assign(a.material.clone(), { color: new THREE.Color(1, 1, 1) })) : a.material, m = new THREE.InstancedMesh(a.geometry, mat, b.list.length); m.frustumCulled = false; m.receiveShadow = true; m.castShadow = !/rock|house/.test(name); if (paint) b.list.forEach((it, i) => m.setColorAt(i, it.tint)); root.add(m); return m; });
      b.list.forEach((it, i) => { it.i = i; it.fall = 0; it.lag = r() * 0.8; it.spin = (r() - 0.5) * 1.6; place(it); });
    }
    for (const m of movers) { m.lag = r() * 0.6; m.fall = 0; }
    // steam puffs
    const n = vents.length * 26; steam = null;
    if (n) { const geo = new THREE.BufferGeometry().setAttribute("position", new THREE.BufferAttribute(new Float32Array(n * 3), 3)); steam = new THREE.Points(geo, new THREE.PointsMaterial({ color: 0xffffff, size: 3.2, map: puff(), transparent: true, opacity: 0.5, depthWrite: false })); steam.userData.own = true; steam.frustumCulled = false; root.add(steam); }
    const k = SKIES[index]; for (const u of ["top", "mid", "low"]) sky.material.uniforms[u].value.set(k[u]); scene.fog.color.set(k.fog); sun.color.set(index === 2 ? 0xff9a70 : 0xffd2a0); hemi.intensity = index === 2 ? 1.2 : 1.5;
  }
  let puffTex; function puff() { if (puffTex) return puffTex; const c = document.createElement("canvas"); c.width = c.height = 64; const x = c.getContext("2d"), g = x.createRadialGradient(32, 32, 0, 32, 32, 32); g.addColorStop(0, "#fff"); g.addColorStop(1, "#fff0"); x.fillStyle = g; x.fillRect(0, 0, 64, 64); return (puffTex = new THREE.CanvasTexture(c)); }

  return {
    build,
    update(game, time, dt, cam, cp) {
      const t = game.tick * DT, front = frontX(game);
      for (const it of items) if (it.fall < 60 && it.x < front - 1) { it.lag -= dt; if (it.lag < 0) { it.fall += dt * (14 + it.fall * 1.4); place(it, -it.fall, it.spin * Math.min(1.5, it.fall * 0.06)); } }
      for (const b of Object.values(batches)) if (b.dirty) { for (const m of b.meshes) m.instanceMatrix.needsUpdate = true; b.dirty = false; }
      for (const m of movers) {
        const all = [m.g, ...(m.extra ?? [])], shown = Math.abs(m.x - cam.x) < 48 && m.fall < 60; for (const g of all) g.visible = shown; if (!shown) continue;
        for (const g of all) g.position.y += m.fall;   // undo last frame's drop, let it move, then drop it again
        m.update(game, t, dt); if (m.x < front - 1 && (m.lag -= dt) < 0) m.fall += dt * (14 + m.fall * 1.4);
        for (const g of all) g.position.y -= m.fall;
      }
      for (const l of lanterns) { const lit = cp >= l.i; l.m.emissive.set(lit ? 0xffb340 : 0x2a3350); l.m.emissiveIntensity = lit ? 4 : 1; }
      if (steam) { const pos = steam.geometry.attributes.position; vents.forEach((v, k) => { const on = ventOn(v, t); for (let i = 0; i < 26; i++) { const u = (time * 1.3 + i / 26) % 1, j = k * 26 + i; if (on || u > 0.75) pos.setXYZ(j, v.x + Math.sin(i * 12.9) * (0.15 + u * 0.8), v.y + u * v.h, Math.cos(i * 7.7) * 0.5); else pos.setXYZ(j, v.x, v.y - 60, 0); } }); pos.needsUpdate = true; }
      sky.position.copy(cam); sky.material.uniforms.time.value = time; sky.material.uniforms.off.value = cam.x;
      sun.target.position.set(cam.x, 4, 0); sun.position.set(cam.x - 16, 20, 34);
    },
  };
}
