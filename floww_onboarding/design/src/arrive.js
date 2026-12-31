/* How WAVE arrives after each section. After the first one it is made from the letters of your name.
   After every other section it is one and the same quiet arrival: a point of light, in the same place, that opens into WAVE.
   Everything is drawn over the orb, on the clock of orb.form, and hands over to the real orb at `on`.
   on: when WAVE itself lights up   fade: how long that takes   from, grow: its size at that moment and the seconds to full size
   say: when the message starts     mood: how it swirls inside while it speaks */
const LIGHT = { name: 'light', on: .38, fade: .62, from: .22, grow: 1.35, say: 1350, mood: {}, end: 1.8 };
const ARRIVE = [{ name: 'letters', on: 1.15, fade: .55, from: .12, grow: 1.25, say: 2150, mood: { flare: .5, order: .35 } }, LIGHT, LIGHT, LIGHT, LIGHT, LIGHT];
const AX = 220, AY = 308, AH = 760;
const a01 = (a, b, v) => { v = Math.max(0, Math.min(1, (v - a) / (b - a))); return v * v * (3 - 2 * v); };

/* ---------- drawn with lines and points ---------- */
const PEN = {
  /* 1. your name, then the same light as WAVE */
  letters(name) {
    const S = 2, c = document.createElement('canvas'); c.width = 440 * S; c.height = 120 * S; const q = c.getContext('2d'); let size = 62; q.font = `700 ${size * S}px Jakarta`; const w = q.measureText(name).width / S; if (w > 330) size *= 330 / w;
    q.font = `700 ${size * S}px Jakarta`; q.textAlign = 'center'; q.textBaseline = 'middle'; q.fillStyle = '#fff'; q.fillText(name, 220 * S, 60 * S);
    const px = q.getImageData(0, 0, c.width, c.height).data, all = []; for (let y = 0; y < c.height; y += 4) for (let x = 0; x < c.width; x += 4) if (px[(y * c.width + x) * 4 + 3] > 120) all.push([x / S, y / S + AY - 60]);
    const keep = Math.min(1, 900 / all.length), R = Math.random, pts = all.filter(() => R() < keep).map(([x, y]) => { const dx = x - AX, dy = y - AY; return { x, y, r: Math.hypot(dx, dy), a: Math.atan2(dy, dx), b: .62 + (x - 40) / 360 * .34 + R() * .20, d: .72 + R() * .28, s: .9 + R() ** 3 * 1.7, up: 20 + R() * 62, in_: 3 + R() ** .7 * 34, tw: 1.5 + R() * 1.1 }; });
    return (g, t) => {
      const solid = a01(0, .32, t) * (1 - a01(.55, .95, t)); if (solid > .01) { g.globalCompositeOperation = 'source-over'; g.globalAlpha = solid; g.drawImage(c, 0, AY - 60, 440, 120); g.globalCompositeOperation = 'lighter'; }
      const pull = a01(.7, 1.6, t); if (pull > 0) glow(g, AX, AY, 20 + 60 * pull, .55 * pull * (1 - a01(1.25, 1.65, t)));
      for (const p of pts) {
        const u = Math.max(0, Math.min(1, (t - p.b) / p.d)); if (u >= 1) continue; const e = u * u * (3 - 2 * u), out = Math.sin(Math.min(1, u * 1.6) * Math.PI) * p.up * (1 - e), rr = (p.r + out) * (1 - e) + p.in_ * e, an = p.a + p.tw * e * e * 1.6;
        const x = u > 0 ? AX + Math.cos(an) * rr : p.x, y = u > 0 ? AY + Math.sin(an) * rr : p.y, al = a01(.45, .75, t) * (1 - a01(.72, 1, u));
        g.globalAlpha = al; g.fillStyle = u < .12 ? '#ffffff' : u < .45 ? '#e6ffab' : '#c3ff3d'; g.beginPath(); g.arc(x, y, p.s * (1 - .35 * e), 0, 6.283); g.fill();
      }
    };
  },
  /* 2. a point of light that opens: it brightens, swells with WAVE inside it, and lets go. Nothing flies in, nothing turns */
  light() {
    return (g, t) => {
      const up = a01(.13, .46, t), open = 1 - (1 - Math.max(0, Math.min(1, (t - .30) / 1.35))) ** 3, off = 1 - a01(.55, 1.75, t);
      glow(g, AX, AY, 26 + 30 * up + 150 * open, (.34 * up + .30 * a01(.25, .6, t)) * off); glow(g, AX, AY, 9 + 9 * up + 46 * open, .95 * up * (1 - a01(.42, 1.05, t)));
    };
  }
};
let GLOW = null;
function glow(g, x, y, r, al) {
  if (al < .004) return; if (!GLOW) { GLOW = document.createElement('canvas'); GLOW.width = GLOW.height = 256; const q = GLOW.getContext('2d'), z = q.createRadialGradient(128, 128, 0, 128, 128, 128); for (let i = 0; i <= 16; i++) { const p = i / 16, v = (Math.exp(-p * 4.4) - Math.exp(-4.4)) / (1 - Math.exp(-4.4)) * (1 - p); z.addColorStop(p, `rgba(${Math.round(190 + 35 * (1 - p) ** 6)},255,${Math.round(52 + 90 * (1 - p) ** 8)},${v.toFixed(4)})`); } q.fillStyle = z; q.fillRect(0, 0, 256, 256); }
  g.globalAlpha = Math.min(1, al); g.drawImage(GLOW, x - r, y - r, r * 2, r * 2);
}

/* puts the picture for one section on the screen; it takes itself away */
function arrive(ch, box, orb, name) {
  const K = ARRIVE[ch], cv = document.createElement('canvas'), k = Math.min(2, Math.max(1, (box.getBoundingClientRect().width / 440 || 1) * (devicePixelRatio || 1))); cv.className = 'arrive'; cv.width = 440 * k; const H = K.h || AH; cv.height = H * k; cv.style.height = H + 'px'; cv.setAttribute('aria-hidden', 'true'); box.prepend(cv);
  const form = orb.form, g = cv.getContext('2d'); if (!g) { cv.remove(); return; } const pen = PEN[K.name](name), draw = t => { g.setTransform(k, 0, 0, k, 0, 0); g.globalAlpha = 1; g.globalCompositeOperation = 'source-over'; g.clearRect(0, 0, 440, H); g.globalCompositeOperation = 'lighter'; g.lineCap = 'butt'; pen(g, t); };
  const run = () => { if (!cv.isConnected || orb.form !== form || form.t > (K.end || 2.9)) { cv.remove(); return; } draw(form.t); requestAnimationFrame(run); }; run();
}
