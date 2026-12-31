/* Calisthenics skills and yoga shapes for the 3D body. Limbs are written in the body's own frame
   (x outwards, y towards the head, z to the front), so one shape can turn into any other: the torso flips and the limbs come along. */
const SK = {}, SKMIX = (a, b, k) => a.map((x, i) => x + (b[i] - x) * k);
{
  const D = { h: 0, r: 0, chest: [0, 0, 0], head: [0, 0, 0], arm: [.30, -1, 0], fore: [.17, -1, .22], hand: [.02, -1, .18], leg: [.075, -1, .03], shin: [.04, -1, -.07], foot: [0, 14, 0], fist: 0 };
  const inv = (h, r, v) => { const m = M3.eul(h, 0, r); return [0, 1, 2].map(i => m[i] * v[0] + m[3 + i] * v[1] + m[6 + i] * v[2]); };
  const def = (n, o) => { const q = { ...D, ...o }; for (const k of o.w || []) q[k] = inv(q.h, q.r, q[k]); for (const k of ['arm', 'fore', 'hand', 'leg', 'shin', 'foot']) { q[k + 'L'] = o[k + 'L'] || q[k]; q[k + 'R'] = o[k + 'R'] || q[k]; } SK[n] = q; };
  const straight = { leg: [.05, -1, 0], shin: [.03, -1, 0], foot: [58, 0, 0] }, down = { arm: [.10, -.34, 1], fore: [.04, -.34, 1], hand: [0, .55, .8] }, up = { arm: [.22, 1, .02], fore: [.04, 1, .02], hand: [0, .25, 1] }, hold = { fist: 1 };
  def('stand', {});
  def('hang', { h: 0, arm: [.22, 1, .05], fore: [.05, 1, .03], hand: [0, 1, 0], ...straight, ...hold, bar: 1 });
  def('invhang', { h: 180, arm: [.42, -1, .22], fore: [.12, -1, .20], hand: [0, -1, .1], ...straight, ...hold, bar: 1 });
  def('roll', { h: 0, spin: 95, chest: [38, 0, 0], head: [34, 0, 0], arm: [.35, -.55, .85], fore: [-.25, -.8, .62], hand: [-.5, -.6, .4], leg: [.20, .62, 1], shin: [.02, -1, .05], foot: [20, 0, 0] });
  def('swing', { h: 0, sway: 26, arm: [.22, 1, .05], fore: [.05, 1, .03], hand: [0, 1, 0], ...straight, ...hold, bar: 1 });
  const crow = { arm: [.34, -.42, 1], fore: [.05, .12, 1], hand: [0, .8, .6], leg: [.72, .42, .92], shin: [-.42, -.95, -.10], foot: [40, 0, 0], chest: [16, 0, 0], head: [-34, 0, 0] };
  def('frog', { h: 74, ...crow }); def('crow', { h: 98, ...crow, arm: [.26, -.12, 1], fore: [.04, .04, 1], leg: [.60, .62, .85] });
  def('dog', { h: 142, ...up, w: ['leg', 'shin'], leg: [.10, -.88, -.46], shin: [.05, -.90, -.44], foot: [-30, 0, 0], head: [10, 0, 0] });
  def('hs', { h: 180, ...up, ...straight, head: [-26, 0, 0] });
  def('wall', { h: 174, ...up, ...straight, head: [-20, 0, 0], wall: 1 });
  def('kick', { h: 176, ...up, legL: [.05, -1, .62], shinL: [.03, -1, .55], legR: [.05, -.9, -.85], shinR: [.03, -1, -.62], foot: [52, 0, 0], head: [-26, 0, 0] });
  def('elbow', { h: 86, arm: [.10, -1, .22], fore: [.02, .10, 1], hand: [0, .7, .7], ...straight, head: [-30, 0, 0] });
  def('back', { h: 90, arm: [.20, -.50, -1], fore: [.05, -.50, -1], hand: [0, -.5, -1], ...straight, ...hold, head: [-18, 0, 0], bar: 1 });
  def('front', { h: -88, arm: [.12, -.42, 1], fore: [.04, -.42, 1], hand: [0, -.4, 1], ...straight, ...hold, head: [10, 0, 0], bar: 1 });
  def('tuckfront', { h: -84, arm: [.12, -.36, 1], fore: [.04, -.36, 1], hand: [0, -.4, 1], leg: [.12, .52, 1], shin: [.03, -1, -.10], foot: [40, 0, 0], ...hold, head: [12, 0, 0], bar: 1 });
  def('lean', { h: 76, ...down, arm: [.10, -.42, 1], fore: [.04, -.42, 1], ...straight, foot: [-6, 0, 0], head: [-26, 0, 0] });
  def('planche', { h: 90, ...down, ...straight, head: [-34, 0, 0] });
  def('planchelow', { h: 90, ...down, arm: [.42, -1, .34], fore: [.02, .22, 1], ...straight, head: [-34, 0, 0] });
  def('support', { h: 8, arm: [.24, -1, .10], fore: [.05, -1, .12], hand: [0, -1, .2], ...straight, ...hold, bar: 1 });
  def('pull', { h: -12, arm: [.55, -.10, .72], fore: [.05, 1, .10], hand: [0, 1, 0], ...straight, leg: [.05, -1, .12], ...hold, bar: 1 });
  def('lsit', { h: -4, arm: [.20, -1, -.06], fore: [.05, -1, .02], hand: [0, -.7, .7], leg: [.07, -.06, 1], shin: [.03, -.04, 1], foot: [56, 0, 0] });
  def('vsit', { h: -30, arm: [.20, -1, -.55], fore: [.05, -1, -.45], hand: [0, -.7, .4], leg: [.07, .52, 1], shin: [.03, .52, 1], foot: [56, 0, 0] });
  def('flag', { h: 0, r: 84, armL: [.62, 1, .06], foreL: [.55, 1, .06], handL: [.4, 1, 0], armR: [.95, .62, .06], foreR: [.85, .72, .06], handR: [.6, 1, 0], ...straight, ...hold, head: [0, 0, 0], pole: 1 });
  def('press', { h: 152, ...up, leg: [1, -.10, .72], shin: [1, -.12, .66], foot: [52, 0, 0], head: [-16, 0, 0] });
  def('onearm', { h: -8, r: -6, armL: [.16, 1, .06], foreL: [.02, 1, .02], handL: [0, 1, 0], armR: [.45, -.8, .5], foreR: [-.55, -.45, .7], handR: [-.8, 0, .4], ...straight, ...hold, bar: 1 });
  def('onearmtop', { h: -14, r: -8, armL: [.50, -.12, .74], foreL: [-.02, 1, .06], handL: [0, 1, 0], armR: [.45, -.8, .5], foreR: [-.55, -.45, .7], handR: [-.8, 0, .4], ...straight, leg: [.05, -1, .2], ...hold, bar: 1 });
  /* yoga */
  def('tree', { arm: [.52, 1, .05], fore: [-.66, 1, .08], hand: [-.2, 1, .05], legR: [.92, -.74, .22], shinR: [-1, -.52, -.12], footR: [30, 0, 0], foot: [0, 6, 0] });
  def('cobra', { h: 64, chest: [-34, 0, 0], arm: [.18, -.50, 1], fore: [.05, -.42, 1], hand: [0, .5, .8], w: ['leg', 'shin'], leg: [.06, -.10, -1], shin: [.03, -.04, -1], foot: [58, 0, 0], head: [-24, 0, 0] });
  def('warrior', { arm: [1, .04, 0], fore: [1, .02, 0], hand: [1, 0, 0], legL: [1, -.62, .12], shinL: [.04, -1, 0], footL: [0, 80, 0], legR: [.92, -.86, 0], shinR: [.92, -.86, 0], footR: [0, 10, 0], head: [0, 74, 0] });
  def('child', { h: 102, chest: [16, 0, 0], arm: [.30, 1, .20], fore: [.12, 1, .12], hand: [0, 1, .2], w: ['leg', 'shin'], leg: [.34, -.62, .80], shin: [-.10, -.04, -1], foot: [60, 0, 0], head: [16, 0, 0] });
  def('chair', { h: 34, ...up, arm: [.24, 1, .10], hand: [0, 1, .1], w: ['leg', 'shin'], leg: [.08, -.52, .86], shin: [.03, -1, -.34], foot: [16, 0, 0], head: [-14, 0, 0] });
  const fold = (h, c, a) => ({ h, chest: [c, 0, 0], head: [c * .8, 0, 0], w: ['leg', 'shin', 'arm', 'fore', 'hand'], leg: [.07, -1, -.03], shin: [.03, -1, -.02], arm: [.16, -1, a], fore: [.05, -1, a * .6], hand: [0, -1, .15], foot: [0, 0, 0] });
  def('foldlow', fold(46, 14, .10)); def('foldmid', fold(92, 24, .02)); def('foldhigh', fold(128, 30, -.10));
  /* a shape that moves between two others */
  const flow = (n, a, b, s, o) => { SK[n] = { flow: [a, b, s], ...o }; };
  flow('muscleup', 'pull', 'support', 5); flow('planchepu', 'planchelow', 'planche', 4.4); flow('lvsit', 'lsit', 'vsit', 5); flow('presshs', 'press', 'hs', 6); flow('oac', 'onearm', 'onearmtop', 5); flow('vinyasa', 'dog', 'cobra', 7);
}
const SKAT = (n, t) => {                                // the shape of a skill at a moment, all numbers
  const q = typeof n === 'string' ? SK[n] : n; if (q.flow) { const u = (t / q.flow[2]) % 1, k = ease01(u < .12 ? 0 : u < .45 ? (u - .12) / .33 : u < .6 ? 1 : u < .94 ? 1 - (u - .6) / .34 : 0); return SKLERP(SK[q.flow[0]], SK[q.flow[1]], k); }
  if (q.spin) return { ...q, h: (t * q.spin) % 360 }; if (q.sway) return { ...q, h: q.sway * Math.sin(t * 2.1) }; return q;
}, SKN = ['armL', 'armR', 'foreL', 'foreR', 'handL', 'handR', 'legL', 'legR', 'shinL', 'shinR', 'footL', 'footR', 'chest', 'head'];
function SKLERP(a, b, k) { if (k <= 0) return a; if (k >= 1) return b; const o = { h: a.h + (b.h - a.h) * k, r: a.r + (b.r - a.r) * k, fist: a.fist + (b.fist - a.fist) * k }; for (const n of SKN) o[n] = SKMIX(a[n], b[n], k); for (const n of ['bar', 'pole', 'wall']) o[n] = (a[n] || 0) + ((b[n] || 0) - (a[n] || 0)) * k; return o; }
/* opt: { a, b, k } goes from skill a to skill b */
POSE.skill = (t, sex, o) => {
  if (o.a?.q || /^fold/.test(o.a)) { const Y = YOGI[sex], at = x => x.q ? x : Y.at(x, 99); o.now = o.b ? Y.lerp(at(o.a), at(o.b), ease01(Math.min(1, o.k))) : at(o.a); return { raw: Y.build(o.now) }; }        /* folds are solved from where hands and feet touch */
  let A = SKAT(o.a, t); const q0 = o.b && o.k > 0 ? SKLERP(A.h > 200 ? { ...A, h: A.h - 360 } : A, SKAT(o.b, t), ease01(Math.min(1, o.k))) : A, m = M3.eul(q0.h, 0, q0.r), b = Math.sin(t * TAU / 4.6), p = { hips: [q0.h, 0, q0.r], chest: [q0.chest[0] - 1.3 * b, q0.chest[1], q0.chest[2]], head: q0.head, fist: q0.fist, footL: q0.footL, footR: [q0.footR[0], -q0.footR[1], -q0.footR[2]], mid: 1, gear: q0 };
  for (const n of SKN.slice(0, 10)) { const v = q0[n], x = n.endsWith('R') ? -v[0] : v[0]; p[n] = [m[0] * x + m[1] * v[1] + m[2] * v[2], m[3] * x + m[4] * v[1] + m[5] * v[2], m[6] * x + m[7] * v[1] + m[8] * v[2]]; } return p;
};
