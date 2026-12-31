/* The anatomy layer: one WebGL2 canvas that draws every person on screen.
   A figure = a pose (skeleton) + a place on the phone + which muscles glow. Nothing here knows about the questions.
   Porting note: bodymesh.js holds plain mesh data, muscles.js the painted muscle chart, poses.js the poses. */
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
    if (!v) return set(i, pg);
    if (END[n] || limb === 'foot' || limb === 'fing' || limb === 'clav') { if (END[n] && v.length === 3 && !p[n + '_ang']) { let R = M3.mul(M3.to(M3.ap(pg, rest(n)), v), pg); const tw = p[n + '_tw']; if (tw) { const a = V3.n(v); R = M3.mul(M3.axis(a, Math.cos(tw / 57.3), Math.sin(tw / 57.3)), R); } return set(i, R); } }
    set(i, M3.mul(p.world?.[n] ? M3.id() : pg, M3.eul(...v)));
  });
  return { G, O, P };
}
const jointAt = (s, n, off = [0, 0, 0]) => V3.a(s.P[BONE[n]], M3.ap(s.G[BONE[n]], off));

const FIG_V = `#version 300 es
precision highp float;
layout(location=0) in vec3 aP; layout(location=1) in vec3 aN; layout(location=2) in vec3 aB; layout(location=3) in vec3 aW; layout(location=4) in vec3 aU; layout(location=5) in vec3 aUN; layout(location=6) in float aF;
uniform vec4 uB[63]; uniform vec4 uCam; uniform vec4 uPut; uniform vec2 uView; uniform float uProp; uniform float uPuff; uniform float uSwell[16]; uniform sampler2D uIds; uniform float uLit[16]; uniform vec3 uFlow; out float vL; out float vF;
const vec4 BOX=vec4(${'${X}'},${'${Y0}'},${'${Y1}'},0.);
float near(vec2 uv){ ivec2 s=textureSize(uIds,0); return uLit[int(floor(texelFetch(uIds,clamp(ivec2(uv*vec2(s)),ivec2(0),s-1),0).b*15.+.5))]; }
out vec3 vN; out vec3 vU; out vec3 vUN; out vec3 vR; out vec3 vPos; out vec2 vPx;
void main(){
  vec3 p=aP+aN*uPuff,n=aN; 
  if(uProp<.5){ mat3 R=mat3(0.); vec3 T=vec3(0.); for(int i=0;i<3;i++){ int b=int(aB[i]+.5)*3; vec4 r0=uB[b],r1=uB[b+1],r2=uB[b+2]; float w=aW[i]; R+=w*mat3(r0.x,r1.x,r2.x,r0.y,r1.y,r2.y,r0.z,r1.z,r2.z); T+=w*vec3(r0.w,r1.w,r2.w); } p=R*p+T; n=R*n; }
  else { vec4 r0=uB[0],r1=uB[1],r2=uB[2]; mat3 R=mat3(r0.x,r1.x,r2.x,r0.y,r1.y,r2.y,r0.z,r1.z,r2.z); p=R*p+vec3(r0.w,r1.w,r2.w); n=R*(n/max(vec3(dot(R[0],R[0]),dot(R[1],R[1]),dot(R[2],R[2])),1e-4)); }
  vL=0.; if(uPuff>0.){ vec2 uv=vec2(clamp(abs(aU.x)/BOX.x,0.,1.)*.5,1.-(aU.y-BOX.y)/(BOX.z-BOX.y)); if(aUN.z<0.) uv.x+=.5; for(int i=-4;i<=4;i++) vL+=near(uv+vec2(float(i&1)*.012,float(i)*.011)); vL=smoothstep(.1,.75,vL/9.); }          /* how lit this stretch of the body is, worked out per point so the halo costs little */
  vF=aF; if(uFlow.y>.5) vL*=mix(uFlow.z,1.,1.-smoothstep(uFlow.x-1.4,uFlow.x,aF));
  vPos=p; vU=aU; vUN=aUN; vR=aP;
  p.y-=uPut.w; float cy=uCam.x,sy=uCam.y,cx=uCam.z,sx=uCam.w; p=vec3(cy*p.x+sy*p.z,p.y,-sy*p.x+cy*p.z); n=vec3(cy*n.x+sy*n.z,n.y,-sy*n.x+cy*n.z);
  p=vec3(p.x,cx*p.y-sx*p.z,sx*p.y+cx*p.z); n=vec3(n.x,cx*n.y-sx*n.z,sx*n.y+cx*n.z); vN=n;
  float k=70./(70.-p.z); vec2 px=uPut.xy+vec2(p.x,-p.y)*uPut.z*k; vPx=px;
  gl_Position=vec4(px.x/uView.x*2.-1.,1.-px.y/uView.y*2.,-p.z/40.,1.);
}`;
const FIG_F = `#version 300 es
precision highp float;
in vec3 vN; in vec3 vU; in vec3 vUN; in vec3 vR; in vec3 vPos; in vec2 vPx; in float vL; in float vF; out vec4 o; uniform vec3 uFlow;
uniform sampler2D uMap; uniform sampler2D uIds; uniform float uLit[16]; uniform vec4 uSpot[10]; uniform vec4 uClip; uniform float uRad; uniform float uInk; uniform float uAlpha; uniform float uProp; uniform vec4 uTone; uniform float uTime; uniform vec4 uScan; uniform vec4 uFadeY; uniform vec2 uFadeX; uniform float uGlow; uniform float uBloom; uniform float uShell;
const vec4 BOX=vec4(${'${X}'},${'${Y0}'},${'${Y1}'},0.);
float lit(vec2 uv){ vec2 s=vec2(textureSize(uIds,0)),q=uv*s-.5,f=fract(q); ivec2 b=ivec2(floor(q)); float r=0.; for(int i=0;i<4;i++){ ivec2 d=ivec2(i&1,i>>1); float id=floor(texelFetch(uIds,clamp(b+d,ivec2(0),ivec2(s)-1),0).b*15.+.5); vec2 w=mix(1.-f,f,vec2(d)); r+=uLit[int(id)]*w.x*w.y; } return r; }
void main(){
  vec2 q=abs(vPx-uClip.xy)-uClip.zw+uRad; float cd=length(max(q,0.))+min(max(q.x,q.y),0.)-uRad; float clip=1.-smoothstep(-.6,.6,cd); if(clip<=0.) discard;
  vec3 n=normalize(vN); float nz=abs(n.z), fr=pow(1.-nz,2.3), up=.5+.5*n.y, key=max(0.,dot(n,normalize(vec3(-.45,.62,.64)))), side=max(0.,dot(n,normalize(vec3(.9,.15,.3))));
  vec3 lime=vec3(.765,1.,.239), col; float a=uAlpha;
  /* the halo: thin shells around the lit muscles, light only */
  if(uShell>0.){ float e=pow(nz,1.6); o=vec4(mix(vec3(.45,.86,.06),lime,.35)*vL*uShell*e*uAlpha*clip,0.); return; }
  if(uProp>.5){ float sp=pow(max(0.,dot(n,normalize(vec3(-.32,.52,.79)))),38.); col=mix(vec3(.10,.115,.085),vec3(.62,.68,.55),key*key*.9+fr*.5)*uTone.w+uTone.rgb*(.30+.85*key+fr*.9)+sp*vec3(.95,1.,.82)*.8+fr*vec3(.75,.95,.4)*.35; col=mix(col,vec3(.03,.05,.01)+key*.05,uInk); }
  else {
    vec2 uv=vec2(clamp(abs(vU.x)/BOX.x,0.,1.)*.5,1.-(vU.y-BOX.y)/(BOX.z-BOX.y)); float fm=smoothstep(-.12,.12,normalize(vUN).z); vec4 A=texture(uMap,uv),B=texture(uMap,uv+vec2(.5,0.));
    float line=mix(B.r,A.r,fm), fib=mix(B.g,A.g,fm), L=0.; if(fm>.01) L+=fm*lit(uv); if(fm<.99) L+=(1.-fm)*lit(uv+vec2(.5,0.)); L=clamp(L,0.,1.4); float rim=0.;
    /* the light runs over the skin from where the finger landed: vF is how far this point is from there, along the body */
    if(uFlow.y>.5){ float w=vF+.30*sin(vPos.y*2.3+vPos.x*1.7)*sin(vPos.x*3.1-vPos.y)+(fib-.5)*.7; rim=L*exp(-pow((w-uFlow.x+.75)/.62,2.))*(1.-smoothstep(uFlow.x-.2,uFlow.x+.1,w)); L*=mix(uFlow.z,1.,1.-smoothstep(uFlow.x-.9,uFlow.x,w)); }
    vec3 glass=mix(vec3(.085,.092,.082),vec3(.52,.56,.50),key*.85+.1*up)+vec3(.05,.07,.035)*side; glass*=.74+.42*fib;
    glass+=fr*vec3(.80,.86,.72)*1.2; glass+=line*vec3(.52,.57,.46)*(.55+.6*key);
    vec3 hot=mix(vec3(.17,.30,.03),lime,.18+.82*key)*(.72+.42*fib); hot+=fr*vec3(.9,1.,.55)*.75; hot=mix(hot,vec3(.09,.17,.0),line*.62); hot+=pow(key,9.)*vec3(.7,.8,.5)*.22;
    if(uBloom>0.){                                                   /* light from inside: white hot in the belly of each muscle, deep green where it meets the next */
      float seam=mix(textureLod(uMap,uv+vec2(.5,0.),4.6).r,textureLod(uMap,uv,4.6).r,fm), belly=pow(clamp(1.-seam*2.1,0.,1.),1.5), wave=.90+.10*sin(uTime*1.7-vPos.y*.42), facing=.35+.65*pow(nz,1.3);
      float I=(.16+1.02*belly*facing)*(.80+.34*fib)*(.72+.42*key)*wave;
      vec3 in_=mix(vec3(.05,.13,.0),vec3(.30,.62,.02),smoothstep(.0,.38,I)); in_=mix(in_,vec3(.70,1.,.14),smoothstep(.30,.72,I)); in_=mix(in_,vec3(.95,1.,.66),smoothstep(.72,1.12,I));
      in_=mix(in_,vec3(.03,.08,.0),smoothstep(.25,.9,line)*.80); in_+=fr*vec3(.62,1.,.16)*.55; hot=mix(hot,in_,uBloom); L=min(L,1.); }
    L=max(L,uGlow); col=mix(glass,hot,clamp(L,0.,1.)); col+=rim*vec3(.40,.70,.30)*(1.-.6*line); col+=lime*fr*uGlow*.55; col+=max(0.,L-1.)*lime*.9;
    for(int i=0;i<10;i++){ if(uSpot[i].w<=0.) continue; float s=uSpot[i].w, rr=floor(s)*.1, I=fract(s)*2.; float d=length(vR-uSpot[i].xyz)/rr; float g=exp(-d*d*1.5)*I; vec3 red=mix(vec3(.62,.05,.04),vec3(1.,.27,.20),.25+.75*key)*(.8+.3*line); red=mix(red,vec3(1.,.52,.42),smoothstep(.55,1.1,g)*.55); col=mix(col,red,clamp(g*1.5,0.,.96)); col+=vec3(1.,.16,.10)*exp(-d*d*.55)*I*.26; }
    float sc=vPos.y-uScan.x; col+=lime*(exp(-sc*sc*26.)*1.3+step(0.,sc)*exp(-sc*1.1)*.34)*uScan.y;
    vec3 ink=mix(vec3(.10,.17,.02),vec3(.36,.52,.08),key*.8)*(.8+.3*fib); ink=mix(ink,vec3(.03,.06,0.),line*.7); ink=mix(ink,vec3(.03,.05,.0),clamp(L,0.,1.)*.72); ink+=fr*vec3(.55,.75,.2)*.5; col=mix(col,ink,uInk);
    a*=mix(.86+.14*fr+.14*line,1.,max(uInk,clamp(L,0.,1.)));
  }
  float fd=uFadeY.x==uFadeY.y?1.:smoothstep(uFadeY.x,uFadeY.y,vPx.y); if(uFadeY.z!=uFadeY.w) fd*=1.-smoothstep(uFadeY.z,uFadeY.w,vPx.y); float fx=uFadeX.x==uFadeX.y?1.:smoothstep(uFadeX.x,uFadeX.y,vPx.x);
  a=clamp(a,0.,1.)*clip*fd*fx; o=vec4(min(col,vec3(1.))*a,a);
}`;

class Bodies {
  constructor(canvas) {
    this.c = canvas; const gl = this.gl = canvas.getContext('webgl2', { alpha: true, antialias: true, premultipliedAlpha: true, depth: true, powerPreference: 'high-performance' }); if (!gl) { this.dead = true; return; }
    try { this.init(); } catch (e) { console.warn('body layer off', e); this.dead = true; }
    canvas.addEventListener('webglcontextlost', e => { e.preventDefault(); this.dead = true; }); canvas.addEventListener('webglcontextrestored', () => { this.dead = false; this.init(); });
  }
  init() {
    const gl = this.gl, sh = (t, s) => { const x = gl.createShader(t); gl.shaderSource(x, s); gl.compileShader(x); if (!gl.getShaderParameter(x, gl.COMPILE_STATUS)) throw gl.getShaderInfoLog(x); return x; };
    const boxed = q => q.replace('${X}', CHART.x.toFixed(3)).replace('${Y0}', CHART.y0.toFixed(3)).replace('${Y1}', CHART.y1.toFixed(3)), fs = boxed(FIG_F), p = this.p = gl.createProgram(); gl.attachShader(p, sh(gl.VERTEX_SHADER, boxed(FIG_V))); gl.attachShader(p, sh(gl.FRAGMENT_SHADER, fs)); gl.linkProgram(p); if (!gl.getProgramParameter(p, gl.LINK_STATUS)) throw gl.getProgramInfoLog(p);
    this.u = new Proxy({}, { get: (t, k) => k in t ? t[k] : (t[k] = gl.getUniformLocation(p, k)) }); gl.useProgram(p);
    const M = BODY_MESH, bytes = s => Uint8Array.from(atob(s), c => c.charCodeAt(0)), i16 = s => new Int16Array(bytes(s).buffer), tri = this.tri = new Uint16Array(bytes(M.tri).buffer), P = { m: i16(M.pm), f: i16(M.pf) };
    const norm = p => { const n = new Float32Array(p.length); for (let i = 0; i < tri.length; i += 3) { const [a, b, c] = [tri[i] * 3, tri[i + 1] * 3, tri[i + 2] * 3], x1 = p[b] - p[a], y1 = p[b + 1] - p[a + 1], z1 = p[b + 2] - p[a + 2], x2 = p[c] - p[a], y2 = p[c + 1] - p[a + 1], z2 = p[c + 2] - p[a + 2], x = y1 * z2 - z1 * y2, y = z1 * x2 - x1 * z2, z = x1 * y2 - y1 * x2; for (const q of [a, b, c]) { n[q] += x; n[q + 1] += y; n[q + 2] += z; } } const o = new Int8Array(p.length); for (let i = 0; i < n.length; i += 3) { const l = Math.hypot(n[i], n[i + 1], n[i + 2]) || 1; for (let k = 0; k < 3; k++) o[i + k] = Math.round(n[i + k] / l * 127); } return o; };
    const buf = (d, t = gl.ARRAY_BUFFER) => { const b = gl.createBuffer(); gl.bindBuffer(t, b); gl.bufferData(t, d, gl.STATIC_DRAW); return b; }, F = p => Float32Array.from(p, v => v / 3000);
    const nm = norm(P.m), nf = norm(P.f), B = { ib: buf(tri, gl.ELEMENT_ARRAY_BUFFER), bi: buf(bytes(M.bi)), bw: buf(bytes(M.bw)), pm: buf(F(P.m)), pf: buf(F(P.f)), nm: buf(nm), nf: buf(nf) };
    const at = (i, b, n, t, nrm) => { gl.bindBuffer(gl.ARRAY_BUFFER, b); gl.enableVertexAttribArray(i); gl.vertexAttribPointer(i, n, t, nrm, 0, 0); };
    this.vao = {}; for (const s of 'mf') { const v = this.vao[s] = gl.createVertexArray(); gl.bindVertexArray(v); at(0, B['p' + s], 3, gl.FLOAT, false); at(1, B['n' + s], 3, gl.BYTE, true); at(2, B.bi, 3, gl.UNSIGNED_BYTE, false); at(3, B.bw, 3, gl.UNSIGNED_BYTE, true); at(4, B.pm, 3, gl.FLOAT, false); at(5, B.nm, 3, gl.BYTE, true); this['far' + s] = buf(new Float32Array(P.m.length / 3)); at(6, this['far' + s], 1, gl.FLOAT, false); gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER, B.ib); } this.raw = { m: P.m, f: P.f, bi: bytes(M.bi), bw: bytes(M.bw) };
    /* props: a cylinder, a ball, a ring, a block */
    this.props = {}; for (const [k, g] of Object.entries(PROP_MESH())) { const v = gl.createVertexArray(); gl.bindVertexArray(v); at(0, buf(new Float32Array(g.p)), 3, gl.FLOAT, false); at(1, buf(new Float32Array(g.n)), 3, gl.FLOAT, false); gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER, buf(new Uint16Array(g.i), gl.ELEMENT_ARRAY_BUFFER)); this.props[k] = [v, g.i.length]; } gl.bindVertexArray(null);
    const chart = paintChart(), tex = (min, mag) => { const t = gl.createTexture(); gl.bindTexture(gl.TEXTURE_2D, t); gl.pixelStorei(gl.UNPACK_PREMULTIPLY_ALPHA_WEBGL, false); gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, gl.RGBA, gl.UNSIGNED_BYTE, chart); gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, min); gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, mag); gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE); gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE); return t; };
    gl.activeTexture(gl.TEXTURE0); this.t0 = tex(gl.LINEAR_MIPMAP_LINEAR, gl.LINEAR); gl.generateMipmap(gl.TEXTURE_2D); gl.activeTexture(gl.TEXTURE1); this.t1 = tex(gl.NEAREST, gl.NEAREST);
    gl.uniform1i(this.u.uMap, 0); gl.uniform1i(this.u.uIds, 1); gl.enable(gl.DEPTH_TEST); gl.enable(gl.BLEND); gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA); gl.clearColor(0, 0, 0, 0); this.bones = new Float32Array(252);
  }
  /* how far every point of the skin is from the point under the finger, walking over the body and never through the air.
     A hand hanging next to a thigh is close on the screen and far away here, so the light climbs the arm first */
  flowFrom(f, tap) {
    if (this.dead) return 0; const { bi, bw } = this.raw, V = this.raw[f.sex], n = V.length / 3, S = f.sol, cy = Math.cos(f.yaw), sy = Math.sin(f.yaw), cx = Math.cos(f.pitch || 0), sx = Math.sin(f.pitch || 0); let best = -1, hit = -1, bd = 1e9, bz = -1e9;
    if (!this.net) {                                                    /* who touches whom, with the seams of the mesh sewn together */
      const key = new Map(), id = this.weld = new Int32Array(n), M = this.raw.m; for (let i = 0; i < n; i++) { const k = `${M[i * 3]},${M[i * 3 + 1]},${M[i * 3 + 2]}`; if (!key.has(k)) key.set(k, i); id[i] = key.get(k); }
      const net = this.net = Array.from({ length: n }, () => []), T = this.tri; for (let i = 0; i < T.length; i += 3) for (let k = 0; k < 3; k++) { const a = id[T[i + k]], b = id[T[i + (k + 1) % 3]]; if (a !== b) { net[a].push(b); net[b].push(a); } }
      const seen = this.main = new Int32Array(n).fill(-1); let top = -1, big = 0; for (let i = 0; i < n; i++) if (id[i] === i && seen[i] < 0) { const st = [i]; seen[i] = i; let c = 0; while (st.length) { const a = st.pop(); c++; for (const b of net[a]) if (seen[b] < 0) { seen[b] = i; st.push(b); } } if (c > big) { big = c; top = i; } } for (let i = 0; i < n; i++) seen[i] = +(seen[id[i]] === top);   // the head is its own piece: a tap there starts at the neck
    }
    for (let i = 0; i < n; i++) {
      if (!this.main[i]) continue; const a = V[i * 3] / 3000, b = V[i * 3 + 1] / 3000, c = V[i * 3 + 2] / 3000; let x = 0, y = 0, z = 0;
      for (let k = 0; k < 3; k++) { const w = bw[i * 3 + k] / 255; if (!w) continue; const G = S.G[bi[i * 3 + k]], O = S.O[bi[i * 3 + k]]; x += w * (G[0] * a + G[1] * b + G[2] * c + O[0]); y += w * (G[3] * a + G[4] * b + G[5] * c + O[1]); z += w * (G[6] * a + G[7] * b + G[8] * c + O[2]); }
      y -= f.cy || 0; const u = cy * x + sy * z, t = -sy * x + cy * z, v = cx * y - sx * t, q = sx * y + cx * t, k = 70 / (70 - q), d = Math.hypot(f.x + u * f.s * k - tap[0], f.y - v * f.s * k - tap[1]);
      if (d < bd) { bd = d; best = i; } if (d < 7 && q > bz) { bz = q; hit = i; }
    }
    if (hit < 0) hit = best;
    const id = this.weld, D = new Float32Array(n).fill(1e9), Q = Array.from({ length: 700 }, () => []), W = .06, len = (a, b) => Math.hypot(V[a * 3] - V[b * 3], V[a * 3 + 1] - V[b * 3 + 1], V[a * 3 + 2] - V[b * 3 + 2]) / 3000; D[id[hit]] = 0; Q[0].push(id[hit]); let max = 0;
    for (let q = 0; q < Q.length; q++) for (let j = 0; j < Q[q].length; j++) { const a = Q[q][j], d = D[a]; if (Math.min(Q.length - 1, d / W | 0) !== q) continue; for (const b of this.net[a]) { const e = d + len(a, b); if (e < D[b] - 1e-5) { D[b] = e; Q[Math.min(Q.length - 1, e / W | 0)].push(b); } } }
    for (let i = 0; i < n; i++) { D[i] = D[id[i]]; if (D[i] > 1e8) D[i] = 0; else if (D[i] > max) max = D[i]; }
    const gl = this.gl; gl.bindBuffer(gl.ARRAY_BUFFER, this['far' + f.sex]); gl.bufferSubData(gl.ARRAY_BUFFER, 0, D); return max;
  }
  resize(w, h, scale, q = 1) { const k = Math.min(3, scale * (devicePixelRatio || 1)) * q, W = Math.round(w * k), H = Math.round(h * k); if (this.c.width !== W || this.c.height !== H) { this.c.width = W; this.c.height = H; } this.w = w; this.h = h; this.k = k; }
  draw(figs, time) {
    const gl = this.gl, u = this.u; if (this.dead || (!figs.length && this.blank)) return; gl.viewport(0, 0, this.c.width, this.c.height); gl.disable(gl.SCISSOR_TEST); gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT); this.blank = !figs.length; gl.uniform2f(u.uView, this.w, this.h); gl.uniform1f(u.uTime, time);
    for (const f of figs) {
      if (f.alpha <= .004) continue; const c = f.clip || { x: this.w / 2, y: this.h / 2, w: this.w, h: this.h, r: 0 }, k = this.k; const sx = Math.floor((c.x - c.w / 2) * k) - 1, sy = Math.floor((this.h - c.y - c.h / 2) * k) - 1; gl.enable(gl.SCISSOR_TEST); gl.scissor(Math.max(0, sx), Math.max(0, sy), Math.max(0, Math.ceil(c.w * k) + 3 + Math.min(0, sx)), Math.max(0, Math.ceil(c.h * k) + 3 + Math.min(0, sy))); gl.clear(gl.DEPTH_BUFFER_BIT);
      gl.uniform4f(u.uClip, c.x, c.y, c.w / 2, c.h / 2); gl.uniform1f(u.uRad, Math.min(c.r ?? 0, c.h / 2, c.w / 2)); gl.uniform4f(u.uCam, Math.cos(f.yaw), Math.sin(f.yaw), Math.cos(f.pitch || 0), Math.sin(f.pitch || 0)); gl.uniform4f(u.uPut, f.x, f.y, f.s, f.cy || 0);
      gl.uniform1f(u.uInk, f.ink || 0); gl.uniform1f(u.uGlow, f.glow || 0); gl.uniform1f(u.uBloom, f.bloom || 0); gl.uniform1f(u.uPuff, 0); gl.uniform1f(u.uShell, 0); gl.uniform1f(u.uAlpha, f.alpha); gl.uniform4f(u.uFadeY, ...(f.fadeY || [0, 0, 0, 0])); gl.uniform2f(u.uFadeX, ...(f.fadeX || [0, 0])); gl.uniform4f(u.uScan, f.scan ?? 0, f.scanOn || 0, 0, 0);
      const s = f.sol; gl.uniform1f(u.uProp, 0); for (let i = 0; i < 21; i++) { const g = s.G[i], o = s.O[i]; for (let r = 0; r < 3; r++) this.bones.set([g[r * 3], g[r * 3 + 1], g[r * 3 + 2], o[r]], i * 12 + r * 4); } gl.uniform4fv(u.uB, this.bones);
      gl.uniform1fv(u.uLit, f.lit); gl.uniform3f(u.uFlow, f.flow ? f.flow.r : 0, f.flow ? 1 : 0, f.flow ? f.flow.base : 0); const sp = this.spots ||= new Float32Array(40); sp.fill(0); (f.spots || []).slice(0, 10).forEach((q, i) => sp.set([q.p[0], q.p[1], q.p[2], q.i > .004 ? Math.round(q.r * 10) + Math.min(.499, q.i * .5) : 0], i * 4)); gl.uniform4fv(u.uSpot, sp);
      if (!f.ghost) { gl.enable(gl.CULL_FACE); gl.bindVertexArray(this.vao[f.sex]); if (!f.plain) { gl.colorMask(false, false, false, false); gl.drawElements(gl.TRIANGLES, this.tri.length, gl.UNSIGNED_SHORT, 0); gl.colorMask(true, true, true, true); gl.depthFunc(gl.LEQUAL); } gl.drawElements(gl.TRIANGLES, this.tri.length, gl.UNSIGNED_SHORT, 0); gl.depthFunc(gl.LESS);
        if (f.bloom > .02) { gl.cullFace(gl.FRONT); gl.depthMask(false); gl.blendFunc(gl.ONE, gl.ONE); const N = 9; for (let i = 1; i <= N; i++) { gl.uniform1f(u.uPuff, .05 + 1.45 * (i / N) ** 1.3); gl.uniform1f(u.uShell, .16 * (1 - (i - 1) / N) ** 1.7 * f.bloom); gl.drawElements(gl.TRIANGLES, this.tri.length, gl.UNSIGNED_SHORT, 0); } gl.uniform1f(u.uPuff, 0); gl.uniform1f(u.uShell, 0); gl.cullFace(gl.BACK); gl.depthMask(true); gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA); }
        gl.disable(gl.CULL_FACE); }
      for (const p of f.props || []) { const [v, n] = this.props[p.k], m = p.m; gl.uniform1f(u.uProp, 1); gl.uniform4f(u.uTone, ...(p.tone || [0, 0, 0, 1])); gl.uniform4fv(u.uB, [m[0][0], m[1][0], m[2][0], m[3][0], m[0][1], m[1][1], m[2][1], m[3][1], m[0][2], m[1][2], m[2][2], m[3][2]]); gl.bindVertexArray(v); gl.drawElements(gl.TRIANGLES, n, gl.UNSIGNED_SHORT, 0); }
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
