/* PART 3 of 3: ORB SHADER
   WAVE is the app's own orb: orbAt() is shaders/orb1.frag of the Flutter app, line for line, and the colours
   are AppOrbPalette. Change it there first, then here. The liquid buttons and the sea around it live only here.

   uRes     target size in px (x, y)
   uOrb     centre x, centre y, radius, birth 0..1
   uPulse   seconds, energy, speak 0..1, flash 0..1.4
   uHalo    gain, light on the sea, room light, ring radius (0 = no ring)
   uDark uMid uHi uWhite uSheen uGlow uFlash uSpill   the palette of the mode
   uHue     turns the lime of the buttons to the colour of the mode
   uRip     two soft rings of light: radius and strength of each (orb units)
   uFill    037: only what is below the rising surface is WAVE. level y (pt), on 0..1, slosh, seconds
   uPool    sea surface y, on 0..1, pillar half width, glow
   uBox[16] every control as a body of liquid: centre x, y, half width, half height (pt)
   uBoxS[16] fill 0..1, kind, where it was touched -1..1, wobble (pt)
            kinds (plus 10 when it sits on another one, like a thumb):
            0 option  1 bright button  2 WAVE's words  3 panel  4 slider channel
   uBoxN    how many, and how far the orb is in front of them
   uSea     64x1 texture: height of the liquid surface, 16 bit in R and G, -90..90 pt */

const ORB_FRAG = `
precision highp float;
uniform vec2 uRes,uOrg;
uniform vec4 uOrb,uPulse,uHalo,uRip,uFill;uniform vec3 uDark,uMid,uHi,uWhite,uSheen,uGlow,uFlash,uSpill;uniform mat3 uHue;
uniform vec4 uPool;uniform sampler2D uSea;uniform float uPt;uniform vec4 uBox[16];uniform vec4 uBoxS[16];uniform vec2 uBoxN;

float hash(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*f*(f*(f*6.-15.)+10.);
  return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
const mat2 T=mat2(1.6,1.2,-1.2,1.6);
float fbm2(vec2 p){float v=.62*noise(p);p=T*p;v+=.38*noise(p);return v;}

/* ---- the app's orb ---- */
float h1(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float n1(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
  return mix(mix(h1(i),h1(i+vec2(1,0)),f.x),mix(h1(i+vec2(0,1)),h1(i+vec2(1,1)),f.x),f.y);}
float fbm(vec2 p){float v=0.,a=.5;for(int i=0;i<5;i++){v+=a*n1(p);p=p*2.03+vec2(1.7,9.2);a*=.35;}return v*1.2655;}
mat2 rot(float a){float c=cos(a),s=sin(a);return mat2(c,-s,s,c);}
const float ORB_R=.52;                      /* its radius in the app's own canvas, which spans -1.5..1.5 */
vec3 orbBody(vec2 n,float r){
  float t=uPulse.x,sp=uPulse.z,z=sqrt(max(0.,1.-r*r));vec3 N=vec3(n,z);
  vec2 q=N.xy*rot(t*.35)*1.6;
  vec2 w=vec2(fbm(q+vec2(t*.25,0.)),fbm(q+vec2(3.1,t*.2)));
  float f=fbm(q*1.3+w*2.2+vec2(0.,-t*.3));
  vec2 c2=vec2(-.18,.08)*rot(t*.6);
  float hole=smoothstep(.75,0.,length(N.xy-c2)+.3*(f-.5));
  vec2 b1=vec2(.35,-.45)*rot(t*.8),b2=vec2(-.4,.35)*rot(-t*.55);
  float blobs=exp(-dot(N.xy-b1,N.xy-b1)*5.)+.7*exp(-dot(N.xy-b2,N.xy-b2)*6.);
  float body=.26+.45*f+.4*blobs;body*=1.-.22*hole*(1.-.35*sp);
  float fres=pow(1.-z,2.2),bottom=smoothstep(-.2,-.9,N.y);
  float lum=clamp(body*.8+fres*1.1+bottom*.3,0.,1.6);
  vec3 c=mix(uDark,uMid,smoothstep(0.,.6,lum));
  c=mix(c,uHi,smoothstep(.55,1.05,lum));
  c=mix(c,uWhite,smoothstep(1.05,1.5,lum)*.8);
  c+=uSheen*pow(max(0.,dot(N,normalize(vec3(-.5,.6,.6)))),18.)*.35;
  return c*uPulse.y;
}
/* q: from the centre, in orb radii, y down. inner 0 leaves the ball out and gives only its light */
vec3 orbAt(vec2 q,float inner){
  float t=uPulse.x,sp=uPulse.z,r=length(q),out1=max(r-1.,0.)*ORB_R;
  vec3 c=uGlow*(exp(-out1*(6.-2.*sp))*.55+exp(-out1*18.)*.35)*uPulse.y*(.8+.25*sin(t*2.1))*uHalo.x;
  float inside=smoothstep(1.02,.82,r)*inner;
  if(inside>.001)c=mix(c,orbBody(vec2(q.x,-q.y),r),inside);
  c=clamp(c+uFlash*uPulse.w*exp(-r*ORB_R*3.),0.,1.);
  float spill=min(1.,.22*uPulse.y)*clamp(1.-(r-.2308)/2.4231,0.,1.)*min(uHalo.x,1.);
  return c+uSpill*spill*(1.-max(c.r,max(c.g,c.b)));
}
float col(float i){vec4 t=texture2D(uSea,vec2((i+.5)/64.,.5));return ((t.x*255.*256.+t.y*255.)/65535.*180.-90.)*uPt;}
float surf(float x){float u=clamp(x/(440.*uPt),0.,1.)*63.,i=floor(u),f=u-i;f=f*f*(3.-2.*f);return uPool.x+mix(col(i),col(min(63.,i+1.)),f);}
/* the sea is the same matter, seen deep: bright skin, slow caustics, dark below */
vec3 deep(vec2 fc,float dp){
  vec2 p=fc/uPt*.0105;float t=uPulse.x;
  float w=fbm2(p*vec2(1.,1.5)+vec2(t*.05,-t*.035)),n=noise(p*vec2(1.5,2.1)+w*2.4+vec2(-t*.06,t*.04)),n2=noise(p*vec2(2.6,3.4)-w*2.1+vec2(t*.05,5.));
  float ln=pow(1.-abs(2.*n-1.),16.)*.55+pow(1.-abs(2.*n2-1.),20.)*.32;
  float f=exp(-dp/88.);
  vec3 c=mix(vec3(.085,.128,.036),vec3(.335,.560,.085),f*(.72+.5*(w-.5)));
  c+=vec3(.26,.40,.09)*ln*(.14+.82*exp(-dp/120.));
  c+=vec3(.42,.52,.24)*exp(-dp/2.6)+vec3(.20,.34,.06)*exp(-dp/13.);
  float o=length(fc-uOrb.xy)/uOrb.z;c+=vec3(.24,.42,.05)*exp(-max(0.,o-.9)*1.7)*uOrb.w;
  return min(c*mix(1.,uHalo.y,.6),vec3(.86,1.,.6));
}
float smin(float a,float b,float k){float h=max(k-abs(a-b),0.)/k;return min(a,b)-h*h*k*.25;}

/* flat, quiet surfaces in the app's own colours; chosen ones fade to lime */
/* paywall card. z 0..1: light comes in from all four edges together, goes a little way and stops. Above 1 the rim stays lit and only the depth moves */
float deepIn(float z){return z>1.?z-1.:z;}
float rimOn(float z){return z>1.?1.:smoothstep(0.,.70,z);}
vec3 boxed(vec2 fc,vec4 b,vec4 s,float d,out float lit){
  vec2 p=(fc-b.xy)/uPt,h=b.zw/uPt;float dp=-d/uPt,v=clamp(p.y/h.y*.5+.5,0.,1.);
  vec3 card=mix(vec3(.150,.153,.142),vec3(.108,.111,.101),v)+vec3(.105,.110,.092)*exp(-abs(dp-.6)/.6)*(1.-.72*v);
  vec3 li=mix(vec3(.800,1.,.300),vec3(.660,.930,.180),v)+vec3(.16,.0,.24)*exp(-abs(dp-1.1)/.9)*(1.-v);float m=0.;
  if(s.y<.5)m=smoothstep(0.,1.,s.x);
  else if(s.y<1.5){m=1.;if(h.y>20.&&h.x>80.){ /* the main button: plain lime. On the paywall (fill 1) it turns dark on the left, lime on the right */
    vec3 plain=mix(vec3(.765,.996,.240),vec3(.545,.715,.400),smoothstep(.52,1.,v)*.85);
    float u=clamp(p.x/h.x*.5+.5,0.,1.);li=mix(vec3(.098,.128,.050),vec3(.225,.340,.065),smoothstep(0.,.56,u));li=mix(li,vec3(.560,.800,.130),smoothstep(.54,.82,u));li=mix(li,vec3(.800,1.,.300),smoothstep(.76,1.,u));
    li=mix(plain,li*(1.05-.12*v),s.x);}}
  else if(s.y<2.5){lit=0.;return vec3(.925,1.,.800);}
  else if(s.y<3.5)m=0.;
  else if(s.y>5.5){ /* a plan on the paywall: dark glass, and the chosen one is lit from its own edge */
    float e=exp(-dp/15.),e2=exp(-abs(dp-1.)/.9);vec3 c0=vec3(.052,.058,.042)+vec3(.20,.27,.09)*e*.55+vec3(.28,.34,.18)*e2*.5;
    float k=deepIn(s.z),on=s.x*rimOn(s.z);vec4 far=vec4(p.y+h.y,h.y-p.y,p.x+h.x,h.x-p.x)/vec4(1.5+1.5*k,3.+22.*k,1.5+1.*k,1.5+1.*k);      /* top, bottom, left, right */
    vec4 g4=exp(-pow(max(far,0.),vec4(1.4)))*vec4(.16,.74,.12,.12);float gl=(1.-(1.-g4.x)*(1.-g4.y)*(1.-g4.z)*(1.-g4.w))*smoothstep(0.,.22,k);
    vec4 w4=exp(-pow(max(vec4(p.y+h.y,h.y-p.y,p.x+h.x,h.x-p.x)/vec4(2.+5.*k,6.+58.*k,2.+4.*k,2.+4.*k),0.),vec4(1.7)));float dg=(1.-(1.-w4.x)*(1.-w4.y)*(1.-w4.z)*(1.-w4.w))*smoothstep(0.,.3,k);      /* the deeper green behind it */
    vec3 c1=mix(vec3(.040,.055,.018),vec3(.150,.315,.028),dg);c1=mix(c1,vec3(.600,.900,.160),gl);c1=mix(c1,vec3(.800,1.,.400),min(1.,e*mix(.05,.32,smoothstep(.62,1.,v))*rimOn(s.z)+e2*.75));
    lit=on;vec3 c2=mix(c0,c1,on);return min(c2,vec3(1.));}
  else {card=vec3(.150,.153,.135);m=smoothstep(.8,-.8,p.x-(-h.x+2.*h.x*s.x));}
  lit=m;return mix(card,li,m);
}
void main(){
  vec2 fc=vec2(gl_FragCoord.x,uRes.y-gl_FragCoord.y)+uOrg;
  vec2 p=(fc-uOrb.xy)/uOrb.z;
  float d=length(p)-1.;
  float R0=uOrb.z,dO=d*R0,sy=1e5,ds=1e5,du=dO;
  if(uPool.y>.001){
    sy=surf(fc.x)+(1.-uPool.y)*160.*uPt;ds=sy-fc.y;
    if(uPool.z>.5){float up=max(0.,sy-fc.y)/uPt,wd=uPool.z*(1.+.12*sin(up*.045+uPulse.x*1.7)+2.4*exp(-up/22.));
      float px=abs(fc.x-uOrb.x-sin(up*.03-uPulse.x*1.3)*uPool.z*.10)-wd;ds=smin(ds,max(px,uOrb.y-fc.y),46.*uPt);}
    du=uOrb.w>.01?smin(dO,ds,min(R0*.95,58.*uPt)*uOrb.w+.01):ds;
  }
  float dB=1e5,best=1e5,top=1e5,glow=0.;vec4 bb=vec4(0.),bs=vec4(0.),tb=vec4(0.),ts=vec4(0.);
  for(int i=0;i<16;i++){if(float(i)>=uBoxN.x)break;vec4 b=uBox[i]*uPt,s=uBoxS[i];if(b.z<uPt)continue;
    vec2 bp=fc-b.xy;float rd=min(min(b.z,b.w),s.y>2.5&&s.y<3.5?26.*uPt:s.y>5.5&&s.y<6.5?30.*uPt:s.y<.5&&b.w>34.*uPt&&abs(b.z-b.w)>2.*uPt?28.*uPt:1e4);vec2 bq=abs(bp)-b.zw+rd;
    float di=length(max(bq,0.))+min(max(bq.x,bq.y),0.)-rd;
    di+=s.w*uPt*(sin(bp.x/uPt*.047+uPulse.x*2.3+float(i)*1.7)+sin(bp.y/uPt*.071-uPulse.x*1.9+float(i)*2.3));
    glow+=(s.y<1.5?0.:s.y<2.5?.5:s.y>5.5&&s.y<6.5?s.x*1.5*rimOn(s.z):0.)*exp(-max(di,0.)/(11.*uPt));
    if(s.y>9.){top=min(top,di);if(top==di){tb=b;ts=s;ts.y-=10.;}}else if(di<best){best=di;bb=b;bs=s;}dB=smin(dB,di,3.*uPt);}
  float dBody=du;
  if(uBoxN.x>.5)du=smin(uPool.y>.001||uOrb.w>.01?du:1e5,dB,8.*uPt);
  float soft=clamp(.07*R0,1.3,2.8*uPt);
  float bO=smoothstep(soft*.9,-soft*1.25,dO)*uOrb.w,cut=1.,gls=1.;
  if(uFill.y>.5){float fx=fc.x/uPt,ly=uFill.x+uFill.z*(fx-220.)*.34+sin(fx*.042+uFill.w*2.9)*5.5+sin(fx*.085-uFill.w*2.32)*2.4;gls=length(fc/uPt-vec2(220.,330.))-92.;cut=smoothstep(-1.,1.4,fc.y/uPt-ly)*smoothstep(.6,-.6,gls);bO*=cut;}
  float body=uPool.y>.001||uBoxN.x>.5?max(bO,mix(smoothstep(soft*.9,-soft*1.25,du),smoothstep(.8*uPt,-.8*uPt,du),step(min(best,top),dBody))):bO;
  body*=cut;
  vec3 col=vec3(0.),halo0=vec3(0.);
  if(body>.002){
    float own=uPool.y>.001||uBoxN.x>.5?smoothstep(.22,uPool.y>.001?-.10:.08,d)*uOrb.w:1.;
    if(own>.002)col=orbAt(p,1.);
    if(own<.998)col=mix(deep(fc,max(0.,-du)/uPt),col,own);
    float bare=step(.5,bs.y)*step(bs.y,1.5);float wb=smoothstep(mix(.7,1.8,bare)*uPt,mix(-.7,.9,bare)*uPt,best)*(1.-own*uBoxN.y*(1.-step(1.5,bs.y)*step(bs.y,2.5)));
    if(wb>.002){float lt;vec3 bc=uHue*boxed(fc,bb,bs,best,lt);col=mix(col,clamp(bc,0.,1.),wb);}
    float wt=smoothstep(.7*uPt,-.7*uPt,top);if(wt>.002){float lt;col=mix(col,clamp(uHue*boxed(fc,tb,ts,top,lt),0.,1.),wt);}
  }
  halo0=max(uHue*vec3(.5,1.,.12),0.)*.13*min(glow,1.);
  vec3 halo=orbAt(p,0.)*uOrb.w+halo0;
  if(uPool.y>.001)halo+=vec3(.55,1.,.12)*(.115*exp(-max(0.,ds)/(30.*uPt))+.05*exp(-max(0.,ds)/(110.*uPt)))*uPool.w*uPool.y;
  float far=clamp(1.-length(fc-uOrb.xy)/(506.*uPt),0.,1.);
  halo+=vec3(.105,.20,.030)*far*far*far*uHalo.z;
  float rl=length(p);halo+=vec3(.60,1.,.24)*(exp(-abs(rl-uRip.x)*15.)*uRip.y+exp(-abs(rl-uRip.z)*15.)*uRip.w);
  float ring=uHalo.w;
  if(ring>0.){float rd=length(p)-ring;halo+=vec3(.62,1.,.30)*(exp(-abs(rd)*9.)*.42+exp(-abs(rd)*2.6)*.10)*clamp(1.35-ring/22.,0.,1.);}
  if(uFill.y>.5)halo*=mix(.34,1.,smoothstep(-60.,2.,gls));  /* clear glass: the same glow is seen straight through it */
  vec3 o=col*body+halo*(1.-body);
  o+=(hash(fc)-.5)/255.*step(.003,o.g);
  o=clamp(o,0.,1.);
  /* colour may never exceed alpha: some browsers and GPUs clip it, which would erase the glow */
  gl_FragColor=vec4(o,max(body,max(o.r,max(o.g,o.b))));
}`;

const DOT_VERT = `attribute vec4 aPos;attribute vec4 aCol;uniform vec2 uRes;varying vec4 vC;varying float vS;
void main(){vC=aCol;vS=aPos.w;gl_Position=vec4(aPos.x/uRes.x*2.-1.,1.-aPos.y/uRes.y*2.,0.,1.);gl_PointSize=aPos.z;}`;
const DOT_FRAG = `precision mediump float;varying vec4 vC;varying float vS;
void main(){vec2 u=(gl_PointCoord-.5)*2.;float r=length(u);
  if(vS>1.5){float cv=smoothstep(1.,.86,r);vec2 h=u-vec2(-.10,.02);float ho=1.-smoothstep(.12,.62,length(h));
    vec3 b=mix(vec3(.42,.70,.10),vec3(.72,1.,.36),smoothstep(.45,1.,r)+.45*smoothstep(-.2,1.,u.y));b=mix(b,vec3(.30,.50,.07),ho*.45);b+=vec3(.35,.35,.25)*smoothstep(.22,.0,length(u-vec2(-.36,-.42)));
    gl_FragColor=vec4(b,1.)*cv*vC.a;return;}
  float a=vS>.5?(exp(-r*r*5.)-.0067)*step(r,1.)+smoothstep(.20,.13,r)*.9:smoothstep(1.,.55,r);vec3 c=min(vC.rgb*clamp(a,0.,1.4),vec3(1.));gl_FragColor=vec4(c,max(c.r,max(c.g,c.b)));}`;
const QUAD_VERT = `attribute vec2 aP;uniform vec4 uQuad;void main(){gl_Position=vec4(mix(uQuad.xy,uQuad.zw,aP*.5+.5),0.,1.);}`;

const VEC4 = ['uOrb', 'uPulse', 'uHalo', 'uRip', 'uFill', 'uPool'], VEC3 = ['uDark', 'uMid', 'uHi', 'uWhite', 'uSheen', 'uGlow', 'uFlash', 'uSpill'];

class OrbRenderer {
  constructor(canvas) {
    this.canvas = canvas; this.quality = 2;
    const gl = this.gl = canvas.getContext('webgl', { alpha: true, premultipliedAlpha: true, antialias: false, powerPreference: 'high-performance' });
    if (!gl) { this.dead = true; return; }
    canvas.addEventListener('webglcontextlost', e => { e.preventDefault(); this.lost = true; });
    canvas.addEventListener('webglcontextrestored', () => { this.lost = false; this.setup(); });
    this.setup();
  }
  setup() {
    const gl = this.gl;
    const make = (v, f) => {
      const p = gl.createProgram();
      for (const [t, s] of [[gl.VERTEX_SHADER, v], [gl.FRAGMENT_SHADER, f]]) {
        const h = gl.createShader(t); gl.shaderSource(h, s); gl.compileShader(h);
        if (!gl.getShaderParameter(h, gl.COMPILE_STATUS)) throw new Error(gl.getShaderInfoLog(h));
        gl.attachShader(p, h);
      }
      gl.bindAttribLocation(p, 0, v === QUAD_VERT ? 'aP' : 'aPos'); if (v !== QUAD_VERT) gl.bindAttribLocation(p, 1, 'aCol');
      gl.linkProgram(p); return p;
    };
    this.orb = make(QUAD_VERT, ORB_FRAG); this.dot = make(DOT_VERT, DOT_FRAG);
    this.loc = {}; for (const u of [...VEC4, ...VEC3, 'uRes', 'uOrg', 'uHue', 'uQuad']) this.loc[u] = gl.getUniformLocation(this.orb, u);
    this.locSea = gl.getUniformLocation(this.orb, 'uSea'); this.locPt = gl.getUniformLocation(this.orb, 'uPt'); this.locB = gl.getUniformLocation(this.orb, 'uBox'); this.locS = gl.getUniformLocation(this.orb, 'uBoxS'); this.locN = gl.getUniformLocation(this.orb, 'uBoxN');
    this.tex = gl.createTexture(); gl.bindTexture(gl.TEXTURE_2D, this.tex); this.texel = new Uint8Array(256);
    for (const [k, v] of [[gl.TEXTURE_MIN_FILTER, gl.NEAREST], [gl.TEXTURE_MAG_FILTER, gl.NEAREST], [gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE], [gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE]]) gl.texParameteri(gl.TEXTURE_2D, k, v);
    this.dotRes = gl.getUniformLocation(this.dot, 'uRes');
    this.quad = gl.createBuffer(); gl.bindBuffer(gl.ARRAY_BUFFER, this.quad);
    gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 1, -1, -1, 1, 1, 1]), gl.STATIC_DRAW);
    this.dots = gl.createBuffer(); this.data = new Float32Array(8 * 400);
    gl.enable(gl.BLEND); gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA);
  }
  /* x, y: the point of the page in its top left corner */
  resize(w, h, scale, x = 0, y = 0) {
    this.x = x; this.y = y;
    const k = Math.min(scale * (window.devicePixelRatio || 1), this.quality);
    const W = Math.round(w * k), H = Math.round(h * k); this.k = k;
    if (this.canvas.width !== W || this.canvas.height !== H) { this.canvas.width = W; this.canvas.height = H; }
  }
  /* frames: list of { u: uniforms in pt, dots: [x,y,size,soft,r,g,b,a] } */
  draw(frames) {
    const gl = this.gl; if (this.dead || this.lost) return;
    const W = this.canvas.width, H = this.canvas.height, k = this.k;
    gl.viewport(0, 0, W, H); gl.clearColor(0, 0, 0, 0); gl.clear(gl.COLOR_BUFFER_BIT);
    for (const f of frames) {
      const u = f.u, o = u.uOrb;
      const bx = f.boxes, pool = u.uPool[1] > .001 || (bx && bx.n > 0);
      if (o[3] > .001 || u.uHalo[3] > 0 || pool) {
        gl.useProgram(this.orb);
        gl.bindBuffer(gl.ARRAY_BUFFER, this.quad); gl.enableVertexAttribArray(0); gl.disableVertexAttribArray(1);
        gl.vertexAttribPointer(0, 2, gl.FLOAT, false, 0, 0);
        if (pool) { for (let i = 0; i < 64; i++) { const v = Math.max(0, Math.min(65535, Math.round((f.sea[i] + 90) / 180 * 65535))); this.texel[i * 4] = v >> 8; this.texel[i * 4 + 1] = v & 255; this.texel[i * 4 + 3] = 255; } gl.bindTexture(gl.TEXTURE_2D, this.tex); gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, 64, 1, 0, gl.RGBA, gl.UNSIGNED_BYTE, this.texel); }
        gl.uniform2f(this.locN, bx ? bx.n : 0, bx ? bx.over : 0); if (bx && bx.n) { gl.uniform4fv(this.locB, bx.a); gl.uniform4fv(this.locS, bx.s); }
        gl.uniform1i(this.locSea, 0); gl.uniform1f(this.locPt, k);
        const big = pool || u.uHalo[2] > .02 || u.uHalo[3] > 0, e = big ? 1e4 : o[2] * 2.9;
        const cl = v => Math.max(-1, Math.min(1, v));
        const qx = o[0] - this.x, qy = o[1] - this.y; gl.uniform4f(this.loc.uQuad, cl((qx - e) * k / W * 2 - 1), cl(1 - (qy + e) * k / H * 2), cl((qx + e) * k / W * 2 - 1), cl(1 - (qy - e) * k / H * 2));
        gl.uniform2f(this.loc.uRes, W, H); gl.uniform2f(this.loc.uOrg, this.x * k, this.y * k);
        gl.uniform4f(this.loc.uOrb, o[0] * k, o[1] * k, Math.max(.5, o[2] * k), o[3]);
        gl.uniform4f(this.loc.uPool, u.uPool[0] * k, u.uPool[1], u.uPool[2] * k, u.uPool[3]);
        for (const n of VEC4) if (n !== 'uOrb' && n !== 'uPool') gl.uniform4fv(this.loc[n], u[n]);
        for (const n of VEC3) gl.uniform3fv(this.loc[n], u[n]);
        gl.uniformMatrix3fv(this.loc.uHue, false, u.uHue);
        gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4);
      }
      const n = Math.min(400, f.dots.length / 8);
      if (n) {
        for (let i = 0; i < n * 8; i++) this.data[i] = f.dots[i];
        for (let i = 0; i < n; i++) { this.data[i * 8] = (this.data[i * 8] - this.x) * k; this.data[i * 8 + 1] = (this.data[i * 8 + 1] - this.y) * k; this.data[i * 8 + 2] *= k; }
        gl.useProgram(this.dot); gl.uniform2f(this.dotRes, W, H);
        gl.bindBuffer(gl.ARRAY_BUFFER, this.dots); gl.bufferData(gl.ARRAY_BUFFER, this.data.subarray(0, n * 8), gl.DYNAMIC_DRAW);
        gl.enableVertexAttribArray(0); gl.enableVertexAttribArray(1);
        gl.vertexAttribPointer(0, 4, gl.FLOAT, false, 32, 0); gl.vertexAttribPointer(1, 4, gl.FLOAT, false, 32, 16);
        gl.drawArrays(gl.POINTS, 0, n);
      }
    }
  }
}
