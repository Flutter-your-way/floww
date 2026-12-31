/* Every control has a little mass: it pops in, gives when pressed, turns lime all at once
   when chosen, and goes away when the question is over. */
class Drop {
  constructor(o) {
    Object.assign(this, { kind: 0, delay: 0, fillT: 0, touch: 0, wob: 0, seed: Math.random() * 6, age: 0, press: 0, bob: 0 }, o);
    this.sx = new Spring(o.fromX ?? o.x, 18, .95); this.sy = new Spring(o.fromY ?? o.y, 17, .95);
    this.sw = new Spring(o.from ? o.w * .36 : o.w / 2, 19, .95); this.sh = new Spring(o.from ? o.h * .3 : o.h / 2, 19, .95); this.fill = new Spring(o.fillT || 0, 26, 1);
  }
  to(o) { Object.assign(this, o); }
}
class Liquid {
  constructor(orb) { this.orb = orb; this.drops = []; this.a = new Float32Array(64); this.s = new Float32Array(64); this.t = 0; }
  add(o) {
    const orb = this.orb;
    const d = new Drop(orb.reduced ? o : { from: true, fromX: o.x, fromY: o.y + 26, ...o }); d.hidden = !!d.from; this.drops.push(d); return d;
  }
  /* the question is over: they pop away */
  release(list) {
    for (const d of list) { d.el = null; d.follow = null; if (this.orb.reduced || d.hidden) d.dead = true; else { d.leaving = true; d.w = d.h = 0; d.sw.w = d.sh.w = 30; d.sw.z = d.sh.z = 1; d.age = 0; d.delay = 0; } }
    this.drops = this.drops.filter(d => !d.dead);
  }
  /* a paywall card: light comes in from the top and the bottom and stops. over: it is lit already, so the light draws back and comes in again */
  shine(d, over = false) { if (this.orb.reduced) { d.touch = 1; return; } d.beam = 0; d.over = over; d.touch = over ? 2 : 0; }
  choose() {}                                         // nothing jumps when you choose: only the colour changes
  step(dt) {
    const orb = this.orb, n = Math.max(1, Math.ceil(dt / .009)), h = dt / n, still = orb.reduced ? 0 : 1; this.t += dt;
    this.drops = this.drops.filter(d => !(d.leaving && d.age > .16));
    for (const d of this.drops) {
      if (d.beam != null && !d.hidden) { d.beam = Math.min(1, d.beam + dt / (d.over ? 1.4 : 1.5)); const q = d.beam; d.touch = d.over ? 2 - .85 * Math.sin(Math.PI * q ** .72) ** 2 : 1 - (1 - q) ** 1.8; if (q >= 1) { d.beam = null; d.touch = 1; } }
      d.age += dt; if (d.hidden && d.age > d.delay) { d.hidden = false;  }
      if (d.follow) d.follow(d);
      const p = d.press ? 1 : 0, b = d.bob * still * (orb.quiet ? .4 : 1);
      d.sx.t = d.x + Math.sin(this.t * .9 + d.seed) * b * .7; d.sy.t = d.y + Math.sin(this.t * 1.15 + d.seed * 2) * b;
      d.sw.t = d.w / 2 * (1 - p * .022); d.sh.t = d.h / 2 * (1 - p * .022); d.fill.t = d.fillT;
      if (!d.hidden) for (let i = 0; i < n; i++) { d.sx.step(h); d.sy.step(h); d.sw.step(h); d.sh.step(h); d.fill.step(h); }
      if (d.el) {
        const k = clamp(Math.min(d.sw.v / (d.w / 2), d.sh.v / (d.h / 2)), .3, 1.12), o = d.hidden ? 0 : clamp((d.age - d.delay - .13) / .2, 0, 1);
        d.el.style.transform = `translate(${(d.sx.v - d.x).toFixed(2)}px,${(d.sy.v - (d.baseY ?? d.y)).toFixed(2)}px) scale(${(k * (d.zoom || 1)).toFixed(3)})`; if (d.lastO !== o) d.el.style.opacity = d.lastO = o;
      }
    }
  }
  frame() {
    let n = 0; const vis = this.drops.filter(d => !d.hidden && d.kind !== 7).slice(-16)    /* 7: only a place to tap */;
    for (const d of vis) {
      const v = Math.min(5, Math.hypot(d.sw.d, d.sh.d) * .012), r = this.orb.reduced ? 0 : (d.wob + v * .05) * (this.orb.quiet ? .4 : 1);
      this.a.set([d.sx.v, d.sy.v, Math.max(0, d.sw.v), Math.max(0, d.sh.v)], n * 4); this.s.set([clamp(d.fill.v, 0, 1), d.kind, d.touch, r], n * 4); n++;
    }
    return { n, a: this.a, s: this.s, over: this.orb.acting ? 1 : 0 };
  }
}
