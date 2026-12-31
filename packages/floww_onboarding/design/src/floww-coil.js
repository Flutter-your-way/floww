/* <floww-coil flex="0..1">: a glossy spring that is as flexible as you are. 0 stands short and stiff, .5 leans over, 1 flows into a full arch.
   Drawn live: one long wire wound round a soft line; the line is a chain of small springs, so every change runs through it as a wave and then comes to rest. No pictures, nothing to load.
   Porting note: line() builds the soft line, the vertex shader winds the wire round it, the fragment shader is a small photo studio (soft boxes) reflected in lacquer. */
{
  const M = 33, TURNS = 40, AROUND = 34, SIDE = 9, RINGS = TURNS * AROUND, PI = Math.PI;
  const VS = `precision highp float;attribute vec2 a;uniform vec4 uC[${M}];uniform mat4 uM;uniform vec3 uEye;uniform float uFlip,uR;varying vec3 vN,vV,vP;varying vec3 vI;
void main(){
  float u=a.x,g=u*${M - 1}.,i=min(floor(g),${M - 2}.),f=g-i;int k=int(i);vec4 c0=uC[k],c1=uC[k+1];vec3 C=vec3(mix(c0.x,c1.x,f),0.,mix(c0.y,c1.y,f));vec2 t=normalize(mix(c0.zw,c1.zw,f));vec3 T=vec3(t.x,0.,t.y),N=vec3(t.y,0.,-t.x);
  float ph=u*${(TURNS * 2 * PI).toFixed(5)},cs=cos(a.y),sn=sin(a.y);vec3 e=cos(ph)*N+vec3(0.,sin(ph),0.);vec3 p=C+e*(uR+cs*.040)+T*sn*.031;vec3 n=normalize(e*cs/.040+T*sn/.031);
  p.z*=uFlip;n.z*=uFlip;vN=n;vP=p;vV=uEye-p;vI=vec3(u,cs,cos(ph));gl_Position=uM*vec4(p,1.);}`;
  const FS = `precision highp float;varying vec3 vN,vV,vP;varying vec3 vI;uniform float uFlip;
float box(vec3 r,vec3 d,vec3 u,float w,float h,float s){vec3 x=normalize(cross(u,d)),y=cross(d,x);float z=dot(r,d);if(z<=0.)return 0.;vec2 q=vec2(dot(r,x),dot(r,y))/z;return smoothstep(w+s,w-s,abs(q.x))*smoothstep(h+s,h-s,abs(q.y));}
void main(){
  vec3 n=normalize(vN),v=normalize(vV),r=reflect(-v,n);if(uFlip<0.){n.z=-n.z;v.z=-v.z;r.z=-r.z;}vec3 Z=vec3(0.,0.,1.);
  vec3 A=vec3(.86,1.,.22),B=vec3(.42,.93,.20),D=vec3(.03,.62,.40),tint=mix(mix(A,B,smoothstep(0.,.5,vI.x)),D,smoothstep(.45,1.,vI.x));tint=pow(tint,vec3(2.2));
  float key=box(r,normalize(vec3(-.55,-.62,.62)),Z,.52,.34,.10),side=box(r,normalize(vec3(.92,-.30,.22)),Z,.16,.9,.08),back=box(r,normalize(vec3(.10,.86,.50)),Z,1.1,.22,.12),up=smoothstep(-.35,1.,r.z);
  float open=smoothstep(-1.,.75,vI.y),occ=mix(.10,1.,open)*mix(.72,1.,smoothstep(-.02,.55,vP.z*uFlip)),fr=.05+.95*pow(1.-max(0.,dot(n,v)),5.);
  float d=max(0.,dot(n,normalize(vec3(-.55,-.62,.62)))),w=max(0.,dot(n,normalize(vec3(.8,-.3,.3)))),b=max(0.,dot(n,normalize(vec3(.1,.86,.5))));
  vec3 c=tint*(.10+.10*up+d*1.05+w*.24+b*.30)*occ;c+=(key*2.3+side*1.2+back*1.0+up*.05)*mix(vec3(1.),tint*1.6,.25)*(.10+fr)*occ*1.5;
  c=1.-exp(-c*1.55);c=pow(c,vec3(1./2.2));float al=1.;if(uFlip<0.){al=.26*smoothstep(-.55,0.,vP.z);}gl_FragColor=vec4(c*al,al);}`;
  /* where the soft line runs when it is fully at flex f: stands, leans, arches. It stretches as it bends */
  const bendAt = f => f * PI, lengthAt = f => 1.08 + 1.95 * Math.max(0, f) ** 1.15 + Math.min(0, f);
  class FlowwCoil extends HTMLElement {
    static observedAttributes = ['flex']; #to = 0; #q = new Float32Array(M); #v = new Float32Array(M); #busy = false; #last = 0; #gl = null; #seen = null; #C = new Float32Array(M * 4); #x = null;
    constructor() { super(); this.attachShadow({ mode: 'open' }).innerHTML = '<style>:host{display:block;aspect-ratio:440/250}canvas{display:block;width:100%;height:100%}</style><canvas aria-hidden="true"></canvas>'; }
    get flex() { return this.#to; } set flex(x) { x = Math.min(1, Math.max(0, +x || 0)); const same = x === this.#to; this.#to = x; if (!this.#gl || this.hasAttribute('still')) { this.#q.fill(x); this.#v.fill(0); this.#x = null; this.#draw(0); return; } if (same) for (let i = 0; i < M; i++) this.#v[i] += 2.2 * i / M; this.#wake(); }
    attributeChangedCallback(_, a, b) { this.flex = b; }
    connectedCallback() {
      const old = this.shadowRoot.querySelector('canvas'), cv = old.cloneNode(); old.replaceWith(cv); const gl = cv.getContext('webgl', { alpha: true, antialias: true, premultipliedAlpha: true }); if (!gl) return; this.#gl = gl;
      const sh = (t, s) => { const q = gl.createShader(t); gl.shaderSource(q, s); gl.compileShader(q); if (!gl.getShaderParameter(q, gl.COMPILE_STATUS) && !gl.isContextLost()) console.error('floww-coil', gl.getShaderInfoLog(q)); return q; }, pr = gl.createProgram(); gl.attachShader(pr, sh(gl.VERTEX_SHADER, VS)); gl.attachShader(pr, sh(gl.FRAGMENT_SHADER, FS)); gl.linkProgram(pr); gl.useProgram(pr); this.U = Object.fromEntries(['uC', 'uM', 'uEye', 'uFlip', 'uR'].map(n => [n, gl.getUniformLocation(pr, n)]));
      const V = new Float32Array((RINGS + 1) * (SIDE + 1) * 2), I = new Uint16Array(RINGS * SIDE * 6); let n = 0, m = 0; for (let i = 0; i <= RINGS; i++) for (let j = 0; j <= SIDE; j++) { V[n++] = i / RINGS; V[n++] = j / SIDE * 2 * PI; if (i < RINGS && j < SIDE) { const q = i * (SIDE + 1) + j; I.set([q, q + 1, q + SIDE + 2, q, q + SIDE + 2, q + SIDE + 1], m); m += 6; } }
      gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer()); gl.bufferData(gl.ARRAY_BUFFER, V, gl.STATIC_DRAW); const l = gl.getAttribLocation(pr, 'a'); gl.enableVertexAttribArray(l); gl.vertexAttribPointer(l, 2, gl.FLOAT, false, 0, 0); gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER, gl.createBuffer()); gl.bufferData(gl.ELEMENT_ARRAY_BUFFER, I, gl.STATIC_DRAW); this.count = m; gl.enable(gl.DEPTH_TEST); gl.enable(gl.BLEND); gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA);
      this.#seen = new ResizeObserver(() => { const w = cv.getBoundingClientRect(), k = Math.min(3, devicePixelRatio || 1), W = Math.max(2, Math.round(w.width * k)), H = Math.max(2, Math.round(w.height * k)); if (cv.width !== W || cv.height !== H) { cv.width = W; cv.height = H; gl.viewport(0, 0, W, H); } this.#draw(0); }); this.#seen.observe(cv);
    }
    disconnectedCallback() { this.#seen?.disconnect(); const gl = this.#gl; this.#gl = null; this.#busy = false; setTimeout(() => { if (!this.isConnected) gl?.getExtension('WEBGL_lose_context')?.loseContext(); }, 0); }
    #line(dt) {
      const C = this.#C, q = this.#q, W = i => .55 + .45 * Math.sin(PI * i / (M - 1)), K = i => Math.min(1, Math.sin(PI * i / (M - 1)) * 1.6); let sum = 0, bent = 0; for (let i = 0; i < M - 1; i++) { sum += W(i + .5); bent += K(i + .5); } let x = 0, z = .034, th = 0, lo = 0, hi = 0;
      for (let i = 0; i < M; i++) { const f = q[i]; C[i * 4] = x; C[i * 4 + 1] = z; C[i * 4 + 2] = Math.sin(th); C[i * 4 + 3] = Math.cos(th); lo = Math.min(lo, x); hi = Math.max(hi, x); const L = lengthAt(f) * W(i + .5) / sum, d = bendAt(f) * K(i + .5) / bent, m = th + d / 2; x += Math.sin(m) * L; z = Math.max(.034, z + Math.cos(m) * L); th += d; }
      const mid = (lo + hi) / 2; this.#x = this.#x == null || !dt ? mid : this.#x + (mid - this.#x) * (1 - Math.exp(-dt * 9)); for (let i = 0; i < M; i++) C[i * 4] -= this.#x;
    }
    #draw(dt) {
      const gl = this.#gl; if (!gl) return; this.#line(dt); const e = [-2.05, -8.6, 2.25], g = [0, 0, .70], d = [e[0] - g[0], e[1] - g[1], e[2] - g[2]], n = v => { const l = Math.hypot(...v); return v.map(q => q / l); }, cr = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]], z = n(d), x = n(cr([0, 0, 1], z)), y = cr(z, x), dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
      const fy = 1 / Math.tan(8.5 * PI / 180), fx = fy * 250 / 440, N = 4, F = 16, A = -(F + N) / (F - N), B = -2 * F * N / (F - N), t = [-dot(x, e), -dot(y, e), -dot(z, e)], P = new Float32Array(16); for (let c = 0; c < 4; c++) { const X = c < 3 ? x[c] : t[0], Y = c < 3 ? y[c] : t[1], Q = c < 3 ? z[c] : t[2]; P[c * 4] = fx * X; P[c * 4 + 1] = fy * Y; P[c * 4 + 2] = A * Q + (c === 3 ? B : 0); P[c * 4 + 3] = -Q; }
      gl.clearColor(0, 0, 0, 0); gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT); gl.uniform4fv(this.U.uC, this.#C); gl.uniformMatrix4fv(this.U.uM, false, P); gl.uniform3fv(this.U.uEye, e); gl.uniform1f(this.U.uR, .40); for (const f of [-1, 1]) { gl.uniform1f(this.U.uFlip, f); gl.drawElements(gl.TRIANGLES, this.count, gl.UNSIGNED_SHORT, 0); if (f < 0) gl.clear(gl.DEPTH_BUFFER_BIT); }
    }
    #wake() { if (this.#busy) return; this.#busy = true; this.#last = 0; requestAnimationFrame(this.#run); }
    #run = now => {
      if (!this.#gl) { this.#busy = false; return; } const dt = this.#last ? Math.min(.05, (now - this.#last) / 1000) : 1 / 60, q = this.#q, v = this.#v, T = this.#to, S = 8, h = dt / S; this.#last = now; let far = 0;
      for (let s = 0; s < S; s++) { for (let i = 0; i < M; i++) { const l = i ? q[i - 1] : T, r = i < M - 1 ? q[i + 1] : q[i]; v[i] += ((T - q[i]) * 26 + (l + r - 2 * q[i]) * 420 - v[i] * 6.2) * h; } for (let i = 0; i < M; i++) q[i] += v[i] * h; }
      for (let i = 0; i < M; i++) far = Math.max(far, Math.abs(T - q[i]) + Math.abs(v[i]) * .12); if (far < .0012) { q.fill(T); v.fill(0); this.#draw(dt); this.#busy = false; this.dispatchEvent(new Event('rest')); return; } this.#draw(dt); requestAnimationFrame(this.#run);
    };
  }
  customElements.get('floww-coil') || customElements.define('floww-coil', FlowwCoil);
}
