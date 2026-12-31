/* Every pose, as a function of time. x is the person's left, y is up, z is forward; one unit is ten centimetres.
   Returned: the pose for solve(), plus any props it holds. */
const both = (o) => { const r = {}; for (const k in o) { const v = o[k]; r[k + 'L'] = v; r[k + 'R'] = /foot/.test(k) ? [v[0], -v[1], -v[2]] : [-v[0], v[1], v[2]]; } return r; };
const flat = { world: { footL: 1, footR: 1 } }, wave = (t, s) => Math.sin(t * TAU / s), ease01 = x => x * x * (3 - 2 * x), saw = (t, s) => { const q = (t / s) % 1; return ease01(q < .5 ? q * 2 : 2 - q * 2); };
const deg = a => [0, -Math.cos(a / 57.3), Math.sin(a / 57.3)], tilt = (a, x = 0) => { const d = deg(a); return [x, d[1], d[2]]; };
const STAND = { ...both({ arm: [.30, -1, .0], fore: [.17, -1, .22], hand: [.02, -1, .18], leg: [.075, -1, .03], shin: [.04, -1, -.07], foot: [0, 14, 0] }), ...flat, plant: 1 };
const J = (sex, n) => (sex === 'f' ? BODY_MESH.jf : BODY_MESH.jm)[BONE[n]];

const POSE = {
  stand: t => { const b = wave(t, 4.2); return { ...STAND, chest: [-1.4 * b, 0, 0], head: [1 + b, 3 * wave(t, 9), 0], ...both({ arm: [.30 + .02 * b, -1, 0] }) }; },
  proud: (t, sex) => { const b = wave(t, 4), h = J(sex, 'hips'), w = sex === 'f' ? 1.5 : 1.68; return { ...STAND, chest: [-4 - 1.5 * b, 0, 0], head: [-2, 0, 0], ...both({ leg: [.17, -1, .02], shin: [.1, -1, -.05] }), hand_L: { to: [w, h[1] + 1.05, .35], pole: [1, .1, -.7] }, hand_R: { to: [-w, h[1] + 1.05, .35], pole: [-1, .1, -.7] }, handL: [-.7, -.6, .2], handR: [.7, -.6, .2] }; },
  flex: t => { const b = saw(t, 3.2); return { ...STAND, fist: 1, chest: [-3 - 2 * b, 0, 0], head: [0, -8 + 16 * saw(t, 6.4), 0], ...both({ arm: [1, .10 + .06 * b, .06], fore: [-.12 - .3 * b, 1, .16], hand: [-.35, 1, .25], leg: [.16, -1, .02], shin: [.1, -1, -.06] }) }; },
  run(t) {
    const w = t * TAU / .92, L = f => { const a = 14 + 40 * Math.sin(w + f), b = 16 + 82 * Math.max(0, Math.cos(w + f + .25)); return [tilt(a, 0), tilt(a - b, 0), [14 - 20 + a * .3 + b * .55, 0, 0]]; }, A = f => { const a = -42 * Math.sin(w + f); return [tilt(a, .16), tilt(a + 92, -.12)]; }, [l1, s1, f1] = L(0), [l2, s2, f2] = L(Math.PI), [a1, e1] = A(0), [a2, e2] = A(Math.PI);
    return { at: [0, .35 * Math.abs(Math.cos(w)), 0], hips: [11, 7 * Math.sin(w), 0], chest: [2, -14 * Math.sin(w), 0], head: [-10, 6 * Math.sin(w), 0], fist: .8, legL: l1, shinL: s1, legR: l2, shinR: s2, footL: f1, footR: f2, ...flat, armL: a1, foreL: e1, handL: e1, armR: [-a2[0], a2[1], a2[2]], foreR: [-e2[0], e2[1], e2[2]], handR: [-e2[0], e2[1], e2[2]] };
  },
  /* the five goals, each as one slow movement */
  curlup(t) {                                          // arms rise from the sides into a double biceps, hold, and sink again
    const q = (t / 6.4) % 1, b = ease01(q < .36 ? q / .36 : q < .58 ? 1 : 1 - (q - .58) / .42), m = (u, v) => u.map((x, i) => x + (v[i] - x) * b);
    return { ...STAND, fist: 1, at: [0, .10 * b, 0], chest: [-1 - 5 * b, 0, 0], head: [2 - 3 * b, -9 * Math.sin(t * TAU / 12.8), 0], ...both({ arm: m([.62, -1, .10], [1, .20, .06]), fore: m([.55, -.75, .62], [-.42, 1, .16]), hand: m([.4, -.7, .8], [-.5, 1, .25]), leg: [.16, -1, .02], shin: [.1, -1, -.06] }) };
  },
  turn: (t, sex) => { const b = wave(t, 5), q = POSE.proud(t, sex); return { ...q, chest: [-4 - 2.4 * b, 0, 0], head: [-2 + b, 0, 0] }; },
  flow(t, sex) {                                       // seated, the arms float up with the breath and back down
    const b = saw(t, 8), y = -8 + .9 - J(sex, 'legL')[1], m = (u, v) => u.map((x, i) => x + (v[i] - x) * b);
    return { at: [0, y + .10 * b, 0], hips: [-3, 0, 0], chest: [-1 - 6 * b, 5 * wave(t, 16), 0], head: [3 - 9 * b, 0, 0], ...both({ leg: [.92, -.14, .62], shin: [-1, -.10, .28], foot: [20, -40, 0], arm: m([.42, -1, .28], [1, .22, .18]), fore: m([.38, -.5, .85], [.38, 1, .22]), hand: m([.2, .02, .9], [-.2, 1, .1]) }), world: {} };
  },
  walk(t) {
    const w = t * TAU / 1.3, S = Math.sin(w), L = f => { const a = 4 + 20 * Math.sin(w + f), b = 6 + 34 * Math.max(0, Math.cos(w + f + .2)); return [tilt(a, .02), tilt(a - b, 0), [a * .3 + b * .4, 0, 0]]; }, A = f => { const a = -24 * Math.sin(w + f); return [tilt(a, .16), tilt(a + 26, .02)]; }, [l1, s1, f1] = L(0), [l2, s2, f2] = L(Math.PI), [a1, e1] = A(0), [a2, e2] = A(Math.PI);
    return { at: [0, .16 * Math.abs(Math.cos(w)), 0], hips: [1, 5 * S, 0], chest: [-1, -10 * S, 0], head: [0, 4 * S, 0], legL: l1, shinL: s1, legR: l2, shinR: s2, footL: f1, footR: f2, ...flat, armL: a1, foreL: e1, handL: e1, armR: [-a2[0], a2[1], a2[2]], foreR: [-e2[0], e2[1], e2[2]], handR: [-e2[0], e2[1], e2[2]] };
  },
  lotus(t, sex) { const b = wave(t, 5.5), y = -8 + .9 - J(sex, 'legL')[1]; return { at: [0, y + .06 * b, 0], hips: [-3, 0, 0], chest: [-3 - 1.6 * b, 0, 0], ...both({ leg: [.92, -.14, .62], shin: [-1, -.10, .28], foot: [20, -40, 0], arm: [.42, -1, .28], fore: [.38, -.5, .85], hand: [.2, .02, .9] }), world: {} }; }
};
/* solve with the feet on the floor */
function posed(name, t, sex, opt) {
  const p = POSE[name](t, sex, opt); if (p.raw) { const s = p.raw, d = [0, -4.6, -.6]; s.O = s.O.map(q => V3.a(q, d)); s.P = s.P.map(q => V3.a(q, d)); return s; } let s = solve(p, sex);
  if (p.plant) { const r = J(sex, 'footL')[1], d = r - Math.min(s.P[BONE.footL][1], s.P[BONE.footR][1]); if (Math.abs(d) > .001) { const mv = v => v && ({ ...v, to: V3.a(v.to, [0, d, 0]) }); s = solve({ ...p, at: V3.a(p.at || [0, 0, 0], [0, d, 0]), hand_L: p.hand_L, hand_R: p.hand_R }, sex); } }
  if (p.mid) {                                         // skills float in the middle of their stage, with the bar, pole or wall they need
    let lo = 1e9, hi = -1e9, zl = 1e9, zh = -1e9, xl = 1e9, xh = -1e9; for (const q of s.P) { lo = Math.min(lo, q[1]); hi = Math.max(hi, q[1]); zl = Math.min(zl, q[2]); zh = Math.max(zh, q[2]); xl = Math.min(xl, q[0]); xh = Math.max(xh, q[0]); }
    const c = [-(xl + xh) / 2 * Math.min(1, Math.abs(p.gear.r) / 60), -(lo + hi) / 2, -(zl + zh) / 2], g = p.gear, H = n => V3.a(s.P[BONE['hand' + n]], M3.ap(s.G[BONE['hand' + n]], [0, 0, 0])), F = n => s.P[BONE['fing' + n]], pr = s.pr = [];
    s.O = s.O.map(q => V3.a(q, c)); s.P = s.P.map(q => V3.a(q, c)); s.box = [xh - xl, hi - lo, zh - zl];
    const rod = (o, d, l, r) => { const y = d, x = Math.abs(d[1]) > .9 ? [1, 0, 0] : [0, 1, 0], z = [x[1] * y[2] - x[2] * y[1], x[2] * y[0] - x[0] * y[2], x[0] * y[1] - x[1] * y[0]]; pr.push({ k: 'cyl', m: [x.map(q => q * r), y.map(q => q * l * 2), z.map(q => q * r), o.map((q, i) => q - y[i] * l)], tone: [.0, .0, .0, 1] }); };
    if (g.bar > .5) { const a = F('L'), b = F('R'), one = Math.abs(a[1] - b[1]) > 2.5, m = one ? a : V3.a(V3.a(a, b), [0, 0, 0]).map(q => q / 2); rod(m, [1, 0, 0], 8.5, .15); }
    if (g.pole > .5) { const a = F('L'), b = F('R'); rod([(a[0] + b[0]) / 2, 0, (a[2] + b[2]) / 2], [0, 1, 0], 11, .17); }
  }
  s.props = p.props || s.pr; return s;
}
