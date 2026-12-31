/* ---------- proper yoga form ----------
   Each pose says where the hips are, how the back bends and where hands and feet are planted (decimetres, mat at 0);
   elbows and knees are solved from that, so palms and soles really stay on the mat while she breathes and moves. */
const YOGI_OF = J => {
  const m = v => [-v[0], v[1], v[2]], both = (k, o) => ({ [k + 'L']: o, [k + 'R']: { to: m(o.to), pole: m(o.pole), dir: m(o.dir), n: m(o.n) } });
  const DOWN = [0, -1, 0], P = {
    tree: b => ({ hip: [-.42, 8.24, .1], hips: [0, 0, 1], spine: [-2, 0, 0], chest: [-3 - b, 0, -1], neck: [2, 0, 0], head: [2 + b * .5, 0, 0], clav: 24,
      ...both('hand', { to: [.13, 17.15 + b * .05, .15], pole: [1, -.1, -.15], dir: [0, 1, .02], n: [-1, 0, 0] }), footL: { to: [.42, .69, .15], pole: [.12, 0, 1], dir: [.12, 0, 1], n: DOWN }, footR: { to: [-.36, 5.5, .32], pole: [-1, -.30, .30], dir: [.10, -1, .22], n: [1, .05, 0] } }),
    dog: b => ({ hip: [0, 7.02, -1.42], hips: [135, 0, 0], spine: [2, 0, 0], chest: [-3 - b, 0, 0], neck: [6, 0, 0], head: [10, 0, 0], clav: 24, ...both('hand', { to: [1.45, .30, 4.9], pole: [1, .3, -.2], dir: [.04, -.05, 1], n: DOWN }), ...both('foot', { to: [1.05, 1.0, -5.7], pole: [.1, -.2, 1], dir: [.05, -.30, 1], n: [0, -1, -.3] }) }),
    plank: b => ({ hip: [0, 3.35, .55], hips: [75, 0, 0], spine: [1, 0, 0], chest: [2 - b, 0, 0], neck: [-6, 0, 0], head: [-12, 0, 0], clav: 0, ...both('hand', { to: [1.45, .30, 4.9], pole: [.8, 0, -1], dir: [.04, -.05, 1], n: DOWN }), ...both('foot', { to: [.95, 1.25, -6.3], pole: [0, -1, .2], dir: [0, -1, .75], n: [0, -.75, -1] }) }),
    updog: b => ({ hip: [0, 1.35, 1.95], hips: [58, 0, 0], spine: [-24, 0, 0], chest: [-26 - b, 0, 0], neck: [-8, 0, 0], head: [-10, 0, 0], clav: -4, ...both('hand', { to: [1.45, .30, 4.9], pole: [.5, 0, -1], dir: [.04, -.05, 1], n: DOWN }), ...both('foot', { to: [.80, .55, -5.4], pole: [0, -1, .1], dir: [0, -.18, -1], n: [0, 1, -.18] }) }),
    warrior: b => ({ hip: [0, 5.55, 0], hips: [0, 14, 0], spine: [-1, -5, 0], chest: [-2 - b, -9, 0], neck: [0, 34, 0], head: [0, 40, 0], clav: 5, handL: { to: [6.0, 10.15 + b * .05, .1], pole: [0, -.7, -1], dir: [1, .02, 0], n: DOWN }, handR: { to: [-6.0, 10.15 + b * .05, -.1], pole: [0, -.7, -1], dir: [-1, .02, 0], n: DOWN },
      footL: { to: [4.35, .69, .35], pole: [1, .3, .15], dir: [1, 0, .06], n: DOWN }, footR: { to: [-6.35, .69, -.2], pole: [.1, .2, 1], dir: [.18, 0, 1], n: DOWN } }),
    child: b => ({ hip: [0, 2.35, -2.0], hips: [92 + b, 0, 0], spine: [13, 0, 0], chest: [6 - b * 2, 0, 0], neck: [-8, 0, 0], head: [-4, 0, 0], clav: 22, ...both('hand', { to: [1.35, .28, 6.55], pole: [1, .25, 0], dir: [-.03, -.04, 1], n: DOWN }), ...both('foot', { to: [.62, .50, -2.75], pole: [.62, -.25, 1], dir: [-.12, -.12, -1], n: [0, 1, -.12] }) }),
    chair: b => ({ hip: [0, 5.25, -2.7], hips: [34, 0, 0], spine: [-3, 0, 0], chest: [-6 - b, 0, 0], neck: [-6, 0, 0], head: [-8, 0, 0], clav: 24, ...both('hand', { to: [1.05, 13.15, 1.75], pole: [1, -.1, -.4], dir: [0, 1, .42], n: [-1, 0, 0] }), ...both('foot', { to: [.62, .69, 0], pole: [0, .2, 1], dir: [.05, 0, 1], n: DOWN }) })
  };
  const SEAT = b => ({ hip: [0, 1.0, -.6], hips: [-5, 0, 0], spine: [2, 0, 0], chest: [1 - b * 1.6, 0, 0], neck: [2, 0, 0], head: [5 - b, 0, 0], clav: 0, footL: { to: [-.50, .52, 1.75], pole: [1, -.06, .42], dir: [-1, -.05, .12], n: [0, -.35, -1] }, footR: { to: [.50, .52, 2.65], pole: [-1, -.06, .42], dir: [1, -.05, .12], n: [0, -.35, -1] } });
  P.seat = b => ({ ...SEAT(b), ...both('hand', { to: [2.55, 1.62, 1.75], pole: [.8, -.2, -1], dir: [.42, -.18, 1], n: [0, 1, .22] }) });
  P.raise = b => ({ ...SEAT(b), clav: 22, head: [-6, 0, 0], ...both('hand', { to: [.16, 9.7, -.05], pole: [1, 0, -.15], dir: [0, 1, 0], n: [-1, 0, 0] }) });
  P.wide = b => ({ ...SEAT(b), clav: 10, ...both('hand', { to: [5.0, 6.6, .4], pole: [0, -.8, -1], dir: [1, .45, .1], n: [-.4, .9, .2] }) });
  P.heart = b => ({ ...SEAT(b), clav: 2, head: [9 - b, 0, 0], ...both('hand', { to: [.15, 4.15, 1.75], pole: [1, -.45, -.2], dir: [0, 1, .10], n: [-1, 0, 0] }) });
  P.side = b => ({ ...SEAT(b), hips: [-3, 0, 3], spine: [0, 0, 11], chest: [-b, 0, 13], neck: [0, 0, 5], head: [0, 0, 6], clav: 10, handL: { to: [-1.9, 9.0, .3], pole: [.7, 1, -.1], dir: [-1, .28, .05], n: [-.2, -1, 0] }, handR: { to: [-4.1, .32, .5], pole: [-.3, .1, -1], dir: [-1, -.05, .25], n: DOWN } });
  const mix = (a, b, k) => { const o = {}; for (const q in a) o[q] = Array.isArray(a[q]) ? V3.m(a[q], b[q], k) : typeof a[q] === 'number' ? a[q] + (b[q] - a[q]) * k : mix(a[q], b[q], k); return o; };
  /* forward fold: straight legs, hinged at the hips. Low rests the hands on the knees, moderate brings the fingertips to the toes, high puts both palms flat on the floor.
     Everything scales with the length of this body's legs, so hands meet knees, toes and floor on both bodies */
  const LL = V3.l(V3.s(J[BONE.shinL], J[BONE.legL])) + V3.l(V3.s(J[BONE.footL], J[BONE.shinL])), M = LL / 7.56, SH = V3.l(V3.s(J[BONE.footL], J[BONE.shinL])), A = .69, feet = both('foot', { to: [.78 * M, A, 0], pole: [.05, 0, 1], dir: [.08, 0, 1], n: DOWN });
  const fold = (h, sp, ch, hd, z, hand) => b => ({ hip: [0, A + LL * .996, z * M], hips: [h, 0, 0], spine: [sp, 0, 0], chest: [ch - b, 0, 0], neck: [hd, 0, 0], head: [hd, 0, 0], clav: 0, ...feet, ...both('hand', hand) });
  P.foldlow = fold(66, 9, 11, 3, -.75, { to: [1.02 * M, A + SH + .62, 1.25 * M], pole: [1, .2, -.1], dir: [-.05, -1, -.10], n: [0, .05, -1] });
  P.foldmid = fold(96, 14, 15, 8, -.85, { to: [.80 * M, 1.78, 1.88 * M], pole: [1, .1, .1], dir: [0, -1, -.06], n: [0, .05, -1] });
  P.foldhigh = fold(121, 15, 16, 10, -.80, { to: [1.72 * M, .30, 1.0 * M], pole: [1, .1, -.3], dir: [.05, -.05, 1], n: DOWN });
  /* each of these moves through its shapes once and then rests in the last one */
  const once = (seq, go) => (b, t) => { let u = t; for (let i = 0; i < seq.length - 1; i++) { const [n, h] = seq[i]; if (u < h) return P[n](b); u -= h; if (u < go) return mix(P[n](b), P[seq[i + 1][0]](b), ease01(u / go)); u -= go; } return P[seq.at(-1)[0]](b); };
  P.vinyasa = once([['dog', 1.5], ['plank', .25], ['updog', .9], ['dog', 0]], 1.15); P.meditate = once([['seat', 0], ['wide', 0], ['raise', .35], ['heart', 0]], 1.0);
  const LONG = { vinyasa: 6.4, meditate: 3.6 };
  const B = BONE, T3 = a => [a[0], a[3], a[6], a[1], a[4], a[7], a[2], a[5], a[8]], F = (d, n) => { d = V3.n(d); n = V3.n(V3.s(n, d.map(q => q * V3.d(d, n)))); const c = V3.x(d, n); return [d[0], n[0], c[0], d[1], n[1], c[1], d[2], n[2], c[2]]; }, to = (d, n, d0, n0) => M3.mul(F(d, n), T3(F(d0, n0))), r = (a, b) => V3.s(J[B[b]], J[B[a]]);
  const REST = {}; for (const s of ['L', 'R']) { const f = s === 'L' ? 1 : -1, a = r('arm' + s, 'fore' + s), e = r('fore' + s, 'hand' + s); REST[s] = { arm: a, fore: e, hinge: V3.x(a, e), hand: [.40 * f, -.49, .67], palm: [-.40 * f, -.35, -.02], leg: r('leg' + s, 'shin' + s), shin: r('shin' + s, 'foot' + s), toe: [0, -.05, 1] }; }
  const e3 = (m, k = 1) => M3.eul(m[0] * k, m[1] * k, m[2] * k);
  const limb = (A, q, l1, l2) => { let v = V3.s(q.to, A), L = clamp(V3.l(v), Math.abs(l1 - l2) + .05, (l1 + l2) * .9985); const u = V3.n(v), ca = clamp((l1 * l1 + L * L - l2 * l2) / (2 * l1 * L), -1, 1), w = V3.n(V3.s(q.pole, u.map(x => x * V3.d(u, q.pole)))), kn = V3.a(V3.a(A, u, l1 * ca), w, l1 * Math.sqrt(1 - ca * ca)); return { kn, end: V3.a(A, u, L), w, h: V3.x(u, w) }; };
  /* spec → the turn of every bone, plus where the hips are */
  function world(p) {
    const G = [], P = [], put = (n, g, par) => { const i = B[n]; G[i] = g; if (par) { const j = B[par]; P[i] = V3.a(P[j], M3.ap(G[j], V3.s(J[i], J[j]))); } }; const h = e3(p.hips), mid = [0, J[B.legL][1], J[B.legL][2]]; P[0] = V3.s(p.hip, M3.ap(h, V3.s(mid, J[0]))); put('hips', h);
    let g = h; for (const [n, par] of [['spine', 'hips'], ['chest', 'spine'], ['neck', 'chest'], ['head', 'neck']]) put(n, g = M3.mul(g, e3(p[n])), par);
    for (const s of ['L', 'R']) {
      const f = s === 'L' ? 1 : -1, R = REST[s]; put('clav' + s, M3.mul(G[B.chest], M3.eul(0, 0, p.clav * f)), 'chest'); const q = p['hand' + s], a = P[B['arm' + s]] = (() => { const j = B['clav' + s], i = B['arm' + s]; return V3.a(P[j], M3.ap(G[j], V3.s(J[i], J[j]))); })(), k = limb(a, q, V3.l(R.arm), V3.l(R.fore));
      const hinge = V3.x(V3.s(k.kn, a), V3.s(k.end, k.kn)), hg = V3.l(hinge) > .25 ? hinge : V3.x(k.w, V3.s(k.end, a)).map(x => -x), ga = to(V3.s(k.kn, a), hg, R.arm, R.hinge), hand = to(q.dir, q.n, R.hand, R.palm), d = V3.s(k.end, k.kn), g0 = to(d, hg, R.fore, R.hinge);
      /* the forearm takes most of the wrist's turn, the way two bones roll over each other */
      const ax = V3.n(d), side = V3.n(V3.x(ax, [.3, .9, .2])), rel = M3.mul(hand, T3(g0)), v = M3.ap(rel, side), pr = V3.n(V3.s(v, ax.map(x => x * V3.d(ax, v)))), tw = Math.atan2(V3.d(V3.x(side, pr), ax), V3.d(side, pr)) * .55; put('arm' + s, ga, 'clav' + s); put('fore' + s, M3.mul(M3.axis(ax, Math.cos(tw), Math.sin(tw)), g0), 'arm' + s); put('hand' + s, hand, 'fore' + s); put('fing' + s, hand, 'hand' + s);
      const l = p['foot' + s]; { const i = B['leg' + s]; P[i] = V3.a(P[0], M3.ap(h, V3.s(J[i], J[0]))); } const A = P[B['leg' + s]], y = limb(A, l, V3.l(R.leg), V3.l(R.shin)), t = V3.s(y.kn, A), c = V3.s(y.end, y.kn), fr = [0, 0, 1];
      put('leg' + s, to(t, V3.x(V3.x(t, y.w), t), R.leg, fr), 'hips'); put('shin' + s, to(c, V3.x(V3.x(c, y.w), c), R.shin, fr), 'leg' + s); put('foot' + s, to(l.dir, l.n.map(x => -x), R.toe, [0, 1, .05]), 'shin' + s);
    }
    return { G, at: P[0] };
  }
  const qOf = m => { const t = m[0] + m[4] + m[8]; let q; if (t > 0) { const s = Math.sqrt(t + 1) * 2; q = [(m[7] - m[5]) / s, (m[2] - m[6]) / s, (m[3] - m[1]) / s, s / 4]; } else if (m[0] > m[4] && m[0] > m[8]) { const s = Math.sqrt(1 + m[0] - m[4] - m[8]) * 2; q = [s / 4, (m[1] + m[3]) / s, (m[2] + m[6]) / s, (m[7] - m[5]) / s]; } else if (m[4] > m[8]) { const s = Math.sqrt(1 + m[4] - m[0] - m[8]) * 2; q = [(m[1] + m[3]) / s, s / 4, (m[5] + m[7]) / s, (m[2] - m[6]) / s]; } else { const s = Math.sqrt(1 + m[8] - m[0] - m[4]) * 2; q = [(m[2] + m[6]) / s, (m[5] + m[7]) / s, s / 4, (m[3] - m[1]) / s]; } return q; };
  const mOf = ([x, y, z, w]) => [1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w), 2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w), 2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)], par = BODY_MESH.parent;
  const local = w => ({ at: w.at, q: w.G.map((g, i) => qOf(par[i] < 0 ? g : M3.mul(T3(w.G[par[i]]), g))) });
  const lerp = (a, b, k) => ({ at: V3.m(a.at, b.at, k), q: a.q.map((x, i) => { const y = b.q[i], d = x.reduce((s, v, j) => s + v * y[j], 0) < 0 ? -1 : 1, z = x.map((v, j) => v * (1 - k) + y[j] * d * k), l = Math.hypot(...z); return z.map(v => v / l); }) });
  const build = l => { const G = [], O = [], P = []; l.q.forEach((q, i) => { const p = par[i]; G[i] = p < 0 ? mOf(q) : M3.mul(G[p], mOf(q)); P[i] = p < 0 ? l.at : V3.a(O[p], M3.ap(G[p], J[i])); O[i] = V3.s(P[i], M3.ap(G[i], J[i])); }); return { G, O, P }; };
  return { at: (n, t) => local(world(P[n](Math.sin(t * Math.PI * 2 / 4.8) * clamp(((LONG[n] || 1.4) + 1.6 - t) / 1.6, 0, 1), t))), rest: n => (LONG[n] || 1.4) + 1.7, lerp, build };
};
const YOGI = {}; for (const s of ['f', 'm']) YOGI[s] = YOGI_OF(s === 'f' ? BODY_MESH.jf : BODY_MESH.jm);
