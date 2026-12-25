// The line worker as a rigid puppet: builds a joint tree from crew.glb and poses it from the game state.
import * as THREE from "three";
import { GLTFLoader } from "three/addons/loaders/GLTFLoader.js";
import { anchorOf, HH } from "./sim.js";

export const COLORS = [0xe8542a, 0x2f8fe0, 0x3fae5a, 0xc04fd0, 0xf0b429, 0xf2f0ea];
const PARENT = { torso: null, head: "torso", small: "torso", legr: null, legl: null, bootr: "legr", bootl: "legl", upper: null, fore: "upper", claw: null, finger0: "claw", finger1: "claw", finger2: "claw" };
const SHOULDER = new THREE.Vector3(0, 0.98, 0.54), UPPER = 0.598, FORE = 0.728;
const wrap = (a) => Math.atan2(Math.sin(a), Math.cos(a));

export async function loadCrew(scene) {
  const src = (await new GLTFLoader().loadAsync("crew.glb")).scene; src.updateMatrixWorld(true);
  const bones = {}; src.traverse((o) => { if (o.isMesh) { const b = o.name.split("_")[0]; (bones[b] ||= { pivot: o.getWorldPosition(new THREE.Vector3()), parts: [] }).parts.push(o); } });
  const ropeGeo = new THREE.CylinderGeometry(0.045, 0.045, 1, 8).rotateZ(Math.PI / 2).translate(0.5, 0, 0), ropeMat = new THREE.MeshStandardMaterial({ color: 0xffc21f, roughness: 0.5, emissive: 0x5a3a00 });

  return function make({ name, color }) {
    const root = new THREE.Group(), flip = new THREE.Group(), body = new THREE.Group(), rope = new THREE.Mesh(ropeGeo, ropeMat), J = {}, suit = new THREE.MeshStandardMaterial({ color: COLORS[color], roughness: 0.62 });
    root.add(flip); flip.add(body); rope.castShadow = true;
    for (const b of Object.keys(PARENT)) {
      const g = J[b] = new THREE.Group(); g.rotation.order = "YZX"; g.userData.rest = bones[b].pivot.clone();
      for (const m of bones[b].parts) { const c = new THREE.Mesh(m.geometry, m.material.name === "suit" ? suit : m.material); c.castShadow = true; g.add(c); }
    }
    for (const [b, parent] of Object.entries(PARENT)) { const g = J[b], p = parent && J[parent]; g.position.copy(g.userData.rest); if (p) { g.position.sub(p.userData.rest); p.add(g); } else if (b === "upper") flip.add(g); else if (b !== "claw") body.add(g); }
    const holder = new THREE.Group(); holder.add(J.claw); holder.scale.setScalar(SIZE); J.claw.position.set(0, 0, 0); scene.add(root, holder, rope);
    // name tag
    const cv = document.createElement("canvas"); cv.width = 256; cv.height = 64; const x = cv.getContext("2d"); x.font = "700 34px system-ui, sans-serif"; x.textAlign = "center"; x.lineWidth = 8; x.strokeStyle = "#1a1024"; x.strokeText(name, 128, 42); x.fillStyle = "#fff"; x.fillText(name, 128, 42);
    const tag = new THREE.Sprite(new THREE.SpriteMaterial({ map: new THREE.CanvasTexture(cv), depthTest: false, transparent: true })); tag.scale.set(3.2, 0.8, 1); tag.renderOrder = 5; scene.add(tag);
    const s = { tilt: 0, face: 1, walk: 0, arm: 0.6, bend: 0, open: 0.4, squash: 0, wasGround: true, legs: 0 };
    const tip = new THREE.Vector3(), end = new THREE.Vector3(), d = new THREE.Vector3();

    return {
      pos: new THREE.Vector3(), belt: new THREE.Vector3(),
      update(g, p, at, time, dt, view) {
        const gone = p.dead > 0; root.visible = holder.visible = tag.visible = !gone; rope.visible = false; this.pos.set(at.x, at.y, 0); if (gone) return;
        const ease = (from, to, rate) => from + (to - from) * (1 - Math.exp(-rate * dt)), on = p.hook && p.fly <= 0;
        let a = p.hook && anchorOf(g, p.hook); if (a && p.hook.p !== undefined && view[p.hook.p]) a = view[p.hook.p];
        s.face = on && !p.ground ? (p.vx < -1.5 ? -1 : p.vx > 1.5 ? 1 : s.face) : p.face; flip.scale.x = ease(flip.scale.x, s.face, 18);
        if (Math.abs(flip.scale.x) < 0.12) flip.scale.x = 0.12 * s.face;
        // lean with the rope, or into the run
        const want = on && !p.ground ? Math.atan2(-(a.x - at.x), Math.max(1, a.y - at.y)) * 0.75 : p.ground ? -p.vx * 0.018 : -p.vx * 0.022; s.tilt = ease(s.tilt, want, 12);
        if (p.ground && !s.wasGround) s.squash = 1; if (g.tick - p.bounce < 3) s.squash = 1; s.wasGround = p.ground; s.squash = ease(s.squash, 0, 9);
        root.position.set(at.x, at.y - HH, 0); root.rotation.z = s.tilt; root.scale.set(SIZE * (1 + s.squash * 0.12), SIZE * (1 - s.squash * 0.16), SIZE);
        body.rotation.y = -0.45; J.head.rotation.y = -0.25; J.head.rotation.z = THREE.MathUtils.clamp(Math.sin(p.aim) * 0.35, -0.3, 0.35);
        // legs: stomp on the ground, trail in the air
        const run = p.ground ? Math.min(1, Math.abs(p.vx) / 5) : 0; s.walk += Math.abs(p.vx) * dt * 2.1; s.legs = ease(s.legs, p.ground ? 0 : THREE.MathUtils.clamp(-p.vx * s.face * 0.05 - p.vy * 0.015, -0.9, 0.8), 8);
        const w = Math.sin(s.walk) * 0.75 * run; J.legr.rotation.z = w + s.legs; J.legl.rotation.z = -w + s.legs * 0.6 + (p.ground ? 0 : 0.25); J.bootr.rotation.z = -Math.max(0, w) * 0.4 + (p.ground ? 0 : -0.3); J.bootl.rotation.z = -Math.max(0, -w) * 0.4 + (p.ground ? 0 : -0.2);
        body.position.y = Math.abs(Math.cos(s.walk)) * 0.07 * run; J.torso.rotation.z = p.ground ? Math.sin(time * 2.2) * 0.012 : 0;
        J.small.rotation.z = p.ground ? w * 1.1 : 1.0 + Math.sin(time * 9) * 0.25; J.small.rotation.x = p.ground ? 0.1 : -0.7;
        // big arm: straight at the anchor when hooked, bent and following the aim otherwise
        root.updateMatrixWorld(true); const sh = flip.localToWorld(tip.copy(SHOULDER)), target = a ? Math.atan2(a.y - sh.y, a.x - sh.x) : p.aim, busy = !!p.hook || p.miss > 0;
        const local = Math.atan2(Math.sin(target - s.tilt), Math.cos(target - s.tilt) * s.face); s.bend = ease(s.bend, busy ? 0 : 0.75, busy ? 40 : 8);
        s.arm += wrap(local - s.bend * 0.55 - s.arm) * (1 - Math.exp(-(busy ? 45 : 16) * dt)); J.upper.rotation.z = s.arm; J.fore.rotation.z = s.bend;
        flip.updateMatrixWorld(true); J.fore.localToWorld(tip.set(FORE, 0, 0)); J.fore.localToWorld(end.set(FORE + 1, 0, 0)); const dir = Math.atan2(end.y - tip.y, end.x - tip.x);
        // claw: on the wrist, flying, latched, or shot out and coming back empty
        let reach = 0; if (a) { const n = Math.max(1, Math.round(p.rope / 75 * 60)); reach = on ? 1 : 1 - p.fly / n; end.set(a.x, a.y, 0.1); } else if (p.miss) { reach = Math.sin((p.miss / 14) * Math.PI); end.set(tip.x + Math.cos(p.aim) * 5, tip.y + Math.sin(p.aim) * 5, 0.3); }
        if (reach > 0) {
          d.copy(end).sub(tip); const full = d.length(), len = Math.max(0.01, full * reach - (on ? 0.32 : 0)); d.normalize(); holder.position.copy(tip).addScaledVector(d, len); holder.quaternion.setFromUnitVectors(X, d);
          rope.visible = true; rope.position.copy(tip); rope.quaternion.copy(holder.quaternion); rope.scale.set(len, 1, 1);
        } else { holder.position.copy(tip); holder.rotation.set(0, 0, dir); }
        s.open = ease(s.open, on ? -0.28 : p.hook || p.miss ? 0.5 : 0.1 + Math.sin(time * 3) * 0.05, 30);
        [0, 1, 2].forEach((i) => { const r = (i * 2 * Math.PI) / 3, f = J["finger" + i]; f.quaternion.setFromAxisAngle(d.set(0, Math.sin(r) , Math.cos(r)), s.open); });
        this.belt.set(0, 0.68, 0); body.localToWorld(this.belt); tag.position.set(at.x, at.y + (g.rivet?.holder === p.id ? 3.5 : 2.1), 0.8);
      },
      dispose() { scene.remove(root, holder, rope, tag); tag.material.map.dispose(); tag.material.dispose(); suit.dispose(); },
    };
  };
}
const X = new THREE.Vector3(1, 0, 0), SIZE = 1.2;   // drawn a little larger than the collision box, to read at a distance
