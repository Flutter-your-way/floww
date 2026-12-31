/* The muscle chart: hand drawn outlines in body coordinates (half a body, mirrored), front and back.
   One entry: [group, outline points, fibre]. Fibre is an angle in degrees, or a point the fibres run towards. */
const CHART = { x: 5.9, y0: -8.4, y1: 9.9, w: 1536, h: 2400 };
const GROUP = { chest: 1, shoulders: 2, biceps: 3, triceps: 4, forearms: 5, abs: 6, obliques: 7, quads: 8, adductors: 9, calves: 10, traps: 11, lats: 12, lowback: 13, glutes: 14, hams: 15 };
const FRONT = [
  ['traps', '.5 7.3 .95 6.8 1.9 6.46 1.3 6.38 .6 6.42 .42 6.9', [2.4, 6.2]],
  ['', '.12 6.42 .36 6.5 .62 7.35 .42 7.4', 78], ['', '.03 6.45 .1 6.45 .3 7.2 .03 7.2', 85],
  ['chest', '.08 6.02 .8 6.2 1.55 6.12 1.96 5.7 1.86 5.2 1.5 4.66 .95 4.34 .4 4.36 .08 4.62', [2.7, 5.35]],
  ['shoulders', '1.66 6.26 2.05 6.38 2.14 6 2.1 5.55 1.98 5.45 1.8 5.95', [2.9, 4.8]], ['shoulders', '2.1 6.38 2.45 6.2 2.8 5.65 3.06 5.1 3 4.85 2.62 5.08 2.18 5.5 2.2 5.95', [2.95, 4.75]],
  ['biceps', '2.08 5.35 2.56 5.02 3.02 4.6 3.42 4.12 3.34 3.98 2.98 4.16 2.5 4.6 2.12 4.98', [3.5, 3.9]], ['triceps', '1.9 5 2.12 4.86 2.52 4.48 2.96 4.08 3.24 3.88 3.05 3.6 2.4 4 1.9 4.5', [3.3, 3.8]], ['triceps', '2.98 4.76 3.12 4.95 3.62 4.42 3.68 4.2 3.44 4.22', 135],
  ['forearms', '3.36 4.22 3.72 4.4 4.3 3.86 4.96 3.12 4.82 2.88 4.24 3.3 3.72 3.7 3.42 3.98', [5.1, 2.75]], ['forearms', '3.3 3.86 3.66 3.62 4.18 3.24 4.74 2.8 4.5 2.4 3.7 2.8 3.15 3.45', [4.9, 2.6]],
  ['abs', '.05 4.24 .5 4.28 .72 4.08 .68 3.72 .05 3.66', 90], ['abs', '.05 3.58 .67 3.64 .68 3.1 .05 3.04', 90], ['abs', '.05 2.96 .68 3.02 .7 2.42 .05 2.34', 90], ['abs', '.05 2.26 .7 2.34 .72 1.7 .5 1.02 .06 .62', 90],
  ['obliques', '.8 3.92 1.12 3.72 1.36 3.3 1.44 2.5 1.42 2.02 1 1.62 .8 1.72 .78 2.6 .76 3.3', 118], ['obliques', '.86 4.26 1.26 4.42 1.46 4.24 1.14 3.9', 35], ['obliques', '1.18 3.82 1.5 4.12 1.56 3.8 1.32 3.46', 35], ['obliques', '1.4 4.52 1.66 4.84 1.68 4.46 1.52 4.24', 35],
  ['lats', '1.78 5.04 1.95 4.8 1.9 4.3 1.6 3.6 1.6 4 1.72 4.5', 80],
  ['glutes', '1.4 1.86 1.7 1.7 1.95 .7 1.84 .1 1.62 .5 1.42 1.2', 100], ['adductors', '1.3 1.62 1.36 1.1 .95 .52 .5 .52 .3 .72 .8 1.12', 40],
  ['quads', '1.14 1 1.4 1 1.56 .2 1.6 -.9 1.56 -2 1.48 -2.72 1.32 -2.74 1.08 -1.8 .92 -.6 .94 .3', [1.45, -4.4]], ['quads', '1.66 .4 1.86 0 2.1 -.7 2.1 -2 1.96 -2.7 1.76 -3 1.62 -2.5 1.66 -1 1.64 -.2', [1.7, -4]], ['quads', '.86 -1.05 1.06 -1.9 1.28 -2.74 1.36 -3.12 1.1 -3.26 .88 -2.8 .74 -2 .74 -1.4', [1.5, -3.7]],
  ['adductors', '.12 .4 .42 .5 .84 .42 .84 -.5 .72 -1.3 .5 -1.8 .2 -1 .06 -.1', [.9, -2.4]],
  ['', '1.3 -3.36 1.5 -3.08 1.74 -3.14 1.84 -3.42 1.72 -3.72 1.5 -3.78 1.34 -3.66', 90], ['', '1.5 -3.84 1.72 -3.8 1.7 -4.24 1.58 -4.26', 90],
  ['calves', '1.78 -3.96 2 -4.2 2.08 -5.1 1.98 -6 1.82 -6.9 1.72 -6.7 1.72 -5.4 1.7 -4.5', [1.75, -8]], ['calves', '1.3 -3.9 1.48 -4.2 1.56 -5 1.56 -5.9 1.4 -5.9 1.12 -5.2 1.08 -4.5', [1.5, -7]], ['calves', '2.1 -3.9 2.5 -4.5 2.4 -5.4 2.12 -6.6 2 -6.8 2.14 -5.4', [2, -8]], ['calves', '1.46 -6 1.62 -5.8 1.64 -6.9 1.5 -7', 90]
];
const BACK = [
  ['traps', '.04 7.5 .52 7.4 .92 6.82 1.9 6.5 2 6.24 1.3 6.12 .84 5.66 .48 4.9 .2 4 .04 3.4', [.04, 5.9]],
  ['shoulders', '1.92 6.4 2.36 6.28 2.76 5.72 3.02 5.12 2.92 4.92 2.5 5.18 2 5.48 1.62 5.86 1.72 6.12', [3, 4.75]],
  ['lats', '.94 5.66 1.36 6.02 1.62 5.76 1.92 5.42 1.72 5.12 1.16 5.06 .74 5.1', [2.2, 5.5]], ['lats', '.7 5 1.16 4.96 1.74 5.04 1.94 5.3 1.98 4.9 1.8 4.66 1.2 4.66 .56 4.72', [2.3, 5.2]],
  ['lats', '.34 4.1 .56 4.62 1.2 4.58 1.82 4.58 1.95 4.3 1.6 3.5 1.2 2.96 .72 2.5 .3 2 .24 3.2', [2, 5.1]],
  ['triceps', '2.02 5.38 2.46 5.1 2.86 4.66 3.12 4.2 3.18 3.86 2.96 3.5 2.4 3.9 1.86 4.6 1.86 5.06', [3.5, 3.7]], ['triceps', '2.6 5.08 2.96 4.88 3.14 5 3.66 4.42 3.62 4.1 3.3 4.02 3.18 4.36 2.92 4.76', [3.6, 3.8]],
  ['forearms', '3.72 4.26 4 4.2 4.56 3.6 5 3.06 4.8 2.8 4.3 3.14 3.82 3.56 3.62 3.92', [5.2, 2.6]], ['forearms', '3.24 3.8 3.56 3.86 3.8 3.44 4.3 3.04 4.72 2.72 4.5 2.36 3.6 2.8 3.1 3.4', [5, 2.4]],
  ['lowback', '.05 3.2 .2 2.7 .26 1.96 .62 2.36 .74 1.9 .5 1.4 .22 1 .05 1.05', 88], ['obliques', '.84 2.52 1.22 2.9 1.5 3.3 1.5 2.4 1.46 1.96 .9 1.82', 70],
  ['glutes', '.86 1.72 1.42 1.9 1.74 1.64 1.86 1 1.62 1.22 1.24 1.56', [1.9, .6]], ['glutes', '.08 .98 .34 1.12 .72 1.56 1.18 1.48 1.62 1.12 1.86 .5 1.74 -.1 1.3 -.36 .7 -.3 .14 -.02', [2.3, .2]],
  ['hams', '1.06 -.42 1.56 -.4 1.74 -1.1 1.9 -2.2 2 -3.2 1.84 -3.4 1.66 -2.8 1.36 -1.9 1.16 -1.1', [1.8, -5]], ['hams', '.56 -.36 1 -.4 1.14 -1.3 1.36 -2.2 1.42 -2.9 1.24 -3.4 1.12 -2.8 .8 -1.6', [1.3, -5]], ['adductors', '.1 -.12 .48 -.36 .72 -1.6 1.06 -2.8 .92 -3 .5 -1.8 .12 -.8', [1.1, -5]], ['quads', '1.86 .1 2.1 -.6 2.14 -2.2 2 -2.6 1.8 -1.5 1.66 -.6', [2, -5]],
  ['calves', '1.28 -3.6 1.6 -3.52 1.76 -4.1 1.77 -5 1.6 -5.5 1.36 -5.5 1.1 -4.9 1.1 -4.2', [1.7, -8]], ['calves', '1.72 -3.56 2.08 -3.62 2.5 -4.3 2.4 -5 2.1 -5.36 1.86 -5.1 1.84 -4.2', [1.8, -8]], ['calves', '1.36 -5.64 1.64 -5.6 1.8 -5.3 2.06 -5.5 2.3 -5.3 2.1 -6.3 1.94 -7 1.7 -7.1 1.58 -6.6', [1.8, -9]]
];
/* outlines go to red, fibres and volume to green, the group number to blue */
function paintChart() {
  const { w, h, x, y0, y1 } = CHART, half = w / 2, k = half / x, X = v => v * k, Y = v => (y1 - v) / (y1 - y0) * h, mk = () => { const c = document.createElement('canvas'); c.width = w; c.height = h; return c.getContext('2d', { willReadFrequently: true }); };
  const line = mk(), fib = mk(), one = mk(), ids = new Uint8Array(w * h); line.fillStyle = '#000'; line.fillRect(0, 0, w, h); fib.fillStyle = '#808080'; fib.fillRect(0, 0, w, h);
  [[FRONT, 0], [BACK, half]].forEach(([set, ox]) => set.forEach(([g, s, f]) => {
    const n = s.split(' ').map(Number), p = []; for (let i = 0; i < n.length; i += 2) p.push([ox + X(n[i]), Y(n[i + 1])]);
    const path = new Path2D(), N = p.length, T = .8 / 6 * 1.1; path.moveTo(...p[0]); for (let i = 0; i < N; i++) { const a = p[(i + N - 1) % N], b = p[i], c = p[(i + 1) % N], d = p[(i + 2) % N]; path.bezierCurveTo(b[0] + (c[0] - a[0]) * T, b[1] + (c[1] - a[1]) * T, c[0] - (d[0] - b[0]) * T, c[1] - (d[1] - b[1]) * T, c[0], c[1]); } path.closePath();
    const xs = p.map(q => q[0]), ys = p.map(q => q[1]), bx = Math.max(0, Math.floor(Math.min(...xs)) - 4), by = Math.max(0, Math.floor(Math.min(...ys)) - 4), bw = Math.ceil(Math.max(...xs)) + 4 - bx, bh = Math.ceil(Math.max(...ys)) + 4 - by, cx = bx + bw / 2, cy = by + bh / 2, R = Math.hypot(bw, bh);
    one.clearRect(bx, by, bw, bh); one.fill(path); const d = one.getImageData(bx, by, bw, bh).data, id = GROUP[g] || 0; for (let j = 0; j < bh; j++) for (let i = 0; i < bw; i++) if (d[(j * bw + i) * 4 + 3] > 110) ids[(by + j) * w + bx + i] = id;
    fib.save(); fib.clip(path); fib.fillStyle = '#a8a8a8'; fib.fillRect(bx, by, bw, bh); fib.lineCap = 'round';
    const lines = []; if (Array.isArray(f)) { const o = [ox + X(f[0]), Y(f[1])], a0 = Math.atan2(cy - o[1], cx - o[0]), D = Math.hypot(cy - o[1], cx - o[0]), sp = D < R * .5 ? Math.PI : Math.atan2(R * .55, Math.max(8, D - R * .3)), m = Math.min(90, Math.ceil(sp * 2 * D / 7)); for (let i = 0; i <= m; i++) { const a = a0 - sp + 2 * sp * i / m; lines.push([o[0], o[1], o[0] + Math.cos(a) * (D + R), o[1] + Math.sin(a) * (D + R)]); } } else { const a = -f * Math.PI / 180, ux = Math.cos(a), uy = Math.sin(a); for (let t = -R / 2; t < R / 2; t += 6.5) lines.push([cx - uy * t - ux * R, cy + ux * t - uy * R, cx - uy * t + ux * R, cy + ux * t + uy * R]); }
    lines.forEach((l, i) => { fib.strokeStyle = i % 3 ? '#0000001f' : '#0000003a'; fib.lineWidth = i % 3 ? 1.6 : 2.6; fib.beginPath(); fib.moveTo(l[0], l[1]); fib.quadraticCurveTo((l[0] + l[2]) / 2 + (i % 2 ? 3 : -3), (l[1] + l[3]) / 2, l[2], l[3]); fib.stroke(); fib.strokeStyle = '#ffffff24'; fib.lineWidth = 1.2; fib.beginPath(); fib.moveTo(l[0] + 2.6, l[1] + 2.6); fib.lineTo(l[2] + 2.6, l[3] + 2.6); fib.stroke(); });
    for (const [W, a] of [[46, '12'], [30, '18'], [17, '28'], [8, '3c']]) { fib.strokeStyle = '#000000' + a; fib.lineWidth = W; fib.stroke(path); } fib.restore();
    line.strokeStyle = g ? '#4a4a4a' : '#2a2a2a'; line.lineWidth = 7; line.stroke(path); line.strokeStyle = g ? '#d8d8d8' : '#808080'; line.lineWidth = 2.6; line.stroke(path);
  }));
  const L = line.getImageData(0, 0, w, h), F = fib.getImageData(0, 0, w, h).data, o = L.data; for (let i = 0; i < ids.length; i++) { o[i * 4 + 1] = F[i * 4]; o[i * 4 + 2] = ids[i] * 17; o[i * 4 + 3] = 255; } line.putImageData(L, 0, 0); return line.canvas;
}
