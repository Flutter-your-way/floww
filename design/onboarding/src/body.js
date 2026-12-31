/* The anatomy layer: one WebGL2 canvas that draws every person on screen.
   A figure = a pose (skeleton) + a place on the phone + which muscles glow. Nothing here knows about the questions.
   Porting note: bodymesh.js holds plain mesh data, muscles.js the names of the muscles, poses.js the poses. */
const M3 = {
  id: () => [1, 0, 0, 0, 1, 0, 0, 0, 1],
  mul: (a, b) => { const r = new Array(9); for (let i = 0; i < 3; i++) for (let j = 0; j < 3; j++) r[i * 3 + j] = a[i * 3] * b[j] + a[i * 3 + 1] * b[3 + j] + a[i * 3 + 2] * b[6 + j]; return r; },
  ap: (m, v) => [m[0] * v[0] + m[1] * v[1] + m[2] * v[2], m[3] * v[0] + m[4] * v[1] + m[5] * v[2], m[6] * v[0] + m[7] * v[1] + m[8] * v[2]],
  eul: (x, y, z) => { const k = Math.PI / 180, a = Math.cos(x * k), b = Math.sin(x * k), c = Math.cos(y * k), d = Math.sin(y * k), e = Math.cos(z * k), f = Math.sin(z * k); return M3.mul([e, -f, 0, f, e, 0, 0, 0, 1], M3.mul([c, 0, d, 0, 1, 0, -d, 0, c], [1, 0, 0, 0, a, -b, 0, b, a])); },
  axis: (u, c, s) => { const [x, y, z] = u, t = 1 - c; return [t * x * x + c, t * x * y - s * z, t * x * z + s * y, t * x * y + s * z, t * y * y + c, t * y * z - s * x, t * x * z - s * y, t * y * z + s * x, t * z * z + c]; },
  to: (a, b) => { a = V3.n(a); b = V3.n(b); const c = V3.d(a, b); let k = V3.x(a, b); const s = Math.hypot(...k); if (s < 1e-5) { if (c > 0) return M3.id(); return M3.axis([1, 0, 0], -1, 0); } return M3.axis(k.map(q => q / s), c, s); }
};
const V3 = { n: a => { const l = Math.hypot(...a) || 1; return a.map(q => q / l); }, d: (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2], x: (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]], s: (a, b) => a.map((q, i) => q - b[i]), a: (a, b, k = 1) => a.map((q, i) => q + b[i] * k), m: (a, b, k) => a.map((q, i) => q + (b[i] - q) * k), l: a => Math.hypot(...a) };
const BONE = Object.fromEntries(BODY_MESH.bones.map((b, i) => [b, i]));
const END = { armL: 'foreL', foreL: 'handL', handL: 'fingL', armR: 'foreR', foreR: 'handR', handR: 'fingR', legL: 'shinL', shinL: 'footL', legR: 'shinR', shinR: 'footR' };

/* pose → one rotation and one offset per bone.
   Torso bones take angles [x,y,z]; limbs take the direction they point in; `hands` and `feet` take a spot to reach and solve the elbow or knee. */
function solve(p, sex) {
  const J = sex === 'f' ? BODY_MESH.jf : BODY_MESH.jm, G = [], O = [], P = [], k = J[0][1] ? 1 : 1, root = p.at || [0, 0, 0];
  const pos = (i, par) => par < 0 ? V3.a(J[i], root) : V3.a(O[par], M3.ap(G[par], J[i]));
  const set = (i, R) => { G[i] = R; O[i] = V3.s(P[i], M3.ap(R, J[i])); };
  const rest = n => { const e = END[n]; return V3.s(J[BONE[e]], J[BONE[n]]); };
  BODY_MESH.bones.forEach((n, i) => {
    if (G[i]) return; const par = BODY_MESH.parent[i], pg = par < 0 ? M3.id() : G[par]; P[i] = pos(i, par);
    const side = n.at(-1), limb = n.slice(0, -1), v = p[n], ik = limb === 'arm' ? p['hand_' + side] : limb === 'leg' ? p['foot_' + side] : null;
    if (ik) {
      const [a, b, c] = limb === 'arm' ? ['arm' + side, 'fore' + side, 'hand' + side] : ['leg' + side, 'shin' + side, 'foot' + side], d1 = rest(a), d2 = rest(b), l1 = V3.l(d1), l2 = V3.l(d2);
      let to = V3.s(ik.to, P[i]), L = Math.min(V3.l(to), (l1 + l2) * .999); L = Math.max(L, Math.abs(l1 - l2) + .05); const u = V3.n(to), ca = clamp((l1 * l1 + L * L - l2 * l2) / (2 * l1 * L), -1, 1), pole = V3.s(ik.pole, u.map(q => q * V3.d(u, ik.pole))), w = V3.n(pole);
      const knee = V3.a(V3.a(P[i], u, l1 * ca), w, l1 * Math.sqrt(1 - ca * ca)), end = V3.a(P[i], u, L);
      set(i, M3.mul(M3.to(M3.ap(pg, d1), V3.s(knee, P[i])), pg)); const j = BONE[b]; P[j] = pos(j, i); set(j, M3.mul(M3.to(M3.ap(G[i], d2), V3.s(end, P[j])), G[i])); return;
    }
    if (limb === 'fing' && p.fist) { const a = BODY_MESH.curl[side === 'L' ? 0 : 1], q = p.fist * (side === 'L' ? 1.35 : -1.35); return set(i, M3.mul(pg, M3.axis(a, Math.cos(q), Math.sin(q)))); }
    if (limb === 'clav' && !v && p['arm' + side]) { const up = clamp((V3.d(V3.n(p['arm' + side]), M3.ap(pg, [0, 1, 0])) + .45) / 1.2, 0, 1), k = 26 * up * up * (3 - 2 * up) * (side === 'L' ? 1 : -1); return set(i, M3.mul(pg, M3.eul(0, 0, k))); }          /* the collarbone lifts with the arm */
    if (!v) return set(i, pg);
    if (END[n] || limb === 'foot' || limb === 'fing' || limb === 'clav') { if (END[n] && v.length === 3 && !p[n + '_ang']) { let R = M3.mul(M3.to(M3.ap(pg, rest(n)), v), pg); const tw = p[n + '_tw']; if (tw) { const a = V3.n(v); R = M3.mul(M3.axis(a, Math.cos(tw / 57.3), Math.sin(tw / 57.3)), R); } return set(i, R); } }
    set(i, M3.mul(p.world?.[n] ? M3.id() : pg, M3.eul(...v)));
  });
  return { G, O, P };
}
const jointAt = (s, n, off = [0, 0, 0]) => V3.a(s.P[BONE[n]], M3.ap(s.G[BONE[n]], off));

/* The look is the app's own: glass skin over lit muscles, with the light, the rim and the creases of anatomy_renderer.dart */
const CAM_V = `
uniform vec4 uCam; uniform vec4 uPut; uniform vec4 uView; out vec2 vPx;
vec3 turn(vec3 v){ v=vec3(uCam.x*v.x+uCam.y*v.z,v.y,-uCam.y*v.x+uCam.x*v.z); return vec3(v.x,uCam.z*v.y-uCam.w*v.z,uCam.w*v.y+uCam.z*v.z); }
void place(vec3 p){ p.y-=uPut.w; p=turn(p); vPx=uPut.xy+vec2(p.x,-p.y)*uPut.z*70./(70.-p.z); gl_Position=vec4((vPx.x-uView.z)/uView.x*2.-1.,1.-(vPx.y-uView.w)/uView.y*2.,-p.z/40.,1.); }`;
const CLIP_F = `
in vec2 vPx; out vec4 o; uniform vec4 uClip; uniform float uRad; uniform vec4 uFadeY; uniform vec2 uFadeX; uniform float uAlpha;
float seen(){ vec2 q=abs(vPx-uClip.xy)-uClip.zw+uRad; float d=length(max(q,0.))+min(max(q.x,q.y),0.)-uRad,c=1.-smoothstep(-.6,.6,d); if(c<=0.) discard;
  if(uFadeY.x!=uFadeY.y) c*=smoothstep(uFadeY.x,uFadeY.y,vPx.y); if(uFadeY.z!=uFadeY.w) c*=1.-smoothstep(uFadeY.z,uFadeY.w,vPx.y); if(uFadeX.x!=uFadeX.y) c*=smoothstep(uFadeX.x,uFadeX.y,vPx.x); return c*uAlpha; }`;
const FIG_V = `#version 300 es
precision highp float;
layout(location=0) in vec3 aP; layout(location=1) in vec3 aN; layout(location=2) in vec3 aB; layout(location=3) in vec2 aW; layout(location=4) in vec4 aM; layout(location=5) in float aF;
uniform vec4 uB[63]; uniform float uLit[13]; uniform vec3 uFlow; uniform float uCrease; uniform float uShell; out vec4 vC; out vec3 vR;${CAM_V}
const vec3 LIGHT=vec3(-.55,.6,.58), HALF=vec3(-.3,.33,.89), GLASS=vec3(.7176,.7686,.8471), RIM=vec3(.949,.9647,1.), LIME=vec3(.7294,1.,.1216);
void main(){
  vec3 q=aP/3000.,p=vec3(0.),n=vec3(0.),w=vec3(1.-aW.x-aW.y,aW); vR=q; q+=aN*uShell;
  for(int i=0;i<3;i++){ int b=int(aB[i]+.5)*3; vec4 r0=uB[b],r1=uB[b+1],r2=uB[b+2]; p+=w[i]*vec3(dot(r0.xyz,q)+r0.w,dot(r1.xyz,q)+r1.w,dot(r2.xyz,q)+r2.w); n+=w[i]*vec3(dot(r0.xyz,aN),dot(r1.xyz,aN),dot(r2.xyz,aN)); }
  place(p); n=normalize(turn(n)); float part=aM.y/255., crease=(uCrease>.5?aM.w:aM.z)/255., lit=uLit[int(aM.x+.5)]*part, wave=0.;
  if(uFlow.y>.5){ float a=aF+.22*sin(p.y*2.3+p.x*1.7); wave=lit*exp(-pow((a-uFlow.x+.75)/.62,2.))*(1.-smoothstep(uFlow.x-.2,uFlow.x+.1,a)); lit*=mix(uFlow.z,1.,1.-smoothstep(uFlow.x-.9,uFlow.x,a)); }
  lit=min(lit,1.);
  if(uShell>0.){ vC=vec4(LIME,lit*pow(abs(n.z),1.6)); return; }
  bool front=n.z>=0.; float edge=1.-abs(n.z), fres=edge*edge, light=max(0.,dot(n,LIGHT)), shine=front?pow(max(0.,dot(n,HALF)),24.):0.;
  float a=(part>0.?.42:1.)*(front?.15+.8*fres+.16*light+.5*crease:.04+.3*fres+.14*crease);
  vec3 c=mix(GLASS*(front?.55+.45*light:1.),RIM,fres); float gloss=shine*(.16+.32*lit);
  vec3 m=mix(LIME*(.26+.74*light)*(1.-.35*crease),RIM,fres*.4); float cover=lit*(front?1.:.256);
  c=mix(c,m,cover); a=mix(a,front?.86:.22,cover); c=mix(c,RIM,gloss)+(front?LIME*lit*.12*(.4+.6*light):vec3(0.))+wave*vec3(.40,.70,.30); a=max(a,gloss); vC=vec4(c,min(a,1.));
}`;
const FIG_F = `#version 300 es
precision highp float;
in vec4 vC; in vec3 vR; uniform vec4 uSpot[10]; uniform float uShell; uniform float uGlow;${CLIP_F}
void main(){
  float k=seen(); vec3 c=vC.rgb; float a=vC.a; if(uShell>0.){ o=vec4(c*a*uGlow*k,0.); return; }
  for(int i=0;i<10;i++){ if(uSpot[i].w<=0.) continue; float s=uSpot[i].w,d=length(vR-uSpot[i].xyz)/(floor(s)*.1),I=fract(s)*2.,g=exp(-d*d*1.5)*I*(gl_FrontFacing?1.:.12),l=dot(c,vec3(.3,.5,.2)); vec3 red=mix(vec3(.80,.09,.07),vec3(1.,.34,.26),clamp(l*1.3,0.,1.)); red=mix(red,vec3(1.,.55,.45),smoothstep(.55,1.1,g)*.5); c=mix(c,red,clamp(g*1.6,0.,.97)); a=max(a,min(.92,g*1.1)); }
  a*=k; o=vec4(min(c,vec3(1.))*a,a);
}`;
const PROP_V = `#version 300 es
precision highp float;
layout(location=0) in vec3 aP; layout(location=1) in vec3 aN; uniform mat4 uM; out vec3 vN;${CAM_V}
void main(){ mat3 R=mat3(uM); vN=turn(R*(aN/max(vec3(dot(R[0],R[0]),dot(R[1],R[1]),dot(R[2],R[2])),1e-4))); place((uM*vec4(aP,1.)).xyz); }`;
const PROP_F = `#version 300 es
precision highp float;
in vec3 vN; uniform vec4 uTone;${CLIP_F}
void main(){ float k=seen(); vec3 n=normalize(vN); float f=pow(1.-abs(n.z),2.3),l=max(0.,dot(n,normalize(vec3(-.45,.62,.64)))),s=pow(max(0.,dot(n,normalize(vec3(-.32,.52,.79)))),38.);
  vec3 c=mix(vec3(.10,.115,.085),vec3(.62,.68,.55),l*l*.9+f*.5)*uTone.w+uTone.rgb*(.30+.85*l+f*.9)+s*vec3(.95,1.,.82)*.8+f*vec3(.75,.95,.4)*.35; o=vec4(min(c,vec3(1.))*k,k); }`;
/* the app's muscle groups, and what the questions call them */
const PARTS = { chest: ['chest'], back: ['lats', 'lowback'], shoulders: ['shoulders'], biceps: ['biceps'], triceps: ['triceps'], quadriceps: ['quads'], glutes: ['glutes'], hamstrings: ['hams'], calves: ['calves'], abdominals: ['abs', 'obliques'], adductors: ['adductors'], traps: ['traps'] };

class Bodies {
  constructor(canvas) {
    this.c = canvas; const gl = this.gl = canvas.getContext('webgl2', { alpha: true, antialias: true, premultipliedAlpha: true, depth: true, powerPreference: 'high-performance' }); if (!gl) { this.dead = true; return; }
    try { this.init(); } catch (e) { console.warn('body layer off', e); this.dead = true; }
    canvas.addEventListener('webglcontextlost', e => { e.preventDefault(); this.dead = true; }); canvas.addEventListener('webglcontextrestored', () => { this.dead = false; this.init(); });
  }
  init() {
    const gl = this.gl, sh = (t, s) => { const x = gl.createShader(t); gl.shaderSource(x, s); gl.compileShader(x); if (!gl.getShaderParameter(x, gl.COMPILE_STATUS)) throw gl.getShaderInfoLog(x); return x; };
    const make = (v, f) => { const p = gl.createProgram(); gl.attachShader(p, sh(gl.VERTEX_SHADER, v)); gl.attachShader(p, sh(gl.FRAGMENT_SHADER, f)); gl.linkProgram(p); if (!gl.getProgramParameter(p, gl.LINK_STATUS)) throw gl.getProgramInfoLog(p); return { p, u: new Proxy({}, { get: (t, k) => k in t ? t[k] : (t[k] = gl.getUniformLocation(p, k)) }) }; };
    this.fig = make(FIG_V, FIG_F); this.prop = make(PROP_V, PROP_F);
    const M = BODY_MESH, bytes = s => { const q = atob(s), o = new Uint8Array(q.length); for (let i = 0; i < o.length; i++) o[i] = q.charCodeAt(i); return o; }, i16 = s => new Int16Array(bytes(s).buffer), P = { m: i16(M.pm), f: i16(M.pf) }, sk = bytes(M.sk);
    const buf = (d, t = gl.ARRAY_BUFFER) => { const b = gl.createBuffer(); gl.bindBuffer(t, b); gl.bufferData(t, d, gl.STATIC_DRAW); return b; }, at = (i, b, n, t, nrm, step = 0, off = 0) => { gl.bindBuffer(gl.ARRAY_BUFFER, b); gl.enableVertexAttribArray(i); gl.vertexAttribPointer(i, n, t, nrm, step, off); };
    gl.bindVertexArray(null); const four = p => { const o = new Int16Array(M.n * 4); for (let i = 0; i < M.n; i++) { o[i * 4] = p[i * 3]; o[i * 4 + 1] = p[i * 3 + 1]; o[i * 4 + 2] = p[i * 3 + 2]; } return o; }, nr = buf(bytes(M.nr)), mt = buf(bytes(M.mt)), bs = buf(sk), full = buf(bytes(M.ix), gl.ELEMENT_ARRAY_BUFFER), few = buf(bytes(M.fx), gl.ELEMENT_ARRAY_BUFFER);
    this.vao = {}; for (const s of 'mf') { const b = buf(four(P[s])), far = this['far' + s] = buf(new Float32Array(M.n)); for (const [k, ix] of [['', full], ['few', few]]) { const v = this.vao[s + k] = gl.createVertexArray(); gl.bindVertexArray(v); at(0, b, 3, gl.SHORT, false, 8); at(1, nr, 3, gl.BYTE, true, 6, s === 'f' ? 3 : 0); at(2, bs, 3, gl.UNSIGNED_BYTE, false, 5); at(3, bs, 2, gl.UNSIGNED_BYTE, true, 5, 3); at(4, mt, 4, gl.UNSIGNED_BYTE, false); at(5, far, 1, gl.FLOAT, false); gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER, ix); } }
    this.raw = { m: P.m, f: P.f, sk }; this.cells = null; this.near = M.groups.map(g => PARTS[g].map(k => GROUP[k])); this.lit = new Float32Array(13);
    /* props: a cylinder, a ball, a ring, a block */
    this.props = {}; for (const [k, g] of Object.entries(PROP_MESH())) { const v = gl.createVertexArray(); gl.bindVertexArray(v); at(0, buf(new Float32Array(g.p)), 3, gl.FLOAT, false); at(1, buf(new Float32Array(g.n)), 3, gl.FLOAT, false); gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER, buf(new Uint16Array(g.i), gl.ELEMENT_ARRAY_BUFFER)); this.props[k] = [v, g.i.length]; } gl.bindVertexArray(null);
    gl.enable(gl.DEPTH_TEST); gl.enable(gl.BLEND); gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA); gl.clearColor(0, 0, 0, 0); this.bones = new Float32Array(252);
  }
  /* how far every point of the body is from the point under the finger, walking through the body and never through the air.
     A hand hanging next to a thigh is close on the screen and far away here, so the light climbs the arm first */
  flowFrom(f, tap) {
    if (this.dead) return 0; const M = BODY_MESH, { sk } = this.raw, V = this.raw[f.sex], n = M.n, S = f.sol, cy = Math.cos(f.yaw), sy = Math.sin(f.yaw), cx = Math.cos(f.pitch || 0), sx = Math.sin(f.pitch || 0); let best = -1, hit = -1, bd = 1e9, bz = -1e9;
    for (let i = M.skinAt; i < n; i++) {
      const a = V[i * 3] / 3000, b = V[i * 3 + 1] / 3000, c = V[i * 3 + 2] / 3000, w1 = sk[i * 5 + 3] / 255, w2 = sk[i * 5 + 4] / 255; let x = 0, y = 0, z = 0;
      for (let k = 0; k < 3; k++) { const w = k ? k > 1 ? w2 : w1 : 1 - w1 - w2; if (!w) continue; const G = S.G[sk[i * 5 + k]], O = S.O[sk[i * 5 + k]]; x += w * (G[0] * a + G[1] * b + G[2] * c + O[0]); y += w * (G[3] * a + G[4] * b + G[5] * c + O[1]); z += w * (G[6] * a + G[7] * b + G[8] * c + O[2]); }
      y -= f.cy || 0; const u = cy * x + sy * z, t = -sy * x + cy * z, v = cx * y - sx * t, q = sx * y + cx * t, k = 70 / (70 - q), d = Math.hypot(f.x + u * f.s * k - tap[0], f.y - v * f.s * k - tap[1]);
      if (d < bd) { bd = d; best = i; } if (d < 7 && q > bz) { bz = q; hit = i; }
    }
    if (hit < 0) hit = best;
    /* the body in small cubes: next to each other means joined */
    const C = (this.cells ||= {})[f.sex] ||= (() => { const E = .36, map = new Map(), of = new Int32Array(n), c = []; for (let i = 0; i < n; i++) { const p = [V[i * 3] / 3000, V[i * 3 + 1] / 3000, V[i * 3 + 2] / 3000], g = p.map(v => Math.floor(v / E) + 64), k = g[0] + g[1] * 128 + g[2] * 16384; if (!map.has(k)) { map.set(k, c.length); c.push({ k, x: 0, y: 0, z: 0, m: 0, net: [] }); } const q = c[of[i] = map.get(k)]; q.x += p[0]; q.y += p[1]; q.z += p[2]; q.m++; } for (const q of c) { q.x /= q.m; q.y /= q.m; q.z /= q.m; } for (const q of c) for (let a = -1; a < 2; a++) for (let b = -1; b < 2; b++) for (let d = -1; d < 2; d++) { const j = map.get(q.k + a + b * 128 + d * 16384); if (j !== undefined) q.net.push([c[j], j, Math.hypot(q.x - c[j].x, q.y - c[j].y, q.z - c[j].z)]); } return { c, of }; })();
    const D = new Float32Array(C.c.length).fill(1e9), W = .12, Q = Array.from({ length: 400 }, () => []); D[C.of[hit]] = 0; Q[0].push(C.of[hit]);
    for (let q = 0; q < Q.length; q++) for (let j = 0; j < Q[q].length; j++) { const a = Q[q][j]; if (Math.min(Q.length - 1, D[a] / W | 0) !== q) continue; for (const [, b, l] of C.c[a].net) { const e = D[a] + l; if (e < D[b] - 1e-5) { D[b] = e; Q[Math.min(Q.length - 1, e / W | 0)].push(b); } } }
    const F = new Float32Array(n); let max = 0; for (let i = 0; i < n; i++) { const x = V[i * 3] / 3000, y = V[i * 3 + 1] / 3000, z = V[i * 3 + 2] / 3000; let s = 0, m = 0; for (const [q, j] of C.c[C.of[i]].net) { if (D[j] > 1e8) continue; const w = Math.exp(-((x - q.x) ** 2 + (y - q.y) ** 2 + (z - q.z) ** 2) * 14); s += w * D[j]; m += w; } F[i] = m ? s / m : 0; if (F[i] > max) max = F[i]; }
    const gl = this.gl; gl.bindBuffer(gl.ARRAY_BUFFER, this['far' + f.sex]); gl.bufferSubData(gl.ARRAY_BUFFER, 0, F); return max;
  }
  resize(w, h, scale, q = 1, x = 0, y = 0) { this.x = x; this.y = y; const k = Math.min(3, scale * (devicePixelRatio || 1)) * q, W = Math.round(w * k), H = Math.round(h * k); if (this.c.width !== W || this.c.height !== H) { this.c.width = W; this.c.height = H; } this.w = w; this.h = h; this.k = k; }
  draw(figs, time) {
    const gl = this.gl; if (this.dead || (!figs.length && this.blank)) return; gl.viewport(0, 0, this.c.width, this.c.height); gl.disable(gl.SCISSOR_TEST); gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT); this.blank = !figs.length;
    for (const f of figs) {
      if (f.alpha <= .004) continue; const c = f.clip || { x: this.x + this.w / 2, y: this.y + this.h / 2, w: this.w, h: this.h, r: 0 }, k = this.k; const sx = Math.floor((c.x - this.x - c.w / 2) * k) - 1, sy = Math.floor((this.h - c.y + this.y - c.h / 2) * k) - 1; gl.enable(gl.SCISSOR_TEST); gl.scissor(Math.max(0, sx), Math.max(0, sy), Math.max(0, Math.ceil(c.w * k) + 3 + Math.min(0, sx)), Math.max(0, Math.ceil(c.h * k) + 3 + Math.min(0, sy))); gl.clear(gl.DEPTH_BUFFER_BIT);
      const start = ({ p, u }) => { gl.useProgram(p); gl.uniform4f(u.uView, this.w, this.h, this.x, this.y); gl.uniform4f(u.uClip, c.x, c.y, c.w / 2, c.h / 2); gl.uniform1f(u.uRad, Math.min(c.r ?? 0, c.h / 2, c.w / 2)); gl.uniform4f(u.uCam, Math.cos(f.yaw), Math.sin(f.yaw), Math.cos(f.pitch || 0), Math.sin(f.pitch || 0)); gl.uniform4f(u.uPut, f.x, f.y, f.s, f.cy || 0); gl.uniform1f(u.uAlpha, f.alpha); gl.uniform4f(u.uFadeY, ...(f.fadeY || [0, 0, 0, 0])); gl.uniform2f(u.uFadeX, ...(f.fadeX || [0, 0])); return u; };
      if (f.props?.length) { const u = start(this.prop); for (const p of f.props) { const [v, n] = this.props[p.k], m = p.m; gl.uniform4f(u.uTone, ...(p.tone || [0, 0, 0, 1])); gl.uniformMatrix4fv(u.uM, false, [...m[0], 0, ...m[1], 0, ...m[2], 0, ...m[3], 1]); gl.bindVertexArray(v); gl.drawElements(gl.TRIANGLES, n, gl.UNSIGNED_SHORT, 0); } }
      if (f.ghost) continue;
      const u = start(this.fig), s = f.sol, few = f.s < 15, [a, b] = few ? BODY_MESH.few : BODY_MESH.tri; for (let i = 0; i < 21; i++) { const g = s.G[i], o = s.O[i]; for (let r = 0; r < 3; r++) this.bones.set([g[r * 3], g[r * 3 + 1], g[r * 3 + 2], o[r]], i * 12 + r * 4); } gl.uniform4fv(u.uB, this.bones);
      this.near.forEach((g, i) => { this.lit[i + 1] = Math.max(...g.map(q => f.lit[q])); }); gl.uniform1fv(u.uLit, this.lit); gl.uniform1f(u.uCrease, f.sex === 'f' ? 1 : 0); gl.uniform1f(u.uShell, 0); gl.uniform3f(u.uFlow, f.flow ? f.flow.r : 0, f.flow ? 1 : 0, f.flow ? f.flow.base : 0);
      const sp = this.spots ||= new Float32Array(40); sp.fill(0); (f.spots || []).slice(0, 10).forEach((q, i) => sp.set([q.p[0], q.p[1], q.p[2], q.i > .004 ? Math.round(q.r * 10) + Math.min(.499, q.i * .5) : 0], i * 4)); gl.uniform4fv(u.uSpot, sp);
      const all = () => gl.drawElements(gl.TRIANGLES, a + b, gl.UNSIGNED_SHORT, 0), muscles = () => gl.drawElements(gl.TRIANGLES, a, gl.UNSIGNED_SHORT, 0); gl.bindVertexArray(this.vao[f.sex + (few ? 'few' : '')]); gl.enable(gl.CULL_FACE); gl.depthFunc(gl.LEQUAL);
      /* the far side first, then the muscles, then the glass over them */
      gl.depthMask(false); gl.cullFace(gl.FRONT); all(); gl.cullFace(gl.BACK); gl.depthMask(true); gl.colorMask(false, false, false, false); muscles(); gl.colorMask(true, true, true, true); muscles();
      gl.depthMask(false); gl.enable(gl.POLYGON_OFFSET_FILL); gl.polygonOffset(-1, -60); gl.drawElements(gl.TRIANGLES, b, gl.UNSIGNED_SHORT, a * 2); gl.disable(gl.POLYGON_OFFSET_FILL);
      if (f.bloom > .02) { gl.depthMask(true); gl.colorMask(false, false, false, false); all(); gl.colorMask(true, true, true, true); gl.depthMask(false); gl.bindVertexArray(this.vao[f.sex + 'few']); gl.cullFace(gl.FRONT); gl.blendFunc(gl.ONE, gl.ONE); const N = 6; for (let i = 1; i <= N; i++) { gl.uniform1f(u.uShell, .04 + .8 * (i / N) ** 1.3); gl.uniform1f(u.uGlow, .13 * (1 - (i - 1) / N) ** 1.7 * f.bloom); gl.drawElements(gl.TRIANGLES, BODY_MESH.few[0], gl.UNSIGNED_SHORT, 0); } gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA); gl.cullFace(gl.BACK); }
      gl.depthMask(true); gl.disable(gl.CULL_FACE); gl.depthFunc(gl.LESS);
    }
    gl.bindVertexArray(null);
  }
}
/* prop meshes, unit size: cyl runs 0..1 along y */
function PROP_MESH() {
  const lathe = (rings, seg = 28) => { const p = [], n = [], i = []; rings.forEach(([r, y, nr, ny]) => { for (let s = 0; s <= seg; s++) { const a = s / seg * Math.PI * 2; p.push(Math.cos(a) * r, y, Math.sin(a) * r); n.push(Math.cos(a) * nr, ny, Math.sin(a) * nr); } }); for (let r = 0; r < rings.length - 1; r++) for (let s = 0; s < seg; s++) { const a = r * (seg + 1) + s, b = a + seg + 1; i.push(a, b, a + 1, a + 1, b, b + 1); } return { p, n, i }; };
  const ball = [], tor = { p: [], n: [], i: [] }; for (let k = 0; k <= 14; k++) { const a = k / 14 * Math.PI; ball.push([Math.sin(a), Math.cos(a), Math.sin(a), Math.cos(a)]); }
  const A = 36, C = 8, th = .07; for (let a = 0; a <= A; a++) for (let c = 0; c <= C; c++) { const u = a / A * TAU, v = c / C * TAU, r = 1 + Math.cos(v) * th; tor.p.push(Math.cos(u) * r, Math.sin(v) * th, Math.sin(u) * r); tor.n.push(Math.cos(u) * Math.cos(v), Math.sin(v), Math.sin(u) * Math.cos(v)); if (a < A && c < C) { const q = a * (C + 1) + c, w = q + C + 1; tor.i.push(q, w, q + 1, q + 1, w, w + 1); } }
  const box = { p: [], n: [], i: [] }; [[1, 0, 0], [-1, 0, 0], [0, 1, 0], [0, -1, 0], [0, 0, 1], [0, 0, -1]].forEach((n, f) => { const u = [n[1], n[2], n[0]], w = V3.x(n, u); [[-1, -1], [1, -1], [1, 1], [-1, 1]].forEach(([a, b]) => { box.p.push(...n.map((q, i) => q * .5 + u[i] * a * .5 + w[i] * b * .5)); box.n.push(...n); }); box.i.push(f * 4, f * 4 + 1, f * 4 + 2, f * 4, f * 4 + 2, f * 4 + 3); });
  /* an apple: a turned profile with a dimple at both ends */
  const ap = []; for (let k = 0; k <= 30; k++) { const a = k / 30 * Math.PI, r = Math.sin(a) * (1 + .10 * Math.cos(a)), dip = .34 * Math.exp(-((r / .30) ** 2)), y = Math.cos(a) * .92 * (1 + .04 * Math.cos(a)) - Math.sign(Math.cos(a)) * dip * (a < 1.57 ? 1 : .55); ap.push([r, y, 0, 0]); }
  ap.forEach((q, k) => { const p = ap[Math.max(0, k - 1)], n = ap[Math.min(30, k + 1)], dr = n[0] - p[0], dy = n[1] - p[1], l = Math.hypot(dr, dy) || 1; q[2] = -dy / l; q[3] = dr / l; });
  return { apple: lathe(ap, 40), cyl: lathe([[0, 0, 0, -1], [1, 0, 0, -1], [1, 0, 1, 0], [1, 1, 1, 0], [1, 1, 0, 1], [0, 1, 0, 1]]), ball: lathe(ball), ring: tor, box };
}
const PROP = {
  apple: (p, r, tone) => ({ k: 'apple', tone, m: [[r, 0, 0], [0, r, 0], [0, 0, r], p] }),
  leaf: (p, s, tone, R) => { const c = k => [R[k], R[3 + k], R[6 + k]]; return { k: 'ball', tone, m: [c(0).map(q => q * s[0]), c(1).map(q => q * s[1]), c(2).map(q => q * s[2]), p] }; },
  cyl: (a, b, r, tone) => { const d = V3.s(b, a), R = M3.to([0, 1, 0], d), L = V3.l(d), c = k => [R[k], R[3 + k], R[6 + k]]; return { k: 'cyl', tone, m: [c(0).map(q => q * r), c(1).map(q => q * L), c(2).map(q => q * r), a] }; },
  ball: (p, r, tone) => ({ k: 'ball', tone, m: [[r, 0, 0], [0, r, 0], [0, 0, r], p] }),
  ring: (p, r, nrm, tone, ry = r) => { const R = M3.to([0, 1, 0], nrm), c = k => [R[k], R[3 + k], R[6 + k]]; return { k: 'ring', tone, m: [c(0).map(q => q * r), c(1).map(q => q * r), c(2).map(q => q * ry), p] }; },
  box: (p, s, tone, R = M3.id()) => { const c = k => [R[k], R[3 + k], R[6 + k]]; return { k: 'box', tone, m: [c(0).map(q => q * s[0]), c(1).map(q => q * s[1]), c(2).map(q => q * s[2]), p] }; }
};
