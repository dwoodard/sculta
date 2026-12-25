// Synthesised sound. start() must run inside a click or key press.
export function createAudio() {
  let ctx = null, out, noise, wind, windGain, rumble, muted = false;
  function start() {
    if (ctx) { ctx.resume(); return; }
    ctx = new AudioContext(); out = ctx.createGain(); out.gain.value = muted ? 0 : 0.5; out.connect(ctx.destination);
    noise = ctx.createBuffer(1, ctx.sampleRate * 2, ctx.sampleRate); const d = noise.getChannelData(0); for (let i = 0; i < d.length; i++) d[i] = Math.random() * 2 - 1;
    const loop = (type, f, q) => { const s = ctx.createBufferSource(), b = ctx.createBiquadFilter(), g = ctx.createGain(); s.buffer = noise; s.loop = true; b.type = type; b.frequency.value = f; b.Q.value = q; g.gain.value = 0; s.connect(b).connect(g).connect(out); s.start(); return [b, g]; };
    [wind, windGain] = loop("bandpass", 500, 0.7); [, rumble] = loop("lowpass", 110, 0.5);
  }
  function tone(f0, f1, len, vol, type = "triangle", delay = 0) { if (!ctx) return; const t = ctx.currentTime + delay, o = ctx.createOscillator(), g = ctx.createGain(); o.type = type; o.frequency.setValueAtTime(f0, t); o.frequency.exponentialRampToValueAtTime(f1, t + len); g.gain.setValueAtTime(vol, t); g.gain.exponentialRampToValueAtTime(0.001, t + len); o.connect(g).connect(out); o.start(t); o.stop(t + len); }
  function hiss(f, len, vol) { if (!ctx) return; const t = ctx.currentTime, s = ctx.createBufferSource(), b = ctx.createBiquadFilter(), g = ctx.createGain(); s.buffer = noise; b.type = "bandpass"; b.frequency.value = f; g.gain.setValueAtTime(vol, t); g.gain.exponentialRampToValueAtTime(0.001, t + len); s.connect(b).connect(g).connect(out); s.start(t, Math.random()); s.stop(t + len); }
  const SOUNDS = {
    fire: () => { hiss(2600, 0.12, 0.35); tone(320, 900, 0.09, 0.12, "sawtooth"); }, latch: () => { tone(1250, 820, 0.16, 0.35, "square"); tone(2100, 1900, 0.22, 0.15); }, release: () => hiss(1300, 0.16, 0.25),
    land: () => { tone(130, 50, 0.16, 0.7, "sine"); hiss(300, 0.1, 0.4); }, bounce: () => tone(180, 620, 0.25, 0.45, "sine"), fall: () => tone(600, 90, 0.7, 0.3, "sawtooth"),
    tick: () => tone(1500, 1300, 0.05, 0.2, "square"), boom: () => { hiss(180, 0.7, 1.4); tone(160, 30, 0.6, 0.9, "sine"); }, hot: () => tone(300, 900, 0.18, 0.3, "sawtooth"), pass: () => { tone(700, 1100, 0.12, 0.3); },
    lantern: () => [523, 659, 784].forEach((f, i) => tone(f, f, 0.35, 0.22, "triangle", i * 0.09)), beep: () => tone(440, 440, 0.12, 0.25), go: () => tone(880, 880, 0.4, 0.3), done: () => [523, 659, 784, 1047].forEach((f, i) => tone(f, f, 0.5, 0.28, "triangle", i * 0.12)),
  };
  return {
    start, play: (n) => SOUNDS[n]?.(),
    update(speed, near) { if (!ctx) return; const t = ctx.currentTime; wind.frequency.setTargetAtTime(300 + speed * 60, t, 0.1); windGain.gain.setTargetAtTime(Math.min(0.35, speed * speed * 0.0011), t, 0.1); rumble.gain.setTargetAtTime(near * 1.1, t, 0.2); },
    mute() { muted = !muted; if (ctx) out.gain.setTargetAtTime(muted ? 0 : 0.5, ctx.currentTime, 0.02); return muted; },
  };
}
