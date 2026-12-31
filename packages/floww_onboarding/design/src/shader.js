/* PART 3 of 3: ORB SHADER
   Reads only the uniforms below, so it can become a Flutter FragmentProgram:
   replace gl_FragCoord with FlutterFragCoord().xy (already y down there), drop the
   flip in main(), and pass the vec4s in this order. Dust, satellites and beads are
   plain soft circles, so on Flutter they are canvas.drawCircle calls.

   uRes     target size in px (x, y)
   uOrb     centre x, centre y, radius, birth 0..1
   uClock   flow phase of the back, middle and front smoke, general seconds
   uHollow  x, y (orb units), size, depth
   uModeA   skin modes 2 and 3 (cos, sin each)    uModeB  skin modes 4 and 5
   uStretch axis x, axis y, amount, chop
   uLight   gain, warmth, collected light direction x, y
   uHalo    gain, scale, room light, ring radius (0 = no ring)
   uMatter  density, energy, order, gloss
   uStrand  count, length, curl, flare
   uCurrent recomposition, gym, calisthenics, yoga
   uGrain   texture scale, texture stretch, seed x, seed y
   uSpin    inner angle, core filament, fuse 0..1, birthday rings
   uShield  direction x, y, amount, sunrise
   uRip     two soft rings of light: radius and strength of each (orb units)
   uWave    progress, amplitude, phase, visible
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
uniform vec2 uRes;
uniform vec4 uOrb,uClock,uHollow,uModeA,uModeB,uStretch,uLight,uHalo,uMatter,uStrand,uCurrent,uGrain,uSpin,uShield,uWave,uRip,uFill;
uniform vec4 uPool;uniform sampler2D uSea;uniform float uPt;uniform vec4 uBox[16];uniform vec4 uBoxS[16];uniform vec2 uBoxN;

float hash(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*f*(f*(f*6.-15.)+10.);
  return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
mat2 rot(float a){float c=cos(a),s=sin(a);return mat2(c,s,-s,c);}
const mat2 T=mat2(1.6,1.2,-1.2,1.6);
float fbm(vec2 p){float v=.5*noise(p);p=T*p;v+=.25*noise(p);p=T*p;v+=.125*noise(p);p=T*p;v+=.0625*noise(p);p=T*p;v+=.04*noise(p);return v/.9775;}
float fbm2(vec2 p){float v=.62*noise(p);p=T*p;v+=.38*noise(p);return v;}

/* one depth of smoke: two rounds of domain warp give the torn, silky edges */
float smoke(vec2 q,float d,float t){
  vec2 p=rot(uSpin.x*(1.-.3*d))*(q*(1.05+.6*d)+uHollow.xy*.16*d);
  p=p*uGrain.x*vec2(uGrain.y,1./uGrain.y)+uGrain.zw+d*7.31;
  vec2 w=vec2(fbm2(p*1.15+vec2(0.,t)),fbm2(p*1.15+vec2(5.2,1.3)-t));
  vec2 v=vec2(fbm2(p*1.2+1.7*w+vec2(1.7,9.2)),fbm2(p*1.2+1.7*w+vec2(8.3,2.8)));
  return fbm(p*1.05+1.75*v+vec2(t*.4,-t*.3));
}
vec3 ramp(float l){
  vec3 a=vec3(.195,.290,.055),b=vec3(.400,.665,.095),c=vec3(.555,.850,.215),d=vec3(.715,.985,.370),e=vec3(.905,1.,.660);
  return l<.42?mix(a,b,smoothstep(0.,.42,l)):l<.72?mix(b,c,(l-.42)/.30):l<1.?mix(c,d,(l-.72)/.28):mix(d,e,clamp((l-1.)/.5,0.,1.));
}
float waveY(float x,out float dy){          /* the signature: two crests around one trough */
  float w=.40,k=14.4,e=exp(-x*x/(w*w)),A=.115*uWave.y;
  float y=A*e*cos(k*x+uWave.z);dy=-A*e*(k*sin(k*x+uWave.z)+2.*x/(w*w)*cos(k*x+uWave.z));return y;
}
vec3 matter(vec2 q){
  float r2=dot(q,q),z=sqrt(max(0.,1.-r2)),r=sqrt(r2);
  vec2 b=q*(1.+.45*(1.-z));                 /* lens: smoke bends near the rim */
  float t=uClock.w,fuse=uSpin.z;
  float s0=smoke(b,0.,uClock.x),s1=smoke(b,1.,uClock.y),s2=smoke(b,2.,uClock.z);
  float s=s0*.5+s1*.3+s2*.2, k=clamp((s-.5)*1.15,-.3,.3);
  float l=.385+(k*.95+(s1-.5)*.30)*uMatter.x;
  l+=smoothstep(.53,.78,s0+(s2-.5)*.3)*.24*uMatter.y;  /* flat lit patches */
  vec2 a=rot(uSpin.x*.8)*b;
  /* traces: currents */
  float th=atan(a.y,a.x),lr=log(r+.12);
  float arm=cos(2.*th+3.2*lr-t*.55+k*5.);
  l+=uCurrent.x*(smoothstep(.35,1.,arm)*.38-smoothstep(.2,1.,-arm)*.13)*smoothstep(.04,.4,r)-uCurrent.x*.035;
  float col=sin(b.x*7.5+k*7.+sin(b.y*1.4-t*.25)*.6);
  l+=uCurrent.y*(smoothstep(.3,1.,col)*.26-smoothstep(.3,1.,-col)*.13-.04);
  float cr=min(abs(sin((a.x+a.y)*4.2+k*2.6+t*.12)),abs(sin((a.x-a.y)*4.2-k*2.6-t*.1)));
  l+=uCurrent.z*exp(-cr*9.)*.34;
  float rb=b.y-.34*sin(b.x*2.3+t*.28)+k*.35;
  l+=uCurrent.w*(exp(-abs(rb)*6.5)*.40+exp(-abs(rb-.42)*9.)*.24+exp(-abs(rb+.42)*9.)*.24-.06);
  /* traces: order and birthday rings */
  l+=uMatter.z*.24*sin((rot(.35)*b).y*11.+k*4.2)*z;
  l+=uSpin.w*.34*sin(r*21.-uSpin.x*5.+k*2.)*smoothstep(0.,.25,r);
  /* light collects low, and wherever it was pushed */
  float low=dot(q,uLight.zw)+(s2-.5)*.7+(s0-.5)*1.1;
  l+=smoothstep(.42,1.12,low)*.42;
  l+=uShield.w*smoothstep(.15,1.,q.y+k*.5)*.55;
  l=max(l,.20+.28*l);
  l=l<.58?l:.58+(1.-exp(-(l-.58)*1.55))*.46;
  /* the hollow: its focus of attention */
  vec2 hv=(q-uHollow.xy)*vec2(.86,1.16);
  float hd=length(hv)+k*.75+(s2-.5)*.34+(s1-.5)*.34;
  float hs=uHollow.z,hol=(1.-smoothstep(hs*.22,hs*1.5,hd))*uHollow.w;
  l=mix(l,.02+.34*max(0.,s2-.42),hol*.96);
  /* rim */
  float fr=pow(1.-z,2.2);
  l=mix(l,.74,fr*.70);
  vec3 c=ramp(clamp(l,0.,1.15));
  /* filaments: each one is a remembered answer */
  float fil=0.;
  for(int i=0;i<6;i++){float fi=float(i),w=clamp(uStrand.x-fi,0.,1.);
    float an=mix(fi*1.047+uGrain.z*.7+uSpin.x*.55+sin(t*.07+fi)*.25,0.,fuse);
    vec2 u=rot(an)*b;float off=mix(.16+.42*fract(fi*.618+uGrain.w*.11),(fi-2.5)*.035*(1.-fuse),fuse);
    float bend=uStrand.z*.42*sin(u.x*(2.4+fi*.35)+t*.22+fi*2.)*(1.-fuse*.7);
    float dd=abs(u.y-off-bend-k*.42*(1.-fuse));
    float br=.55+.45*sin(t*.35+fi*2.4+u.x*2.);
    fil+=w*br*(exp(-dd*34.)+.28*exp(-dd*9.))*smoothstep(uStrand.y+.25,uStrand.y*.35,abs(u.x));}
  c+=vec3(.36,.36,.20)*fil*(.62+uStrand.w*.8)*(1.-hol*.45)*z;
  /* the reason you started: warmest thread, nearest the core */
  vec2 cq=rot(1.15+sin(t*.11)*.25)*(q-uHollow.xy*.8);
  float cd=abs(cq.y-.055*sin(cq.x*5.5+t*.4)-k*.07);
  c+=uSpin.y*(1.-uWave.w)*vec3(.46,.44,.13)*(exp(-cd*26.)*.70+.22*exp(-cd*8.))*smoothstep(.24+.38*uSpin.y,.02,abs(cq.x));
  /* soft moving highlight */
  vec2 hp=q-vec2(-.34+.08*sin(t*.21),-.46+.05*cos(t*.17));
  c+=vec3(.30,.36,.20)*exp(-dot(hp,hp)*9.)*uMatter.w*.75;
  /* shield: gathered, never broken */
  float sh=dot(normalize(q+1e-4),uShield.xy);
  c+=uShield.z*vec3(.46,.55,.34)*smoothstep(.45,1.,sh)*smoothstep(.45,.93,r);
  c*=uLight.x;c=mix(c,c*vec3(1.18,1.,.72)+vec3(.03,.012,0.),uLight.y);
  c=c/(1.+max(vec3(0.),c-vec3(.70,.92,.34))*vec3(.9,.6,1.4));c=min(c,vec3(.86,1.,.52));
  /* signature */
  if(uWave.w>.001){float dy,y=waveY(q.x,dy);float e0=-.60,e1=e0+1.2*uWave.x;
    float d1=abs(q.y-y)/sqrt(1.+dy*dy);
    if(q.x<e0||q.x>e1){float cx=clamp(q.x,e0,e1),d2,yy=waveY(cx,d2);d1=length(q-vec2(cx,yy));}
    float px=1.6/uOrb.z;
    c=mix(c,vec3(.72,1.,.42),exp(-max(0.,d1-.045)*16.)*.38*uWave.w);
    c=mix(c,vec3(1.),smoothstep(.048+px,.048-px,d1)*uWave.w);}
  return c;
}
float col(float i){vec4 t=texture2D(uSea,vec2((i+.5)/64.,.5));return ((t.x*255.*256.+t.y*255.)/65535.*180.-90.)*uPt;}
float surf(float x){float u=clamp(x/uRes.x,0.,1.)*63.,i=floor(u),f=u-i;f=f*f*(3.-2.*f);return uPool.x+mix(col(i),col(min(63.,i+1.)),f);}
/* the sea is the same matter, seen deep: bright skin, slow caustics, dark below */
vec3 deep(vec2 fc,float dp){
  vec2 p=fc/uPt*.0105;float t=uClock.w;
  float w=fbm2(p*vec2(1.,1.5)+vec2(t*.05,-t*.035)),n=noise(p*vec2(1.5,2.1)+w*2.4+vec2(-t*.06,t*.04)),n2=noise(p*vec2(2.6,3.4)-w*2.1+vec2(t*.05,5.));
  float ln=pow(1.-abs(2.*n-1.),16.)*.55+pow(1.-abs(2.*n2-1.),20.)*.32;
  float f=exp(-dp/88.);
  vec3 c=mix(vec3(.085,.128,.036),vec3(.335,.560,.085),f*(.72+.5*(w-.5)));
  c+=vec3(.26,.40,.09)*ln*(.14+.82*exp(-dp/120.));
  c+=vec3(.42,.52,.24)*exp(-dp/2.6)+vec3(.20,.34,.06)*exp(-dp/13.);
  float o=length(fc-uOrb.xy)/uOrb.z;c+=vec3(.24,.42,.05)*exp(-max(0.,o-.9)*1.7)*uOrb.w;
  return min(c*mix(1.,uLight.x,.6),vec3(.86,1.,.6));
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
  vec2 fc=vec2(gl_FragCoord.x,uRes.y-gl_FragCoord.y);
  vec2 p=(fc-uOrb.xy)/uOrb.z;
  /* the outline is always a true circle; only the inside moves */
  vec2 ax=uStretch.xy,pr=vec2(-ax.y,ax.x);float m=0.;
  vec2 q=ax*dot(p,ax)*exp(-m)+pr*dot(p,pr)*exp(m);
  float ql=length(q);vec2 u=q/max(ql,1e-4);
  vec2 c2=vec2(u.x*u.x-u.y*u.y,2.*u.x*u.y);
  vec2 c3=vec2(c2.x*u.x-c2.y*u.y,c2.x*u.y+c2.y*u.x),c4=vec2(c2.x*c2.x-c2.y*c2.y,2.*c2.x*c2.y);
  vec2 c5=vec2(c3.x*c2.x-c3.y*c2.y,c3.x*c2.y+c3.y*c2.x);
  float R=1.;
  float d=ql-R;
  float R0=uOrb.z,dO=d*R0,sy=1e5,ds=1e5,du=dO;
  if(uPool.y>.001){
    sy=surf(fc.x)+(1.-uPool.y)*160.*uPt;ds=sy-fc.y;
    if(uPool.z>.5){float up=max(0.,sy-fc.y)/uPt,wd=uPool.z*(1.+.12*sin(up*.045+uClock.w*1.7)+2.4*exp(-up/22.));
      float px=abs(fc.x-uOrb.x-sin(up*.03-uClock.w*1.3)*uPool.z*.10)-wd;ds=smin(ds,max(px,uOrb.y-fc.y),46.*uPt);}
    du=uOrb.w>.01?smin(dO,ds,min(R0*.95,58.*uPt)*uOrb.w+.01):ds;
  }
  float dB=1e5,best=1e5,top=1e5,glow=0.;vec4 bb=vec4(0.),bs=vec4(0.),tb=vec4(0.),ts=vec4(0.);
  for(int i=0;i<16;i++){if(float(i)>=uBoxN.x)break;vec4 b=uBox[i]*uPt,s=uBoxS[i];if(b.z<uPt)continue;
    vec2 bp=fc-b.xy;float rd=min(min(b.z,b.w),s.y>2.5&&s.y<3.5?26.*uPt:s.y>5.5&&s.y<6.5?30.*uPt:s.y<.5&&b.w>34.*uPt&&abs(b.z-b.w)>2.*uPt?28.*uPt:1e4);vec2 bq=abs(bp)-b.zw+rd;
    float di=length(max(bq,0.))+min(max(bq.x,bq.y),0.)-rd;
    di+=s.w*uPt*(sin(bp.x/uPt*.047+uClock.w*2.3+float(i)*1.7)+sin(bp.y/uPt*.071-uClock.w*1.9+float(i)*2.3));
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
    float own=uPool.y>.001||uBoxN.x>.5?smoothstep(.22,-.10,d)*uOrb.w:1.;
    if(own>.002){vec2 s=q/R;float sl=length(s);if(sl>.985)s*=.985/sl;col=matter(s);}
    if(own<.998)col=mix(deep(fc,max(0.,-du)/uPt),col,own);
    float bare=step(.5,bs.y)*step(bs.y,1.5);float wb=smoothstep(mix(.7,1.8,bare)*uPt,mix(-.7,.9,bare)*uPt,best)*(1.-own*uBoxN.y*(1.-step(1.5,bs.y)*step(bs.y,2.5)));
    if(wb>.002){float lt;vec3 bc=boxed(fc,bb,bs,best,lt);col=mix(col,bc,wb);}
    float wt=smoothstep(.7*uPt,-.7*uPt,top);if(wt>.002){float lt;col=mix(col,boxed(fc,tb,ts,top,lt),wt);}
  }
  halo0=vec3(.5,1.,.12)*.13*min(glow,1.);
  /* halo, fitted to the radial profile measured in the screenshots */
  float x=max(0.,d*.95)/uHalo.y,g=max(0.,1.-x/1.62);
  float h=(.205*g*g+.17*exp(-x/.115));
  vec3 hc=mix(vec3(.60,1.,.13),vec3(.42,1.,.06),exp(-x*5.));
  vec3 halo=hc*h*uHalo.x*uOrb.w+halo0;
  if(uPool.y>.001)halo+=vec3(.55,1.,.12)*(.115*exp(-max(0.,ds)/(30.*uPt))+.05*exp(-max(0.,ds)/(110.*uPt)))*uPool.w*uPool.y;
  float far=clamp(1.-length(fc-uOrb.xy)/(uRes.x*1.15),0.,1.);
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

const UNIFORMS = ['uRes', 'uOrb', 'uClock', 'uHollow', 'uModeA', 'uModeB', 'uStretch', 'uLight', 'uHalo', 'uMatter', 'uStrand', 'uCurrent', 'uGrain', 'uSpin', 'uShield', 'uWave', 'uRip', 'uFill', 'uPool'];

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
    this.loc = {}; for (const u of UNIFORMS.concat('uQuad')) this.loc[u] = gl.getUniformLocation(this.orb, u);
    this.locSea = gl.getUniformLocation(this.orb, 'uSea'); this.locPt = gl.getUniformLocation(this.orb, 'uPt'); this.locB = gl.getUniformLocation(this.orb, 'uBox'); this.locS = gl.getUniformLocation(this.orb, 'uBoxS'); this.locN = gl.getUniformLocation(this.orb, 'uBoxN');
    this.tex = gl.createTexture(); gl.bindTexture(gl.TEXTURE_2D, this.tex); this.texel = new Uint8Array(256);
    for (const [k, v] of [[gl.TEXTURE_MIN_FILTER, gl.NEAREST], [gl.TEXTURE_MAG_FILTER, gl.NEAREST], [gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE], [gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE]]) gl.texParameteri(gl.TEXTURE_2D, k, v);
    this.dotRes = gl.getUniformLocation(this.dot, 'uRes');
    this.quad = gl.createBuffer(); gl.bindBuffer(gl.ARRAY_BUFFER, this.quad);
    gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 1, -1, -1, 1, 1, 1]), gl.STATIC_DRAW);
    this.dots = gl.createBuffer(); this.data = new Float32Array(8 * 400);
    gl.enable(gl.BLEND); gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA);
  }
  resize(w, h, scale) {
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
        const big = pool || u.uHalo[2] > .02 || u.uHalo[3] > 0, e = big ? 1e4 : o[2] * (1.75 * u.uHalo[1] + 1.6);
        const cl = v => Math.max(-1, Math.min(1, v));
        gl.uniform4f(this.loc.uQuad, cl((o[0] - e) * k / W * 2 - 1), cl(1 - (o[1] + e) * k / H * 2), cl((o[0] + e) * k / W * 2 - 1), cl(1 - (o[1] - e) * k / H * 2));
        gl.uniform2f(this.loc.uRes, W, H);
        gl.uniform4f(this.loc.uOrb, o[0] * k, o[1] * k, Math.max(.5, o[2] * k), o[3]);
        gl.uniform4f(this.loc.uPool, u.uPool[0] * k, u.uPool[1], u.uPool[2] * k, u.uPool[3]);
        for (const n of UNIFORMS) if (n !== 'uRes' && n !== 'uOrb' && n !== 'uPool') gl.uniform4fv(this.loc[n], u[n]);
        gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4);
      }
      const n = Math.min(400, f.dots.length / 8);
      if (n) {
        for (let i = 0; i < n * 8; i++) this.data[i] = f.dots[i];
        for (let i = 0; i < n; i++) { this.data[i * 8] *= k; this.data[i * 8 + 1] *= k; this.data[i * 8 + 2] *= k; }
        gl.useProgram(this.dot); gl.uniform2f(this.dotRes, W, H);
        gl.bindBuffer(gl.ARRAY_BUFFER, this.dots); gl.bufferData(gl.ARRAY_BUFFER, this.data.subarray(0, n * 8), gl.DYNAMIC_DRAW);
        gl.enableVertexAttribArray(0); gl.enableVertexAttribArray(1);
        gl.vertexAttribPointer(0, 4, gl.FLOAT, false, 32, 0); gl.vertexAttribPointer(1, 4, gl.FLOAT, false, 32, 16);
        gl.drawArrays(gl.POINTS, 0, n);
      }
    }
  }
}
