/* PART 2 of 3: ORB STATE
   One creature, one simulation. Springs, skin modes, dust, beads and gestures.
   Knows nothing about the DOM: it takes events in points and returns uniforms. */

/* WAVE has no fixed seat. Every screen hands it a stage (see STAGES in app.js) and it travels there:
   at     hovers at a point             float  rides the real surface of the sea
   roll   a planet rolling along an edge, always level with the chosen row
   lap    races around the chosen card  sky    rises and sets along an arc
   pillar a column of liquid out of the sea, as tall as the value */
const COLS = 64, FLOOR = 812;
const TAU = Math.PI * 2;
const clamp = (v, a, b) => Math.max(a, Math.min(b, v)), mix = (a, b, t) => a + (b - a) * t;
const smooth = (a, b, v) => { v = clamp((v - a) / (b - a), 0, 1); return v * v * (3 - 2 * v); };
const hump = (t, a, b) => t <= a || t >= b ? 0 : Math.sin((t - a) / (b - a) * Math.PI) ** 2;   // soft rise and fall
const arc = (t, a, b) => t <= a || t >= b ? 0 : Math.sin((t - a) / (b - a) * Math.PI);         // a throw under gravity
const hold = (t, a, b, r = .15) => smooth(a, a + r, t) * (1 - smooth(b - r, b, t));

class Spring {
  constructor(v, w, z) { this.v = this.t = v; this.d = 0; this.w = w; this.z = z; }
  step(h) { this.d += (-this.w * this.w * (this.v - this.t) - 2 * this.z * this.w * this.d) * h; this.v += this.d * h; }
}

/* Named haptic events, for the app to map to its own engine. */
const HAPTICS = { absorb: [9], land: [10],  detent: [4], chapter: [12, 40, 18], reveal: [16, 60, 10, 50, 30] };

/* The colours of lib/config/theme/app_orb_palette.dart, for Flow, Steady and Restore */
const INKS = ['uDark', 'uMid', 'uHi', 'uWhite', 'uSheen', 'uGlow', 'uFlash', 'uSpill', 'mote'];
const PALETTES = [
  '0F1A05 61A814 B2F557 EBFFBF 809959 73C71F 99E64C 78BE1E BEF56E',
  '1A1005 A86314 F5A157 FFD7BF 997659 C77B1F E6A14C BE6C1E F5AC6E',
  '05151A 148BA8 57DFF5 BFFDFF 599299 1FA2C7 4CC4E6 1EA5BE 6EE4F5'
].map(p => p.split(' ').flatMap(c => [0, 2, 4].map(i => parseInt(c.substr(i, 2), 16) / 255)));
const HUES = [[0, 1], [-52, 1.25], [104, 1.2]];      // the buttons are lime: degrees and saturation that bring them to each mode
function hueMatrix([deg, k]) {
  const a = deg / 360 * TAU, c = Math.cos(a), s = Math.sin(a), L = [.213, .715, .072], S = [[-.213, -.715, .928], [.143, .140, -.283], [-.787, .715, .072]], id = (i, j) => i === j ? 1 : 0;
  const turn = (i, j) => L[j] + c * (id(i, j) - L[j]) + s * S[i][j], sat = (i, j) => L[j] + k * (id(i, j) - L[j]), m = [];
  for (let j = 0; j < 3; j++) for (let i = 0; i < 3; i++) m.push([0, 1, 2].reduce((r, q) => r + sat(i, q) * turn(q, j), 0));
  return m;
}
/* The particles of lib/config/widgets/effects/animated_orb.dart, in orb radii */
const MOTES = (() => {
  let seed = 11; const rnd = () => { seed = seed * 16807 % 2147483647; return (seed - 1) / 2147483646; }, R = 500 * .52 / 3, I = 118, O = 238;
  return Array.from({ length: 48 }, () => { const a = rnd() * TAU, r = Math.sqrt(I * I + rnd() * (O * O - I * I)), sp = (.10 + rnd() * .08) * (.55 + .45 * (I / r) ** 1.5), ph = rnd() * TAU, depth = rnd(); return { a, r: r / R, sp, ph, depth, s: (.7 + depth * 1.6) / R }; });
})();

const IGN = 1.95;        // 001: seconds from black to the moment WAVE lights up
class Orb {
  constructor(emit = () => {}) {
    this.emit = emit;
    this.reduced = false; this.still = false;
    this.screen = 1; this.mode = 0; this.colors = [...PALETTES[0]]; this.hue = [...HUES[0]];
    const S = (v, w, z) => new Spring(v, w, z);
    /* position, size and shape: quick and heavy. look: slower. halo: always a little late. */
    this.s = {
      x: S(220, 21, .58), y: S(240, 21, .58), r: S(96, 12, .55), pr: S(0, 15, .42),
      sv: S(0, 19, .34), sh: S(0, 19, .34), ex: S(0, 17, .3), ey: S(0, 17, .3),
      birth: S(0, 16, 1), light: S(1, 9, .8), halo: S(1, 4.6, .8), room: S(0, 5, 1), press: S(0, 14, .7), calm: S(0, 5, 1),
      level: S(1040, 3.2, .75), pool: S(0, 4, 1), pil: S(0, 8, .7), storm: S(0, 5, .9), glass: S(0, 3, 1)
    };
    this.P = { mode: 'at', x: 220, y: 240, r: 96 }; this.sel = { x: 220, y: 480, w: 408, h: 62 }; this.fly = null;
    this.sea = new Float32Array(COLS); this.seaV = new Float32Array(COLS); this.seaOut = new Float32Array(COLS); this.blobs = []; this.lapU = 0; this.under = false; this.shove = null;
    /* skin modes 2..5: a droplet's own resonances, higher modes ring faster and die sooner */
    this.modes = [2, 3, 4, 5].map(n => ({ n, a: 0, b: 0, da: 0, db: 0, w: 8.2 * Math.sqrt(n * (n - 1) * (n + 2) / 8), c: 1.5 + n * 1.15 }));
    this.time = 0; this.life = 0; this.pulse = 0; this.moteP = 0; this.spin = 0; this.spinV = 0; this.shellV = 0;
    this.swayP = 0; this.repP = 0; this.interest = null;
    this.beads = []; this.parts = []; this.queue = []; this.g = null; this.live = {};
    this.ring = 0; this.rips = []; this.level = 0; this.nextIdle = 8; this.idle = null; this.tilt = [0, 0]; this.intro = null;
    let seed = 7; const rnd = () => (seed = seed * 16807 % 2147483647) / 2147483647;
    this.rnd = rnd;
    this.cx = 220; this.cy = 240; this.cvx = 0; this.cvy = 0;
  }

  /* ---------- events in ---------- */
  get quiet() { return [23, 24, 28, 29, 30].includes(this.screen); }
  get R() { return this.s.r.v; }

  /* P: the stage. kind: how it gets there. */
  go(n, P, kind) {
    this.form = this.cut = null;
    this.flush(); this.screen = n; this.live = {}; this.g = null; this.idle = null; this.interest = null;
    this.travel(P, kind);
    if (n >= 38) { this.ring = 0; this.rips = []; }
    if (n === 11) this.play('stretch', .8);
    if (n === 2) this.look(220, 260, 1.8);
    this.nextIdle = 5 + this.rnd() * 5;
  }

  /* the page under it changed size: it stays where it is on the phone */
  moved(q, dx, dy) {
    const s = this.s, X = v => v * q + dx, Y = v => v * q + dy; for (const [p, f] of [[s.x, X], [s.y, Y], [s.r, v => v * q]]) { p.v = f(p.v); p.t = f(p.t); p.d *= q; } this.cx = X(this.cx); this.cy = Y(this.cy);
    this.P = { ...this.P, x: X(this.P.x), y: Y(this.P.y), r: this.P.r * q }; if (this.fly) Object.assign(this.fly, { x0: X(this.fly.x0), y0: Y(this.fly.y0), r0: this.fly.r0 * q });
    for (const b of [...this.beads, ...this.parts]) for (const [k, f] of [['x0', X], ['x1', X], ['x', X], ['y0', Y], ['y1', Y], ['y', Y]]) if (b[k] != null) b[k] = f(b[k]);
  }
  travel(P, kind = 'leap') {
    const s = this.s; this.P = P; s.level.t = P.level ?? 1040; s.pool.t = (P.level ?? 1040) < 1000 ? 1 : 0; s.pil.t = P.pillar || 0; s.glass.t = P.glass || 0;
    if (P.sel) this.sel = P.sel; if (P.mode === 'lap') this.lapU = .12;
    if (kind === 'stay' || this.reduced) { this.fly = null; if (this.reduced && kind !== 'stay') { const [x, y] = this.place(); s.x.v = this.cx = x; s.y.v = this.cy = y; s.x.d = s.y.d = 0; s.r.v = P.r; s.level.v = s.level.t; } return; }
    const [x, y] = this.place(), d = Math.hypot(x - s.x.v, y - s.y.v);
    if (d < 24) { this.fly = null; if (kind === 'leap') this.kick(0, -230); return; }        // already home: a little hop is enough
    this.fly = { x0: s.x.v, y0: s.y.v, t: 0, dur: ({ leap: .46, swing: .56, dive: .66, calm: .85 }[kind] || .5) + d / 2600, kind, r0: s.r.v };
    if (kind !== 'calm') { this.impulse(Math.atan2(y - s.y.v, x - s.x.v), .05); this.spinV += (x > s.x.v ? 1 : -1) * 3.2; }
  }
  /* the chosen row moved: roll to it, or jump across for a lap */
  select(sel) {
    if (this.P.mode === 'lap' && Math.abs(sel.y - this.sel.y) > 4 && !this.reduced) { this.sel = sel; this.lapU = .12; this.fly = { x0: this.s.x.v, y0: this.s.y.v, t: 0, dur: .42, kind: 'leap', r0: this.s.r.v }; }
    else this.sel = sel;
  }
  /* where the stage puts it right now */
  place() {
    const P = this.P, q = this.sel;
    switch (P.mode) {
      case 'float': return [P.x, this.s.level.v + this.seaAt(P.x) * .9 - P.r * (P.ride ?? .42)];
      case 'roll': return [P.x, clamp(q.y, P.min || 382, 772)];
      case 'sky': { const v = clamp(P.v, 0, 1); return [54 + 332 * v, P.y - Math.sin(v * Math.PI) * P.h]; }
      case 'pillar': return [P.x, mix(P.lo, P.hi, this.live.v ?? .5)];
      case 'lap': {
        const m = 5, w = q.w + m * 2, h = q.h + m * 2, per = 2 * (w + h); let u = ((this.lapU % 1) + 1) % 1 * per; const L = q.x - w / 2, T = q.y - h / 2;
        if (u < w) return [L + u, T]; u -= w; if (u < h) return [L + w, T + u]; u -= h; if (u < w) return [L + w - u, T + h]; return [L, T + h - (u - w)];
      }
      default: return [P.x, P.y];
    }
  }
  /* ---------- the sea: a real one-dimensional wave, 64 columns wide ---------- */
  seaAt(x) { const u = clamp(x / 440, 0, 1) * (COLS - 1), i = Math.floor(u), f = u - i; return mix(this.seaOut[i], this.seaOut[Math.min(COLS - 1, i + 1)], f); }
  push1(x, wpt, v) { const c = x / 440 * (COLS - 1), w = Math.max(1.2, wpt / 440 * COLS); for (let i = 0; i < COLS; i++) this.seaV[i] += v * Math.exp(-(((i - c) / w) ** 2)); }
  splash(x, power, r) {
    if (this.reduced || this.s.pool.v < .4 || this.quiet) return; const k = clamp(power / 700, .25, 1.6); this.push1(x, r * .7, 330 * k);
    for (let i = 0; i < 5 + 9 * k; i++) { const a = (this.rnd() - .5) * 1.5; this.blobs.push({ x: x + a * r * .8, y: this.s.level.v - 4, vx: a * 190 * k, vy: -(150 + this.rnd() * 360) * k, r: 2.2 + this.rnd() * 5.5 * k }); }
    this.emit('splash');
  }
  stepSea(h) {
    const s = this.s, L = s.level.v, H = this.sea, V = this.seaV, n = COLS, t = this.time, st = s.storm.v, gl = 1 - s.glass.v * .9, calm = 1 - s.calm.v * .75;
    const c2 = 760, kh = 7, dm = 1.15 + s.glass.v * 2;
    for (let i = 0; i < n; i++) { const a = H[Math.max(0, i - 1)], b = H[Math.min(n - 1, i + 1)]; V[i] += (c2 * (a + b - 2 * H[i]) - kh * H[i] - dm * V[i]) * h; }
    for (let i = 0; i < n; i++) {
      H[i] = clamp(H[i] + V[i] * h, -70, 70); const x = i / n;
      const amb = (Math.sin(x * 7 + t * .9) * 2.6 + Math.sin(x * 13 - t * 1.35) * 1.5) * gl * calm;
      const rough = st > .01 ? st * (Math.sin(x * 23 + t * 7.1) * 12 + Math.sin(x * 37 - t * 9.3) * 8 + Math.sin(x * 11 + t * 4.7) * 14) : 0;
      this.seaOut[i] = -(H[i] + amb + rough) * (this.reduced ? .25 : 1);
    }
    /* the orb and the sea move each other */
    const x = s.x.v, y = s.y.v, r = s.r.v, top = L + this.seaAt(x), dip = clamp((y + r - top) / r, 0, 1);
    if (dip > 0 && dip < 1.9 && s.pool.v > .5) this.push1(x, r * .6, -clamp(s.y.d, -900, 900) * h * 1.5);
    const under = y + r * .25 > top; if (under !== this.under) { if (Math.abs(s.y.d) > 170) this.splash(x, Math.abs(s.y.d), Math.min(r, 90)); this.under = under; }
    this.blobs = this.blobs.filter(b => { b.vy += 1250 * h; b.x += b.vx * h; b.y += b.vy * h; if (b.vy > 0 && b.y > L + this.seaAt(b.x)) { if (s.pool.v > .4) this.push1(b.x, 7, -b.r * 5); return false; } return b.y < 1000; });
    if (this.blobs.length > 90) this.blobs.splice(0, this.blobs.length - 90);
  }

  /* 001: one mote, then many, then a light goes on */
  ignite() {
    this.intro = 0; this.spinV = 0; const s = this.s;
    s.birth.v = s.birth.t = 0; s.light.v = 1; s.halo.v = 0; s.r.v = 4;
    s.level.v = 1040;
  }
  skipIntro() { if (this.intro !== null && this.intro < IGN - .06) this.intro = IGN - .06; }

  look(x, y, secs = .9) { if (this.calm) return;
    this.interest = { x, y, until: this.time + secs };
  }
  aim(x, y) { const dx = x - this.s.x.v, dy = y - this.s.y.v, l = Math.hypot(dx, dy) || 1, k = .36 * smooth(0, 70, l); return [dx / l * k, dy / l * k]; }

  /* push the skin at an angle: a real impulse, shared between its resonances */
  impulse(ang, k, vol = 1) { if (this.calm) return;
    if (this.reduced) return; k *= 1 - this.s.calm.v * .75;
    for (const m of this.modes) { const f = k * vol * m.w * [.62, .5, .36, .26][m.n - 2]; m.da -= f * Math.cos(m.n * ang); m.db -= f * Math.sin(m.n * ang); }
  }
  kick() {}
  /* a ring of light leaves it: something landed */
  ripple(k = .3, v = 3.2) { if (this.calm || this.screen >= 38) return; if (!this.reduced) { this.rips.push({ r: 1, a: k, v }); if (this.rips.length > 2) this.rips.shift(); } }
  after(t, fn) { this.queue.push({ at: this.time + t, fn }); }
  flush() { const q = this.queue; this.queue = []; q.forEach(e => e.fn(true)); this.beads = this.beads.filter(b => b.keep); }

  /* The physical sentence: notice, reach, absorb, change.
     how: absorb | release | reject | curve | hush */
  /* on the welcome and the questions WAVE keeps still: it breathes and swirls inside, and brightens a touch when you answer */
  get calm() { return this.screen < 37 && !this.part; }
  answer(x, y, { how = 'absorb', apply = () => {}, react = null, arg = null, sat = -1 } = {}) {
    this.flush(); if (this.away || this.calm) { apply(); if (!this.away) this.s.light.d += 1.2; this.emit(how === 'release' ? 'release' : 'absorb'); return; }      // nobody on screen to catch it
    this.look(x, y, .75, true);
    if (this.reduced || how === 'hush') {                       // same quiet nod for every answer
      this.after(.12, late => { apply(); if (!late) { this.play(this.reduced && react ? react : 'hush', 0, arg); if (how !== 'hush') this.emit('absorb'); } });
      return;
    }
    if (how === 'release') {
      apply(); this.emit('release');
      this.beads.push({ x0: this.s.x.v, y0: this.s.y.v, x1: x, y1: y, t: 0, dur: .3, mode: 'out', size: 13, trail: [], bend: (this.rnd() - .5) * 60 });
      const a = Math.atan2(y - this.s.y.v, x - this.s.x.v); this.impulse(a, -.05);
      return;
    }
    const soft = this.quiet ? .5 : 1;
    const bead = { x0: x, y0: y, t: -.06, dur: .235, mode: how, size: 17 * (.6 + .4 * soft), soft, trail: [], bend: (x < 220 ? -1 : 1) * (26 + this.rnd() * 26), sat };
    this.beads.push(bead);
    if (how === 'absorb' && !this.quiet) this.after(.13, late => { if (!late) this.kick(clamp((x - this.s.x.v) * .7, -90, 90), -330); });      // it hops up to catch it
    bead.hit = () => {
      const a = Math.atan2(bead.y - this.s.y.v, bead.x - this.s.x.v);
      if (how === 'absorb') {
        this.impulse(a, .06 * soft); this.kick(0, 170 * soft); this.s.sv.d -= 3.4 * soft; this.ripple(.34 * soft);      // gulp
        this.spinV += (Math.cos(a) > 0 ? -1 : 1) * 1.7 * soft; this.s.light.d += 1.9 * soft;
      } else if (how === 'reject') {                            // stopped at the skin, never gets in
        this.ripple(.2, 2.2);
        this.impulse(a, .05); for (let i = 0; i < 9; i++) { const b = a + (this.rnd() - .5) * 2.4, v = 22 + this.rnd() * 46; this.parts.push({ x: bead.x, y: bead.y, vx: Math.cos(b) * v, vy: Math.sin(b) * v, t: 0, life: .5 + this.rnd() * .35, size: 2.4 + this.rnd() * 2 }); }
      }
      this.emit(how === 'absorb' ? 'absorb' : 'reject');
    };
    this.after(.36, late => { apply(); if (!late && react) this.play(react, 0, arg); });
  }

  /* light moving between the orb and the interface */
  spark(x, y, toOrb = false, size = 12, dur = .24, delay = 0, done) {
    if (this.reduced) { done && this.after(.05, done); return; }
    const b = toOrb ? { x0: x, y0: y, mode: 'feed' } : { x0: null, x1: x, y1: y, mode: 'out' };
    this.beads.push(Object.assign(b, { t: -delay, dur, size, trail: [], bend: (this.rnd() - .5) * 40, hit: done, keep: true }));
  }

  /* gathers itself, then leads the transition */
  lead(x, y, back) {
    if (this.calm || this.screen >= 38) return;
    this.s.r.d -= this.reduced ? 0 : 55; this.s.light.d += 2.2;
    if (back) { this.after(.06, () => { this.impulse(Math.PI / 2, -.03); this.spinV -= 1.2; }); return; }
    this.spark(x, y, true, 20, .17, 0, () => { this.impulse(Math.PI / 2, .055); this.kick(0, -55); this.spinV += 1.2; });
  }

  letter(add) { if (this.calm) return;
    if (this.screen === 4) { this.s.light.d += add ? .35 : -.3; return; }
    if (add) { this.s.pr.d += this.reduced ? 0 : 1.15; this.s.light.d += 1.5; this.impulse(Math.PI / 2 + (this.rnd() - .5), .02); }
    else { this.s.pr.d -= this.reduced ? 0 : .9; this.s.light.d -= 1.1; if (!this.reduced) this.beads.push({ x0: this.s.x.v, y0: this.s.y.v, x1: 220 + (this.rnd() - .5) * 120, y1: 400, t: 0, dur: .32, mode: 'out', size: 8, trail: [], bend: 0 }); }
  }

  /* sliders and wheels are wired live: v is 0..1, dv its change */
  slide(kind, v, dv, x, y) {
    const L = this.live; L.kind = kind; L.v = v; L.vel = (L.vel || 0) + dv; L.at = this.time;
    if (x != null) this.look(x, y, .8);
    if (kind === 'pushups') this.repP += Math.min(.5, Math.abs(dv) * 9) * Math.PI;
    if (kind === 'pain' || this.reduced) return;
    const k = clamp(dv, -.12, .12);
    if (kind === 'born') this.spinV += clamp(dv, -1, 1) * 2.4;
    else if (kind !== 'weight') { this.spinV += k * 14; this.impulse(k > 0 ? 0 : Math.PI, Math.abs(k) * .5); this.kick(k * 160, 0); }
  }

  /* ---------- gestures: short directions, always played through the springs ---------- */
  play(name, delay = 0, arg = null) { if (this.calm) return; const f = GESTURES[name]; if (f) this.g = { f, t: -delay, arg, name, mem: {} }; }

  /* ---------- time ---------- */
  tick(dt) {
    if (this.still) return; dt = Math.min(dt, .05);
    const n = Math.max(1, Math.ceil(dt / .0084)); for (let i = 0; i < n; i++) this.step(dt / n);
  }
  step(h) {
    this.time += h; this.life += h;
    const s = this.s, L = this.live, n = this.screen;
    if (this.queue.length) { const due = this.queue.filter(e => e.at <= this.time); if (due.length) { this.queue = this.queue.filter(e => e.at > this.time); due.forEach(e => e.fn()); } }
    const calmT = { 4: .55, 23: .7, 24: .55 + .45 * (L.kind === 'pain' ? L.v : .5), 28: .55, 29: .92, 30: .92, 10: .3 }[n] || 0;
    s.calm.t = calmT; const calm = s.calm.v, lively = 1 - calm;

    /* the clock, the breath and the colours of the app's orb */
    const speak = this.speak; if (!this.reduced) { this.pulse = (this.pulse + h) % 3600; this.moteP += h * (1 + 1.5 * speak); }
    const breath = .035 * Math.sin(this.pulse * 2.1) + .05 * speak * Math.sin(this.pulse * 9) * Math.sin(this.pulse * 3.7), ease = 1 - Math.exp(-h * 5);
    PALETTES[this.mode].forEach((v, i) => { this.colors[i] += (v - this.colors[i]) * ease; }); HUES[this.mode].forEach((v, i) => { this.hue[i] += (v - this.hue[i]) * ease; });

    /* gesture */
    const G = { x: 0, y: 0, sv: 0, r: 0, light: 0, energy: 0, dens: 0, chop: 0, hx: null, hy: 0, hs: 0, flare: 0, tempo: 0, gloss: 0, sun: 0, recomp: 0, order: 0, warm: 0, dspeed: 0, still: 0, fast: 0, calmskin: 0, open: 0 };
    if (this.g) { this.g.t += h; if (this.g.t > 0 && this.g.f(this.g.t, G, this, this.g.arg, this.g.mem) === false) this.g = null; }
    else if (this.idle && !this.fly) { this.idle.t += h; if (this.idle.f(this.idle.t, G, this) === false) this.idle = null; }
    if (!this.g && !this.idle && !this.fly && false && this.intro === null && (this.nextIdle -= h) < 0) {
      this.nextIdle = 6 + this.rnd() * 8; const k = this.quiet ? 2 : Math.floor(this.rnd() * 4);
      this.idle = { t: 0, f: IDLE[k] }; if (k === 0) this.spinV += (this.rnd() < .5 ? -1 : 1) * 1.6; if (k === 1) this.impulse(this.rnd() * TAU, .03);
    }

    /* live sliders */
    let ly = 0, lsv = 0, lheat = 0; L.vel = (L.vel || 0) * Math.exp(-h * 7);
    if (L.kind === 'height') lsv = (L.v - .5) * .62;
    if (L.kind === 'pushups') {
      const deep = .55 + L.v * .5; this.repS = (this.repS || 0) + (this.repP - (this.repS || 0)) * Math.min(1, h * 9);
      const d = Math.sin(this.repS) ** 2; ly = d * 11 * deep; lsv = -d * .19 * deep; lheat = L.v;
    }
    this.swayP += h * TAU * (L.kind === 'weight' ? .55 + L.v * 1.7 : 0) * .55;
    const surge = clamp(Math.abs(L.vel) * 2.2, 0, .5) * (L.kind === 'pain' ? 0 : 1);

    const M = { light: 0, y: 0, room: 0, halo: 1 };
    if (n === 37) { M.light = .25; M.halo = 1.3; M.room = 1; }

    /* where it is: the stage, then the flight, then whatever it is acting out */
    const fx = this.reduced ? 0 : 1, P = this.P, big = clamp(s.r.v / 34, .8, 1.45);
    if (P.mode === 'lap') { const per = 2 * (this.sel.w + this.sel.h); this.lapU += h * (P.speed || 220) * (this.reduced ? 0 : 1) / per; }
    let [px, py] = this.place(), pr = P.r, stiff = P.mode === 'lap' ? 42 : P.mode === 'roll' ? 10.5 : P.mode === 'float' ? 15 : 17, zeta = P.mode === 'lap' ? 1 : P.mode === 'roll' ? .55 : .6;
    if (P.mode === 'at' || P.mode === 'sky' || P.mode === 'roll' || n === 9) {     // never parked: it hovers, or swings like a pendulum
      this.swayP += h * TAU * (n === 9 && L.v != null ? .16 + L.v * .5 : .1); const a = this.swayP, k = (P.sway ?? 7) * lively * fx;
      px += Math.sin(a) * k; py += (n === 9 ? -Math.cos(a * 2) * k * .22 : Math.sin(a * 1.7 + 1) * k * .8);
    }
    if (this.fly) {
      const f = this.fly; f.t += h; const p = clamp(f.t / f.dur, 0, 1), e = p < .5 ? 4 * p * p * p : 1 - (-2 * p + 2) ** 3 / 2, hop = Math.sin(p * Math.PI), dx = px - f.x0, dy = py - f.y0, dist = Math.hypot(dx, dy);
      let x = f.x0 + dx * e, y = f.y0 + dy * e;
      if (f.kind === 'leap') y -= (40 + dist * .28) * hop;
      if (f.kind === 'swing') { x += (dx > 0 ? -1 : 1) * (50 + dist * .22) * hop; y -= 26 * hop; }
      if (f.kind === 'dive') { const deep = 1000; if (p < .46) { const q = (p / .46) ** 2; x = f.x0 + dx * .4 * q; y = mix(f.y0, deep, q) - 60 * Math.sin(p / .46 * Math.PI) * (1 - q); } else { const q = 1 - (1 - (p - .46) / .54) ** 3; x = f.x0 + dx * (.4 + .6 * q); y = mix(deep, py, q) - 46 * Math.sin(q * Math.PI); } }
      px = x; py = y; pr = mix(f.r0, P.r, e) * (1 - (f.kind === 'calm' ? .1 : .34) * hop); stiff = 40; zeta = .92;
      if (p >= 1) { this.fly = null; if (f.kind !== 'calm') { this.s.sv.d -= 1.8; this.emit('land'); } }
    }
    let stir = 0; if (this.part && !this.reduced) {              // one long glide: it leaves gently, bends a little on the way, and eases to a stop
      const q = this.part; q.t += h; const at = Math.max(0, q.t), u = 3.7 * at, f = (1 + u + u * u / 3) * Math.exp(-u), side = f * (1 - f) * .62 * q.w; px = q.x + q.dx * f - q.dy * side; py = q.y + q.dy * f + q.dx * side; pr = mix(q.r, q.r * q.z, f); stir = Math.exp(-1.1 * at) * (1 - Math.exp(-2.5 * at));
    }
    let gx = G.x, gy = G.y;
    this.acting = !!G.at;
    if (G.at) { px = mix(px, G.at[0], G.at[2] ?? 1); py = mix(py, G.at[1], G.at[2] ?? 1); if (G.at[3]) pr = G.at[3]; stiff = 46; zeta = .95; gx = gy = 0; }
    const mv = 0;                       /* it never sways, hops or leans: it travels, stops, and only its inside is alive */
    if (mv === 0) { stiff = this.part ? 60 : this.fly ? 40 : 14; zeta = 1; } s.x.t = px + mv * gx; s.y.t = py + mv * (gy + ly + M.y);
    s.x.w = s.y.w = G.fast ? 44 : stiff; s.x.z = s.y.z = G.fast ? .8 : zeta;
    if (P.mode === 'roll' && !this.fly && !G.at) this.spin += s.y.d / Math.max(30, s.r.v) * h * (P.x > 220 ? -1 : 1);
    s.pr.t = fx * (G.r + breath + this.level * .10);
    s.r.t = pr; s.r.w = this.intro !== null ? 4.5 : this.fly || G.at ? 24 : 12; s.sv.t = fx * (G.sv + lsv); s.sh.t = 0;
    s.storm.t = fx * (G.storm || 0) + stir * .8 + this.level * .5;

    /* speed stretches it like a comet */
    let ex = 0, ey = 0; const sp = Math.hypot(s.x.d, s.y.d);
    if (sp > 60) { const m = Math.min(this.part ? .13 : .34, (sp - 60) / 3400) / sp; ex = s.x.d * m; ey = s.y.d * m; }
    s.ex.t = fx * ex; s.ey.t = fx * ey;

    /* how it looks */
    s.light.t = 1 + M.light + G.light + s.press.v * .2 + surge * .5 + lheat * .12; s.halo.t = M.halo;
    s.room.t = M.room + clamp(s.light.v - 1.25, 0, .6) * .45;

    const F = this.form;
    for (const k in s) s[k].step(h);

    /* birth: many motes fall together and the light goes on */
    if (this.away && this.lit) this.intro = null;
    if (this.away && n > 1 && n < 37 && s.birth.v < .03) { s.y.v = s.y.t = this.cy = this.P.y = -400; s.y.d = 0; }
    if (this.intro !== null) {
      this.intro += h; const t = this.intro;
      if (t < IGN) { s.birth.v = s.birth.t = s.birth.d = 0; s.halo.v = 0; s.r.v = 5; s.r.d = 0; s.pr.v = s.pr.d = 0; }
      else {
        if (!this.lit) { this.lit = true; s.birth.t = 1; s.light.v = 1.7; s.halo.v = 2.6; this.spinV = 5.5; this.emit('ignite'); }
        const q = clamp((t - IGN) / 1.25, 0, 1), k = 1 - (1 - q) ** 4; s.birth.v = smooth(0, .22, t - IGN); s.birth.d = 0; s.r.v = 7 + (s.r.t - 7) * k; s.r.d = 0;   // it swells once and stays: no bounce
      }
      if (t > IGN + 2.1) this.intro = null;
    } else if (F) {                                  // after a section: something else plays first, then it becomes WAVE (arrive.js)
      F.t += h; const q = F.t - F.on; if (q >= 0 && !F.lit) { F.lit = true; s.light.v = 1.5; s.halo.v = F.from < .5 ? 1.7 : 1; this.spinV += 3.2; }
      s.birth.t = 1; s.birth.v = smooth(0, F.fade, q); s.birth.d = 0; if (q < F.grow + .1) { s.r.v = F.r * mix(F.from, 1, 1 - (1 - clamp(q / F.grow, 0, 1)) ** 3); s.r.d = 0; }
    } else s.birth.t = this.away ? 0 : 1;            // away: between replies WAVE is not on screen

    /* skin */
    this.shellV *= Math.exp(-h * 2.6); this.spinV += (.07 * lively - this.spinV) * h * .62; this.spin += (this.spinV) * h;
    for (const m of this.modes) {
      const c = m.c * (1 + calm * 1.2);
      m.da += (-m.w * m.w * m.a - 2 * c * m.da) * h; m.db += (-m.w * m.w * m.b - 2 * c * m.db) * h; m.a += m.da * h; m.b += m.db * h;
      const q = m.n * this.shellV * h, co = Math.cos(q), si = Math.sin(q); [m.a, m.b] = [m.a * co - m.b * si, m.a * si + m.b * co]; [m.da, m.db] = [m.da * co - m.db * si, m.da * si + m.db * co];
    }
    if (this.ring > 0) { this.ring += h * (8 + this.ring * 2.4); if (this.ring > 34) this.ring = 0; }

    for (const q of this.rips) { q.v *= Math.exp(-h * 1.7); q.r += q.v * h; q.a *= Math.exp(-h * 3.1); } this.rips = this.rips.filter(q => q.a > .012);
    this.stepDust(h); this.stepSea(h); this.stepBeads(h);
  }

  stepDust(h) {
    const s = this.s, ax = (s.x.v - this.cx) * 46 - this.cvx * 9, ay = (s.y.v - this.cy) * 46 - this.cvy * 9;
    this.cvx += ax * h; this.cvy += ay * h; this.cx += this.cvx * h; this.cy += this.cvy * h;     // dust is dragged, never glued
  }
  stepBeads(h) {
    const ox = this.s.x.v, oy = this.s.y.v, R = this.R;
    this.beads = this.beads.filter(b => {
      b.t += h; if (b.t < 0) return true; const p = clamp(b.t / b.dur, 0, 1), e = b.mode === 'out' ? 1 - (1 - p) ** 2.2 : p * p * (1.6 - .6 * p);
      if (b.x0 == null) { b.x0 = ox; b.y0 = oy; }
      let x1 = b.x1, y1 = b.y1;
      if (b.mode === 'absorb' || b.mode === 'feed') { const a = Math.atan2(b.y0 - oy, b.x0 - ox); x1 = ox + Math.cos(a) * R * .82; y1 = oy + Math.sin(a) * R * .82; }
      if (b.mode === 'reject') { const a = Math.atan2(b.y0 - oy, b.x0 - ox); x1 = ox + Math.cos(a) * R * 1.12; y1 = oy + Math.sin(a) * R * 1.12; }
      if (b.mode === 'curve') { const sd = b.x0 < 220 ? -1 : 1; x1 = ox + sd * (R + 90); y1 = oy - R * .7; }
      const mx = (b.x0 + x1) / 2 + b.bend, my = (b.y0 + y1) / 2, u = 1 - e;
      b.x = u * u * b.x0 + 2 * u * e * (b.mode === 'curve' ? ox + (b.x0 < 220 ? -1 : 1) * R * .5 : mx) + e * e * x1; b.y = u * u * b.y0 + 2 * u * e * (b.mode === 'curve' ? oy - R * 1.2 : my) + e * e * y1;
      b.fade = b.mode === 'out' ? 1 - smooth(.65, 1, p) : b.mode === 'curve' ? 1 - smooth(.6, 1, p) : 1;
      b.trail.push(b.x, b.y); if (b.trail.length > 28) b.trail.splice(0, 2);
      if (p >= 1) { b.hit && b.hit(); return false; } return true;
    });
    this.parts = this.parts.filter(q => { q.t += h; q.vx *= Math.exp(-h * 3); q.vy = q.vy * Math.exp(-h * 3) + 14 * h; q.x += q.vx * h; q.y += q.vy * h; return q.t < q.life; });
  }
  /* ---------- what the painter sees ---------- */
  get speak() { return clamp(this.level, 0, 1); }
  frame() {
    const s = this.s, g = k => s[k].v, R = Math.max(1, g('r') * (1 + g('pr'))), t = this.pulse, here = clamp(g('birth'), 0, 1) * (this.cut ? this.cut.k : 1);
    const lit = clamp(g('light'), .55, 1.7), since = this.intro === null ? 9 : this.intro - IGN, ink = i => this.colors.slice(i * 3, i * 3 + 3);
    const u = {
      uOrb: [g('x'), g('y'), R, clamp(g('birth'), 0, 1)],
      uPulse: [t, (.9 + .1 * Math.sin(t * 1.3) + .25 * this.speak) * lit, this.speak, since > 0 ? Math.exp(-since * 4) * .9 : 0],
      uHalo: [Math.max(0, g('halo')) * (this.cut ? this.cut.k * (.45 + .55 * this.cut.k) : 1), lit, Math.max(0, g('room')), this.ring],
      uRip: [this.rips[0]?.r || 0, this.rips[0]?.a || 0, this.rips[1]?.r || 0, this.rips[1]?.a || 0],
      uFill: this.cut ? [this.cut.y, 1, this.cut.s, this.cut.t] : [0, 0, 0, 0],
      uPool: [g('level'), clamp(g('pool'), 0, 1), Math.max(0, g('pil')), .9 + (g('light') - 1) * .8],
      uHue: hueMatrix(this.hue)
    };
    INKS.forEach((name, i) => { if (name !== 'mote') u[name] = ink(i); });
    let d = []; const under = d, add = (x, y, size, soft, a, c = [.62, .80, .30]) => d.push(x, y, size, soft, c[0] * a, c[1] * a, c[2] * a, 0);
    const seenAt = clamp((since - .15) / 1, 0, 1) * here * (this.away ? 0 : 1), mote = ink(INKS.indexOf('mote'));
    if (seenAt > .01) for (const q of MOTES) { const a = q.a + this.moteP * q.sp; add(this.cx + Math.cos(a) * q.r * R, this.cy + Math.sin(a) * q.r * .8 * R, q.s * R * 2 + .4, 0, clamp((.18 + .30 * q.depth + .30 * (.5 + .5 * Math.sin(t * 2 + q.ph))) * seenAt * (.75 + .35 * this.speak), 0, 1), mote); }
    for (const b of this.blobs) under.push(b.x, b.y, b.r * 2, 2, 1, 1, 1, 1);
    d = [];                                                                                   // everything below flies over the interface
    const seen = (x, y) => this.cut ? smooth(86, 98, Math.hypot(x - 220, y - 330)) : 1;            // 037: a dot is gone the moment it is inside the ball
    for (const b of this.beads) {
      if (b.t < 0 || b.x == null) continue; const n = b.trail.length / 2;
      for (let i = 1; i < n; i++) for (let j = 0; j < 3; j++) { const q = (i - 1 + j / 3) / n, f = j / 3, x = mix(b.trail[i * 2 - 2], b.trail[i * 2], f), y = mix(b.trail[i * 2 - 1], b.trail[i * 2 + 1], f); add(x, y, b.size * (.35 + .5 * q), 1, .12 * q * b.fade * seen(x, y), [.6, 1, .2]); }
      add(b.x, b.y, b.size, 1, b.fade * seen(b.x, b.y), [.86, 1, .55]);
    }
    for (const q of this.parts) add(q.x, q.y, q.size * 2.4, 1, (1 - q.t / q.life) * .7, [.75, 1, .4]);
    if (this.away && g('birth') < .5) under.length = 0;                                        // nobody here, so no dust either
    return { u, dots: under, over: d, sea: this.seaOut };
  }
}

/* WAVE outside the main canvas: one that rests at a point, and one that lives in a canvas of its own for as long as that is on the page */
function orbAt(x, y, r, mode = 0) {
  const o = new Orb(), s = o.s; o.screen = 38; o.mode = mode; o.colors = [...PALETTES[mode]]; o.P = { mode: 'at', x, y, r, sway: 0 };
  s.x.v = o.cx = x; s.y.v = o.cy = y; s.r.v = r; s.birth.v = 1; return o;
}
function aloneOrb(canvas, size, r, still) {
  const paint = new OrbRenderer(canvas), o = orbAt(size / 2, size / 2, r); if (paint.dead) return; o.reduced = still; let last = 0;
  const run = now => { if (!canvas.isConnected) { paint.gl.getExtension('WEBGL_lose_context')?.loseContext(); return; } o.tick((now - last) / 1000 || 0); last = now; paint.resize(size, size, canvas.getBoundingClientRect().width / size || 1); paint.draw([o.frame()]); if (!still) requestAnimationFrame(run); }; requestAnimationFrame(run);
}

/* how each voice speaks, as light over time */
function speak(voice, t) {
  const at = (c, a, w) => a * Math.exp(-(((t - c) / w) ** 2)); let v = 0;
  if (voice === 'Motivating') for (const [c, a] of [[.1, .8], [.26, .55], [.42, .9], [.72, .6], [.86, .6], [1.02, 1.25]]) v += at(c, a, .045);
  if (voice === 'Data Driven') for (let i = 0; i < 8; i++) v += at(.1 + i * .17, .62, .026);
  if (voice === 'Supportive') for (const [c, a] of [[.35, .7], [1.0, .85], [1.7, .6]]) v += at(c, a, .22);
  if (voice === 'Minimal') v += at(.22, 1, .09);
  return v;
}

/* t seconds, G offsets, o the orb, a argument, k memory. Return false when finished. */
const GESTURES = {
  hush: (t, G) => { G.light = hump(t, 0, 1.1) * .09; return t < 1.1; },
  /* small, readable moods */
  nod: (t, G) => { G.fast = 1; G.y = 9 * hump(t, 0, .3) + 6 * hump(t, .32, .6); G.sv = -.07 * hump(t, .05, .3) - .05 * hump(t, .37, .6); G.light = .1 * hump(t, 0, .7); return t < .7; },
  shake: (t, G) => { G.fast = 1; const e = hold(t, 0, .85, .12); G.x = Math.sin(t * 22) * 10 * e; G.hx = Math.sin(t * 22 + .6) * .3 * e; G.hy = 0; return t < .85; },          // no, never
  happy: (t, G, o, a, k) => { G.fast = 1; for (const [c, h] of [[.02, 16], [.42, 10]]) { G.y -= h * arc(t, c, c + .38); G.sv += .09 * arc(t, c, c + .38) - .15 * Math.exp(-(((t - c - .4) / .05) ** 2)); } G.light = .22 * hump(t, 0, .9); if (!k.s && t > .4) { k.s = 1; o.ripple(.24); } return t < 1; },
  chew: (t, G) => { G.fast = 1; const e = hold(t, 0, 1.05, .1); G.sv = -.13 * Math.abs(Math.sin(t * 9)) * e; G.x = Math.sin(t * 9) * 3 * e; G.warm = .16 * hump(t, 0, 1.2); G.light = .12 * hump(t, .7, 1.4); return t < 1.4; },            // tastes it
  yawn: (t, G) => { G.sv = .20 * hump(t, .1, 1.5); G.r = .07 * hump(t, .1, 1.5); G.y = -5 * hump(t, .1, 1.5) + 5 * hold(t, 1.5, 2.6, .4); G.light = -.16 * hold(t, 1, 2.7, .5); G.hs = .10 * hump(t, .1, 1.5); G.tempo = -.4; return t < 2.7; },
  tick: (t, G) => { G.fast = 1; G.y = -11 * arc(t, 0, .32); G.sv = -.11 * Math.exp(-(((t - .34) / .05) ** 2)); return t < .5; },
  dip: (t, G) => { G.y = 7 * hump(t, 0, .45); G.light = -.08 * hump(t, 0, .5); return t < .5; },
  turn: (t, G, o, n, k) => { if (!k.s) { k.s = 1; o.spinV += 5 * n; } G.x = Math.sin(t * TAU / .9) * 9 * hold(t, 0, .9 * n, .15); G.y = -Math.abs(Math.sin(t * TAU / .9)) * 5 * hold(t, 0, .9 * n, .15); G.dspeed = 3 * hold(t, 0, .9 * n, .2); return t < .9 * n; },
  soft: (t, G) => { G.light = hump(t, 0, .9) * .16; G.r = hump(t, 0, .9) * .045; return t < .9; },
  exhale: (t, G) => { G.r = hump(t, 0, 2.2) * .1; G.still = hold(t, .5, 2); G.light = -.05 * hump(t, 0, 2.2); return t < 2.2; },
  stretch: (t, G) => { G.sun = hold(t, 0, 1.5, .4) * .5; G.sv = hump(t, .15, 1.05) * .26 - hump(t, 0, .3) * .08; G.y = -hump(t, .15, 1.05) * 7; G.light = hump(t, .1, 1.2) * .16; return t < 1.5; },
  proud: (t, G) => { G.light = hold(t, 0, 1.5, .25) * .26; G.r = hold(t, 0, 1.5, .25) * .06; G.still = hold(t, .1, 1.5); G.calmskin = 1; return t < 1.5; },
  /* 003 */
  'Lose Fat': (t, G, o, a, k) => { if (!k.s) { k.s = 1; o.spinV += 6; } G.r = -.15 * hold(t, 0, .95, .14) - .05 * hump(t, .15, .4); G.tempo = 3 * hold(t, 0, 1); G.light = .22 * hump(t, 0, .8); G.dspeed = 3 * hold(t, 0, 1); return t < 1; },
  'Gain Muscle': (t, G) => { G.y = 7 * hold(t, 0, .8, .2); G.r = .17 * hold(t, .08, 1.35, .28); G.sv = -.12 * hump(t, 0, .5); G.dens = .7 * hold(t, 0, 1.4); G.hs = -.1 * hold(t, 0, 1.4); G.light = .12 * hold(t, .1, 1.3); return t < 1.4; },
  'Recomposition': (t, G, o, a, k) => { if (!k.s) { k.s = 1; o.spinV += 3.4; } const e = hold(t, 0, 1.4, .25); G.x = Math.cos(t * 9) * 6 * e; G.y = Math.sin(t * 9) * 6 * e; G.recomp = .9 * e; G.hx = 0; G.hy = 0; return t < 1.4; },
  'Lifestyle': (t, G) => { G.y = -11 * hump(t, 0, 1.9); G.x = Math.sin(t * 2.6) * 5 * hold(t, 0, 1.9, .4); G.r = .08 * hump(t, 0, 1.9); G.dens = -.35 * hold(t, 0, 1.9, .4); G.gloss = .5 * hump(t, 0, 1.9); return t < 1.9; },
  'Maintain': (t, G, o) => { const e = hold(t, 0, 1.2, .1); for (const m of o.modes) { m.da *= .97; m.db *= .97; } G.hx = 0; G.hy = 0; G.still = e; G.order = .8 * e; G.calmskin = e; G.light = .06 * e; return t < 1.2; },
  /* 005 */
  'Allow': (t, G, o, a, k) => { if (!k.s && t > .1) { k.s = 1; } G.open = hump(t, 0, 1.3); G.r = .07 * hump(t, 0, 1.3); G.light = .28 * hump(t, .3, 1.4); return t < 1.4; },
  'Not now': (t, G) => { G.warm = .28 * hump(t, 0, 1.4); G.light = .14 * hump(t, 0, 1.4); G.r = .03 * hump(t, 0, 1.4); return t < 1.4; },
  /* 012, 013: arg 0..1 */
  active: (t, G, o, v) => { G.dspeed = (.2 + v * 5) * hold(t, 0, 1.3, .2); G.tempo = v * 1.6 * hold(t, 0, 1.3); const e = hold(t, 0, 1.3, .25) * v; G.x = Math.sin(t * (4 + v * 7)) * 8 * e; G.y = -Math.abs(Math.sin(t * (4 + v * 7))) * 5 * e + (1 - v) * 2 * hump(t, 0, 1.3); return t < 1.3; },
  recent: (t, G, o, v) => { G.fast = 1; const n = 1 + Math.round(v * 3); for (let i = 0; i < n; i++) { const c = i * .27; G.y -= (7 + v * 5) * arc(t, c, c + .26); G.sv -= .10 * Math.exp(-(((t - c - .27) / .045) ** 2)); } G.light = (.09 + v * .16) * hump(t, 0, 1.2); G.energy = v * 1.2 * hold(t, 0, 1.2); return t < 1.25; },
  /* 014 */
  'No': (t, G) => { G.y = 14 * hump(t, 0, .34) - 5 * hump(t, .3, .6); return t < .6; },
  'Football': (t, G) => { G.fast = 1; const b = (a, z, h) => { G.y -= h * arc(t, a, z); G.sv -= .24 * (h / 20) * Math.exp(-(((t - z) / .05) ** 2)) - .05 * arc(t, a, z); }; G.sv -= .15 * hump(t, 0, .1); b(.06, .5, 21); b(.5, .82, 11); b(.82, 1.02, 4); return t < 1.15; },
  'Padel': (t, G, o, a, k) => { G.fast = 1; G.x = t < .16 ? 22 * smooth(0, .16, t) : 22 * (1 - smooth(.17, .34, t)) - 9 * hump(t, .28, .62); G.sv = .26 * Math.exp(-(((t - .165) / .035) ** 2)); if (!k.s && t > .16) { k.s = 1; o.impulse(0, .11); } return t < .7; },
  'Tennis': (t, G, o, a, k) => { G.fast = 1; if (!k.s) { k.s = 1; o.spinV += 8; o.shellV += 6; } const p = smooth(.1, .85, t); G.x = -20 * smooth(0, .12, t) * (1 - p) + 20 * p * (1 - smooth(.85, 1.25, t)); G.y = -20 * arc(t, .1, .85); return t < 1.25; },
  'Badminton': (t, G) => { G.fast = 1; const up = smooth(0, .1, t), f = smooth(.16, 1.35, t); G.y = -23 * up * (1 - f); G.x = Math.sin((t - .16) * 7.5) * 8 * hold(t, .16, 1.35, .2) * (1 - f * .5); G.sv = .2 * hump(t, 0, .2); return t < 1.4; },
  'Basketball': (t, G) => { G.fast = 1; for (const c of [.2, .56]) { G.y += 15 * Math.exp(-(((t - c) / .075) ** 2)); G.sv -= .27 * Math.exp(-(((t - c - .01) / .05) ** 2)); } G.y -= 8 * (arc(t, .24, .5) + arc(t, .6, .9)); return t < 1; },
  /* 015, 016 */
  'Gym': (t, G, o, a, k) => { if (!k.s && t > .5) { k.s = 1;  } const d = hold(t, 0, .46, .16), u = hold(t, .44, 1.05, .12); G.y = 14 * d - 26 * u; G.sv = -.17 * d + .14 * u; G.light = .1 * d + .26 * u; G.dens = .5 * d; return t < 1.1; },
  'Calisthenics': (t, G) => { const e = hold(t, 0, 1.5, .36); G.y = -44 * e; G.r = -.1 * e; G.still = hold(t, .35, 1.2); G.gloss = .4 * e; G.sv = .06 * e; return t < 1.5; },
  'Yoga': (t, G) => { G.r = .34 * hump(t, 0, 2.6); G.sv = .07 * hump(t, 0, 2.6); G.light = .12 * hump(t, 0, 2.6); G.tempo = -.6 * hold(t, 0, 2.6); G.y = -5 * hump(t, 0, 2.6); return t < 2.6; },
  'My own program': (t, G) => { const e = hold(t, 0, 2.2, .35); G.x = Math.sin(t * 5.7) * 13 * e; G.y = (1 - Math.cos(t * 5.7)) * 4 * e; return t < 2.2; },
  second: (t, G, o, a, k) => { if (!k.s) { k.s = 1; o.spinV += 2.6; } G.flare = .7 * hump(t, 0, 1.1); G.r = .03 * hump(t, 0, 1.1); return t < 1.1; },
  history: (t, G, o, v) => { G.order = .9 * v * hump(t, 0, 1.4); G.open = (1 - v) * 1.4 * hump(t, 0, 1.4); G.r = (.05 + .09 * v) * hump(t, 0, 1.3); G.sv = .08 * v * hump(t, 0, 1.2); G.y = -(4 + 8 * v) * hump(t, 0, 1.2); G.light = (.08 + .16 * v) * hump(t, 0, 1.3); return t < 1.4; },
  plan: (t, G) => { G.dspeed = 3.2 * hold(t, 0, 1.6, .4); return t < 1.6; },
  session: (t, G, o, v) => { const d = 1.1 + v * 1.7; G.r = .17 * hump(t, 0, d); G.light = .08 * hump(t, 0, d); return t < d; },
  'Full Gym': (t, G) => { G.y = 8 * hold(t, 0, .8, .2); G.sv = -.13 * hump(t, 0, .7); G.dens = .55 * hold(t, 0, 1); G.r = .06 * hump(t, 0, 1); return t < 1; },
  'Basic Gym': (t, G) => { G.y = 3 * hump(t, 0, .8); G.dens = .2 * hold(t, 0, .9); G.r = .03 * hump(t, 0, .8); return t < .9; },
  'Home Gym': (t, G) => { G.r = -.12 * hold(t, 0, 1.1, .25); G.warm = .28 * hump(t, 0, 1.2); G.light = .08 * hump(t, 0, 1.2); return t < 1.2; },
  /* 023: quiet care */
  protect: (t, G) => { G.light = .05 * hump(t, 0, 1.6); G.still = .6 * hold(t, 0, 1.6); return t < 1.6; },
  diet: (t, G, o, a, k) => { if (!k.s) { k.s = 1; o.spinV += 1.2; } G.light = .1 * hump(t, 0, 1); G.r = .03 * hump(t, 0, 1); return t < 1; },
  eating: (t, G) => { G.still = .7 * hold(t, 0, 1.6); G.warm = .1 * hump(t, 0, 1.8); return t < 1.8; },
  /* 031 to 036 */
  energy: (t, G, o, v) => { if (v < .4) { G.y = 7 * hold(t, 0, 1.7, .5) - 12 * hump(t, .9, 1.9); G.sv = -.12 * hold(t, 0, 1.1, .4) + .06 * hump(t, 1, 1.9); G.warm = .3 * hold(t, 0, 1.8, .3); G.light = -.1 * hold(t, 0, 1.2, .4); return t < 1.9; } G.fast = 1; const n = v < .6 ? 1 : v < .9 ? 3 : 5, p = .34 - v * .13; for (let i = 0; i < n; i++) { const c = i * p; G.y -= (8 + v * 7) * arc(t, c, c + p); G.sv -= .12 * Math.exp(-(((t - c - p) / .04) ** 2)); } G.light = v * .3 * hump(t, 0, 1.4); G.dspeed = v * 3 * hold(t, 0, 1.3); return t < 1.4; },
  stress: (t, G, o, v) => { G.chop = (.05 + v * .8) * hold(t, 0, .85, .16); G.x = Math.sin(t * 34) * 2.2 * v * hold(t, 0, .8); G.tempo = v * 2 * hold(t, 0, .8); G.r = .11 * hump(t, .8, 2.4); G.calmskin = smooth(.8, 1.3, t) * (1 - smooth(2.4, 2.8, t)); G.gloss = .5 * hump(t, 1, 2.8); return t < 2.8; },
  sleep: (t, G, o, v, k) => { if (v < .5) { for (const c of v < .2 ? [.05, .5, .85] : [.1, .7]) if (t > c && !k[c]) { k[c] = 1; o.impulse(c * 9, .05); o.kick(Math.sin(c * 20) * 240, 0); o.push1(220, 30, 60); } } else { G.still = v * hold(t, 0, 1.7); G.calmskin = 1; G.gloss = v * .8 * hump(t, 0, 1.9); G.light = .04 * hump(t, 0, 1.7); G.r = .04 * v * hump(t, 0, 1.9); } return t < 1.9; },
  detour: (t, G, o, a, k) => { G.fast = 1; const p = smooth(0, .2, t), q = smooth(.34, .95, t); G.x = -17 * hold(t, 0, .24, .1) + (-3 + 21 * q) * p * (1 - smooth(.95, 1.3, t)); G.y = -18 * arc(t, .34, 1); if (!k.s && t > .24) { k.s = 1; o.impulse(0, .10); o.kick(-90, 0); } return t < 1.3; },
  'Gentle': (t, G) => { G.r = .09 * hump(t, 0, 1.6); G.light = .1 * hump(t, 0, 1.6); return t < 1.6; },
  'Balanced': (t, G) => { const p = hump(t, 0, .5) + hump(t, .55, 1.05); G.r = .12 * p; G.light = .22 * p; return t < 1.1; },
  'Push Me': (t, G, o, a, k) => { const w = hold(t, 0, .5, .2); G.r = -.17 * w + .15 * hold(t, .48, 1.1, .1); G.sv = -.12 * w; G.y = 6 * w - 14 * hump(t, .48, .8); G.x = Math.sin(t * 60) * 1.5 * w; G.chop = .15 * w + .22 * hold(t, .5, 1.3, .1); G.light = .15 * w + .5 * hold(t, .48, 1.15, .1); G.tempo = 3 * hold(t, .4, 1.4); if (!k.s && t > .48) { k.s = 1; o.impulse(-1.57, -.09); o.spinV += 4; } return t < 1.6; },
  voice: (t, G, o, v) => { const p = speak(v, t); G.r = .18 * p; G.light = .34 * p; G.fast = 1; G.y = v === 'Motivating' ? -13 * p : 0; o.push1(o.s.x.v, 26, p * 34 * (v === 'Data Driven' ? 1.6 : v === 'Supportive' ? .35 : 1)); G.gloss = v === 'Supportive' ? .4 * p : 0; return t < 2.2; }
};
const IDLE = [
  (t, G) => t < 1,                                                                   // a slow roll
  (t, G) => { G.chop = .25 * hump(t, 0, .7); return t < .7; },                       // a shiver
  (t, G, o) => { G.flare = (o.quiet ? .3 : .85) * hump(t, 0, 1.4); return t < 1.4; }, // a filament flares
  (t, G, o) => { const [x, y] = o.aim(140 + (o.nextIdle * 37 % 160), 520); G.hx = x; G.hy = y; return t < 1.1; }   // a glance at the options
];
