'use strict';
/* Everything visible: textures, merged map geometry, characters, particles, camera. */
if(!window.THREE){$('loadmsg').textContent='Kunde inte ladda 3D-biblioteket. Kontrollera anslutningen och ladda om sidan.';throw new Error('three saknas')}
const T=THREE;let R;
try{R=new T.WebGLRenderer({canvas:$('c'),antialias:true,powerPreference:'high-performance'})}catch(e){$('loadmsg').textContent='Webbläsaren saknar WebGL, som spelet behöver.';throw e}
R.shadowMap.enabled=true;R.shadowMap.type=T.PCFSoftShadowMap;R.outputEncoding=T.sRGBEncoding;R.toneMapping=T.ACESFilmicToneMapping;
const scene=new T.Scene(),cam=new T.PerspectiveCamera(70,1,.08,400);
const calm=matchMedia('(prefers-reduced-motion:reduce)').matches;

const THEMES={
 varv:{sky:['#04121a','#143f47','#3f7f7c'],fog:'#235456',near:22,far:100,hemi:['#7fbfc0','#2a2430',.5],sun:['#ffe0b0',1.05],exp:.86,part:'regn',wall:'plat',step:'sten',disc:'#fff0cf'},
 skola:{sky:['#1b2546','#7a5a78','#f0a070'],fog:'#a87774',near:26,far:120,hemi:['#c9b8dc','#5a4a34',.8],sun:['#ffc48a',1.55],exp:1,part:'lov',wall:'panel',step:'gras',disc:'#ffd9a0'},
 bad:{sky:['#0a1a33','#2f5f80','#a5c9c8'],fog:'#5c8b9b',near:16,far:80,hemi:['#a8d0e2','#2a3c46',.6],sun:['#dcebff',1],exp:.78,part:'dimma',wall:'badhytt',step:'sten',disc:'#f4fbff'},
 guld:{sky:['#33204a','#b5524a','#ffc15e'],fog:'#c9805a',near:28,far:130,hemi:['#ffcfa6','#6a4028',.72],sun:['#ffb066',1.75],exp:.98,part:'damm',wall:'brada',step:'sand',disc:'#fff0b8'}
};
const rnd=(s=>()=>(s=(s*16807)%2147483647)/2147483647)(77);
function tex(w,h,draw){const c=document.createElement('canvas');c.width=w;c.height=h;draw(c.getContext('2d'),w,h);const t=new T.CanvasTexture(c);t.wrapS=t.wrapT=T.RepeatWrapping;t.anisotropy=8;t.encoding=T.sRGBEncoding;t.userData={c};return t}
const speck=(g,w,h,n,cols,a,sw=8,sh=4)=>{for(let i=0;i<n;i++){g.globalAlpha=a*(.4+rnd()*.6);g.fillStyle=cols[floor(rnd()*cols.length)];g.fillRect(rnd()*w,rnd()*h,1+rnd()*sw,1+rnd()*sh)}g.globalAlpha=1};
const plate=(b,d,l)=>tex(512,512,(g,w,h)=>{g.fillStyle=b;g.fillRect(0,0,w,h);for(let i=0;i<70;i++){g.fillStyle=i%2?d:l;g.globalAlpha=.05+rnd()*.1;g.fillRect(rnd()*w,rnd()*h*.6,4+rnd()*26,60+rnd()*300)}g.globalAlpha=1;speck(g,w,h,900,[d,l],.16,7,5);
 for(const y of[0,h/2]){g.fillStyle=d;g.fillRect(0,y,w,6);g.fillStyle=l;g.globalAlpha=.7;g.fillRect(0,y+6,w,2);g.globalAlpha=1;for(let i=16;i<w;i+=32){g.fillStyle=d;g.beginPath();g.arc(i+1,y+22,6,0,7);g.fill();g.fillStyle=l;g.beginPath();g.arc(i,y+20,4.5,0,7);g.fill()}
  for(let i=0;i<9;i++){const x=rnd()*w,q=g.createLinearGradient(0,y+22,0,y+130);q.addColorStop(0,'#3a160c99');q.addColorStop(1,'#3a160c00');g.fillStyle=q;g.fillRect(x,y+22,3+rnd()*9,108)}}g.fillStyle=d;g.fillRect(0,0,6,h);g.fillStyle=l;g.globalAlpha=.6;g.fillRect(6,0,2,h);g.globalAlpha=1});
const boards=(b,d,l,vert,n=8,alt)=>tex(512,512,(g,w,h)=>{const s=w/n;for(let i=0;i<n;i++){g.fillStyle=alt&&i%2?alt:b;vert?g.fillRect(i*s,0,s,h):g.fillRect(0,i*s,w,s);g.save();g.beginPath();vert?g.rect(i*s,0,s,h):g.rect(0,i*s,w,s);g.clip();
  for(let k=0;k<26;k++){g.globalAlpha=.05+rnd()*.1;g.fillStyle=rnd()<.5?d:l;const p=i*s+rnd()*s,q=rnd()*w,len=60+rnd()*300;vert?g.fillRect(p,q-60,1+rnd()*3,len):g.fillRect(q-60,p,len,1+rnd()*3)}g.restore();
  g.globalAlpha=.75;g.fillStyle=d;vert?g.fillRect(i*s,0,4,h):g.fillRect(0,i*s,w,4);g.globalAlpha=.5;g.fillStyle=l;vert?g.fillRect(i*s+4,0,2,h):g.fillRect(0,i*s+4,w,2);g.globalAlpha=1}speck(g,w,h,240,[d,l],.14,16,3)});
const TX={};const tx=(k,f)=>TX[k]||(TX[k]=f());
const MATS={
 plat:()=>plate('#a83c2a','#5d1b12','#dc7c5c'),cont:()=>plate('#2b7370','#123f3f','#65b3a6'),low:()=>plate('#74817a','#3c4844','#b4bfb6'),
 panel:()=>boards('#d9a53a','#8a5f1c','#f3cd74',true,9),panelIn:()=>boards('#9fb7a4','#5e7a69','#c9dac8',true,8),
 badhytt:()=>boards('#eef0e6','#93a5a6','#ffffff',true,8,'#4f98a3'),brada:()=>boards('#9a5b3a','#4a2616','#c98a5c',false,9),bradaIn:()=>boards('#7a4c34','#3a2015','#a8734e',true,9),
 halm:()=>tex(256,256,(g,w,h)=>{g.fillStyle='#c99a3e';g.fillRect(0,0,w,h);speck(g,w,h,1800,['#8c6420','#efc766','#dcb04e'],.6,34,2);g.fillStyle='#7c3b22';g.fillRect(0,60,w,7);g.fillRect(0,185,w,7)}),
 lada:()=>boards('#b98952','#6b4422','#dcb27c',false,5),
 sten:()=>tex(1024,1024,(g,w,h)=>{g.fillStyle='#66786f';g.fillRect(0,0,w,h);speck(g,w,h,5200,['#526259','#7a8d83','#8b9b90','#45544d'],.35,16,8);g.globalAlpha=.5;g.fillStyle='#3f4f49';for(let i=0;i<2;i++){g.fillRect(0,i*512,w,4);g.fillRect(i*512,0,4,h)}g.globalAlpha=.22;g.fillStyle='#22302d';for(let i=0;i<14;i++){g.beginPath();g.ellipse(rnd()*w,rnd()*h,20+rnd()*80,12+rnd()*40,rnd()*3,0,7);g.fill()}g.globalAlpha=.6;g.strokeStyle='#3d4b46';g.lineWidth=2;for(let i=0;i<9;i++){let x=rnd()*w,y=rnd()*h;g.beginPath();g.moveTo(x,y);for(let k=0;k<6;k++){x+=(rnd()-.5)*90;y+=rnd()*50;g.lineTo(x,y)}g.stroke()}g.globalAlpha=1}),
 gras:()=>tex(1024,1024,(g,w,h)=>{g.fillStyle='#66703a';g.fillRect(0,0,w,h);speck(g,w,h,15000,['#4d5a2c','#7f8a48','#8f8a4a','#5b6733','#a3955a'],.5,3,11);speck(g,w,h,420,['#d98a3a','#c4562e','#e8b850'],.9,9,7)}),
 sand:()=>tex(1024,1024,(g,w,h)=>{g.fillStyle='#c98f5c';g.fillRect(0,0,w,h);speck(g,w,h,8000,['#b27a4a','#dba873','#a56f43','#e6bb88'],.34,20,4);g.globalAlpha=.16;g.strokeStyle='#7d4e2e';g.lineWidth=5;for(let i=0;i<16;i++){g.beginPath();const y=rnd()*h;g.moveTo(0,y);g.bezierCurveTo(w*.3,y+40,w*.6,y-40,w,y);g.stroke()}g.globalAlpha=1}),
 asfalt:()=>tex(512,512,(g,w,h)=>{g.fillStyle='#57565c';g.fillRect(0,0,w,h);speck(g,w,h,5000,['#454449','#6b6a70','#7d7b80'],.4,4,4)}),
 dack:()=>boards('#8f8471','#4d463b','#b9ad97',true,6),tra:()=>boards('#8a5f3c','#432a18','#b3835a',true,6),golv:()=>boards('#a5784a','#5a3b20','#cb9d6b',true,8),
 vatten:()=>tex(512,512,(g,w,h)=>{g.fillStyle='#2b7f8c';g.fillRect(0,0,w,h);for(let i=0;i<170;i++){g.globalAlpha=.1+rnd()*.25;g.strokeStyle=rnd()<.6?'#8fdbd8':'#14505f';g.lineWidth=1+rnd()*3;const x=rnd()*w,y=rnd()*h,l=20+rnd()*70;g.beginPath();g.moveTo(x,y);g.quadraticCurveTo(x+l/2,y-8+rnd()*16,x+l,y);g.stroke()}g.globalAlpha=1})
};
const matCache={};
function mt(k){if(matCache[k])return matCache[k];const t=tx(k,MATS[k]);return matCache[k]=new T.MeshStandardMaterial({map:t,bumpMap:t,bumpScale:.018,roughness:['plat','cont','low'].includes(k)?.62:.9,metalness:['plat','cont','low'].includes(k)?.25:0})}
function col(c,o={}){const k=c+JSON.stringify(o);return matCache[k]||(matCache[k]=new T.MeshStandardMaterial({color:new T.Color(c).convertSRGBToLinear(),roughness:.8,...o}))}
function lit(c){const k='lit'+c;return matCache[k]||(matCache[k]=new T.MeshBasicMaterial({color:new T.Color(c).convertSRGBToLinear(),toneMapped:false}))}
const glowTex=tex(128,128,(g)=>{const q=g.createRadialGradient(64,64,2,64,64,64);q.addColorStop(0,'#ffffffcc');q.addColorStop(.25,'#ffffff55');q.addColorStop(1,'#ffffff00');g.fillStyle=q;g.fillRect(0,0,128,128)});
function glow(c,s,o=.8){const m=new T.Sprite(new T.SpriteMaterial({map:glowTex,color:c,transparent:true,opacity:o,blending:T.AdditiveBlending,depthWrite:false}));m.scale.setScalar(s);return m}

/* ---------- Merged static geometry ---------- */
function boxG(w,h,d,uv){const g=new T.BoxGeometry(w,h,d);if(uv){const a=g.attributes.uv,s=[[d,h],[d,h],[w,d],[w,d],[w,h],[w,h]];for(let i=0;i<24;i++){const q=s[i>>2];a.setXY(i,a.getX(i)*q[0]/uv,a.getY(i)*q[1]/uv)}}return g}
class Batch{constructor(){this.m=new Map()}
 geo(mat,g,x=0,y=0,z=0,ry=0,rx=0,rz=0){const q=g.index?g.toNonIndexed():g;if(q!==g)g.dispose();q.applyMatrix4(new T.Matrix4().compose(new T.Vector3(x,y,z),new T.Quaternion().setFromEuler(new T.Euler(rx,ry,rz)),new T.Vector3(1,1,1)));(this.m.get(mat)||this.m.set(mat,[]).get(mat)).push(q)}
 box(mat,w,h,d,x,y,z,uv=0,ry=0,rx=0,rz=0){this.geo(mat,boxG(w,h,d,uv),x,y,z,ry,rx,rz)}
 cyl(mat,a,b,h,x,y,z,n=10,rx=0,rz=0){this.geo(mat,new T.CylinderGeometry(a,b,h,n),x,y,z,0,rx,rz)}
 done(){const G=new T.Group();for(const[mat,l]of this.m){let n=0;for(const g of l)n+=g.attributes.position.count;const P=new Float32Array(n*3),N=new Float32Array(n*3),U=new Float32Array(n*2);let o=0;for(const g of l){P.set(g.attributes.position.array,o*3);N.set(g.attributes.normal.array,o*3);U.set(g.attributes.uv.array,o*2);o+=g.attributes.position.count;g.dispose()}
   const b=new T.BufferGeometry();b.setAttribute('position',new T.BufferAttribute(P,3));b.setAttribute('normal',new T.BufferAttribute(N,3));b.setAttribute('uv',new T.BufferAttribute(U,2));const e=new T.Mesh(b,mat);e.castShadow=!mat.isMeshBasicMaterial&&!mat.transparent;e.receiveShadow=true;G.add(e)}return G}}

/* ---------- Characters ---------- */
const grp=(...a)=>{const g=new T.Group();if(a.length)g.add(...a);return g};
const M3=(g,m,x=0,y=0,z=0)=>{const e=new T.Mesh(g,m);e.position.set(x,y,z);e.castShadow=true;return e};
const bx=(w,h,d,m,x,y,z)=>M3(new T.BoxGeometry(w,h,d),m,x,y,z),cyl=(a,b,h,m,x,y,z,n=16)=>M3(new T.CylinderGeometry(a,b,h,n),m,x,y,z),ball=(r,m,x,y,z)=>M3(new T.SphereGeometry(r,18,14),m,x,y,z),tor=(r,t,m,x,y,z)=>{const e=M3(new T.TorusGeometry(r,t,8,24),m,x,y,z);e.rotation.x=PI/2;return e};
function lathe(p,m,x=0,y=0,z=0){return M3(new T.LatheGeometry(p.map(q=>new T.Vector2(q[0],q[1])),20),m,x,y,z)}
// jointed limb: upper part, bending lower part, end piece
function limb(m,m2,len,r,x,y,end){const h=len/2,lo=grp(ball(r*.95,m2),cyl(r*.95,r*.75,h,m2,0,-h/2,0,10));if(end){end.position.y-=h;lo.add(end)}lo.position.y=-h;const g=grp(ball(r*1.1,m),cyl(r*1.05,r*.95,h,m,0,-h/2,0,10),lo);g.position.set(x,y,0);g.userData.lo=lo;return g}
const boot=(m,s=1)=>grp(bx(.16*s,.13*s,.32*s,m,0,.02,.06*s),bx(.17*s,.04,.34*s,col('#15100e'),0,-.05,.06*s));
function survivorModel(){const coat=col('#efb52f',{roughness:.45}),dk=col('#1f363b'),skin=col('#d99b74'),red=col('#cf4327'),wh=col('#efe8d6');
 const b=grp(lathe([[.33,.7],[.3,.9],[.21,1.2],[.2,1.42],[.1,1.5]],coat),cyl(.075,.085,.1,skin,0,1.52,0),ball(.155,skin,0,1.66,.01),cyl(.31,.33,.05,wh,0,.86,0),bx(.03,.5,.02,wh,0,1.12,.235),
  lathe([[.29,1.68],[.2,1.72],[.175,1.76],[.15,1.87],[0,1.91]],coat),bx(.26,.34,.15,red,0,1.2,-.26),bx(.2,.1,.05,col('#8f2b19'),0,1.12,-.35),cyl(.06,.06,.3,dk,0,1.41,-.27));b.children[8].rotation.z=PI/2;
 for(const s of[-1,1])b.add(ball(.02,dk,s*.055,1.67,.15),bx(.05,.32,.03,red,s*.12,1.26,.19));
 const g=grp(b,limb(dk,dk,.74,.085,-.12,.78,boot(red)),limb(dk,dk,.74,.085,.12,.78,boot(red)),limb(coat,coat,.56,.07,-.25,1.38,ball(.065,skin)),limb(coat,coat,.56,.07,.25,1.38,ball(.065,skin)));
 const[,L,Q,A,B]=g.children;g.userData={b,L,R:Q,A,B,armY:0};return g}
function killerModel(id){const ink=col('#171a1d'),iron=col('#33393c',{metalness:.6,roughness:.45}),brass=col('#c8932f',{metalness:.7,roughness:.35});let b,L,Q,A,B,tip,glowC;
 if(id==='vakt'){const c=col('#22333e'),red=col('#b93b25');glowC='#ffd98a';
  b=grp(lathe([[.5,.62],[.44,.9],[.3,1.35],[.31,1.7],[.16,1.88]],c),tor(.26,.075,red,0,1.84,0),bx(.13,.6,.05,red,.13,1.52,.29),bx(.05,1,.02,ink,0,1.2,.36),cyl(.33,.34,.07,ink,0,1.28,0));
  for(let i=0;i<4;i++)b.add(ball(.028,brass,.08,1.15+i*.16,.37-i*.025));
  b.add(cyl(.17,.17,.36,lit('#ffd27a'),0,2.13,0,8),cyl(.2,.22,.06,ink,0,1.94,0,8),cyl(.05,.29,.17,ink,0,2.4,0,8),tor(.06,.015,ink,0,2.53,0),glow('#ffbf66',1.7,.55));b.children[b.children.length-1].position.set(0,2.13,.1);
  for(let i=0;i<8;i++)b.add(bx(.02,.38,.02,ink,.185*cos(i*PI/4+.39),2.13,.185*sin(i*PI/4+.39)));for(const s of[-1,1])b.add(ball(.13,c,s*.33,1.72,0));
  L=limb(ink,ink,.95,.1,-.17,1,boot(ink,1.2));Q=limb(ink,ink,.95,.1,.17,1,boot(ink,1.2));A=limb(c,c,.86,.09,-.37,1.72,ball(.085,col('#8d7a68')));tip=grp(ball(.085,col('#8d7a68')),cyl(.035,.06,.85,col('#5e3d22'),0,-.05,.36,8),tor(.052,.012,brass,0,-.05,.66));tip.children[1].rotation.x=PI/2;tip.children[2].rotation.x=0;B=limb(c,c,.86,.09,.37,1.72,tip)}
 if(id==='panna'){const c=col('#a8492a',{metalness:.45,roughness:.5});glowC='#ff7a2f';
  b=grp(lathe([[.2,.78],[.5,.9],[.66,1.2],[.68,1.5],[.55,1.82],[.3,1.98]],c),tor(.67,.045,iron,0,1.2,0),tor(.675,.045,iron,0,1.52,0),cyl(.3,.34,.14,iron,0,2,0),lathe([[.29,2.02],[.31,2.2],[.22,2.42],[0,2.5]],brass));
  for(let i=0;i<16;i++){const a=i*PI/8;b.add(ball(.028,brass,.7*cos(a),1.2,.7*sin(a)),ball(.028,brass,.7*cos(a),1.52,.7*sin(a)))}
  const port=(r,y,z)=>{const e=cyl(r,r,.06,lit('#ff7428'),0,y,z,20),q=M3(new T.TorusGeometry(r,.04,8,22),iron,0,y,z+.02);e.rotation.x=PI/2;b.add(e,q)};port(.13,2.22,.27);port(.24,1.35,.64);for(let i=-2;i<3;i++)b.add(bx(.025,.44,.04,iron,i*.09,1.35,.69));
  for(const s of[-1,1]){b.add(cyl(.09,.12,.85,iron,s*.3,2.08,-.42),cyl(.13,.1,.12,iron,s*.3,2.52,-.42),cyl(.05,.05,.7,brass,s*.5,1.5,-.42));b.add(ball(.2,iron,s*.68,1.7,0))}
  const g=glow('#ff7a30',2,.5);g.position.set(0,1.4,.85);b.add(g);
  L=limb(iron,iron,.8,.15,-.28,.86,boot(ink,1.6));Q=limb(iron,iron,.8,.15,.28,.86,boot(ink,1.6));A=limb(iron,iron,.85,.13,-.78,1.7,grp(ball(.2,brass),bx(.3,.08,.3,iron,0,.12,0)));B=limb(iron,iron,.85,.13,.78,1.7,grp(ball(.2,brass),bx(.3,.08,.3,iron,0,.12,0)))}
 if(id==='nit'){const c=col('#5d3f30'),ap=col('#c9b58c'),st=col('#d8d2c2');glowC='#7cf0d8';
  b=grp(lathe([[.2,.95],[.24,1.15],[.22,1.45],[.31,1.85],[.13,2.02]],c),bx(.44,1.05,.05,ap,0,1.18,.23),bx(.3,.36,.05,ap,0,1.72,.26),cyl(.255,.265,.07,ink,0,1.2,0),cyl(.08,.08,.12,st,0,2.06,0),lathe([[.17,2.08],[.2,2.2],[.19,2.42],[.1,2.54],[0,2.56]],iron),bx(.3,.36,.06,iron,0,2.27,.17),bx(.22,.065,.03,lit('#7cf0d8'),0,2.33,.205));
  for(const s of[-1,1])b.add(cyl(.04,.04,.06,brass,s*.2,2.33,0),bx(.05,.55,.03,ink,s*.13,1.72,.29),ball(.12,c,s*.33,1.88,0));for(let i=0;i<6;i++)b.add(cyl(.025,.04,.15,lit('#ff6c33'),-.2+i*.08,1.1,.3,8));const bar=cyl(.2,.17,.6,iron,0,1.6,-.34);b.add(bar,cyl(.16,.16,.02,lit('#ff6326'),0,1.91,-.34));const g=glow('#ff6a30',1,.6);g.position.set(0,2,-.4);b.add(g);
  L=limb(ink,ink,1.08,.09,-.14,1.12,boot(ink,1.2));Q=limb(ink,ink,1.08,.09,.14,1.12,boot(ink,1.2));A=limb(c,ap,1.02,.075,-.36,1.88,ball(.09,ap));const hot=glow('#ff7a3c',.7,.8);hot.position.set(0,-.42,.1);tip=grp(ball(.09,ap),bx(.03,.5,.03,iron,-.03,-.2,.08),bx(.03,.5,.03,iron,.03,-.2,.08),ball(.075,lit('#ff6326'),0,-.42,.09),hot);B=limb(c,ap,1.02,.075,.36,1.88,tip)}
 if(id==='tjar'){const c=col('#4f5f3c'),tar=col('#0d0b0c',{roughness:.12,metalness:.3}),tin=col('#83877a',{metalness:.5,roughness:.4});glowC='#c6ff5a';
  b=grp(lathe([[.52,.6],[.62,.85],[.6,1.15],[.44,1.6],[.2,1.86]],c),cyl(.6,.62,.09,col('#3a2a1c'),0,1,0),bx(.16,.13,.05,brass,0,1,.61),lathe([[.13,1.8],[.24,1.92],[.25,2.06],[.12,2.2]],tin,0,0,.06),lathe([[.46,2.1],[.3,2.14],[.22,2.18],[.19,2.36],[0,2.4]],ink,0,0,.04));
  for(const s of[-1,1])b.add(cyl(.065,.075,.07,tin,s*.09,2.03,.29),cyl(.05,.05,.02,lit('#c6ff5a'),s*.09,2.03,.33),ball(.2,c,s*.47,1.62,0),bx(.07,.75,.04,col('#3a2a1c'),s*.3,1.45,.43));for(const i of[6,7,8,9])if(b.children[i].geometry.type==='CylinderGeometry')b.children[i].rotation.x=PI/2;
  const can=cyl(.1,.1,.16,tin,0,1.9,.33);can.rotation.x=1.1;b.add(can,cyl(.44,.36,.72,iron,0,1.5,-.6),tor(.45,.04,tin,0,1.86,-.6),cyl(.41,.41,.03,tar,0,1.85,-.6));for(const[x,l]of[[-.4,.5],[-.15,.3],[.2,.62],[.4,.35]])b.add(cyl(.045,.02,l,tar,x,1.86-l/2,-.62-sqrt0(.2-x*x),8),ball(.045,tar,x,1.86-l,-.62-sqrt0(.2-x*x)));
  L=limb(ink,ink,.68,.15,-.26,.74,boot(ink,1.5));Q=limb(ink,ink,.68,.15,.26,.74,boot(ink,1.5));A=limb(c,c,.82,.12,-.6,1.6,ball(.13,ink));tip=grp(ball(.13,ink),ball(.17,iron,0,-.2,.05),cyl(.08,.08,.1,tin,0,-.03,.05),cyl(.065,.065,.02,tar,0,.03,.05));B=limb(c,c,.82,.12,.6,1.6,tip)}
 const g=grp(b,L,Q,A,B);g.userData={b,L,R:Q,A,B,glowC};return g}
function sqrt0(v){return Math.sqrt(max(0,v))}

/* ---------- Scene furniture ---------- */
let wg=null,g1,gr,sm,km,trainM=null,itemMs=[],kitM=null,gateMs=[],waterT=[],swing=[],steamMs=[],ptL=[],flick=[];
const hemi=new T.HemisphereLight('#fff','#000',.8);scene.add(hemi);
const moon=new T.DirectionalLight('#fff',1);moon.castShadow=true;Object.assign(moon.shadow.camera,{left:-24,right:24,top:24,bottom:-24,near:1,far:90});moon.shadow.bias=-.0005;moon.shadow.normalBias=.03;scene.add(moon,moon.target);
const lamp=new T.SpotLight('#ff3a1c',3.4,14,.6,.65,1.2);lamp.castShadow=true;lamp.shadow.mapSize.set(512,512);lamp.shadow.camera.near=.3;scene.add(lamp,lamp.target);
const own=new T.PointLight('#ffe2b0',.4,7,1.6);scene.add(own);
for(let i=0;i<5;i++){const p=new T.PointLight('#ffb765',0,11,1.7);scene.add(p);ptL.push(p)}
const ring=M3(new T.RingGeometry(.9,1,44),new T.MeshBasicMaterial({color:'#fff3c9',transparent:true,opacity:.85,depthWrite:false,toneMapped:false}));ring.castShadow=false;ring.rotation.x=-PI/2;scene.add(ring);
const pg=new T.BufferGeometry();pg.setAttribute('position',new T.BufferAttribute(new Float32Array(120),3));const pathLine=new T.Line(pg,new T.LineBasicMaterial({color:'#ff5a3c',toneMapped:false}));pathLine.frustumCulled=false;scene.add(pathLine);
const skyC=document.createElement('canvas');skyC.width=1024;skyC.height=512;const skyT=new T.CanvasTexture(skyC);skyT.encoding=T.sRGBEncoding;
const sky=new T.Mesh(new T.SphereGeometry(300,32,20),new T.MeshBasicMaterial({map:skyT,side:T.BackSide,fog:false,toneMapped:false,depthWrite:false}));sky.renderOrder=-2;scene.add(sky);
function paintSky(t){const g=skyC.getContext('2d'),w=1024,h=512,q=g.createLinearGradient(0,0,0,h*.53);q.addColorStop(0,t.sky[0]);q.addColorStop(.62,t.sky[1]);q.addColorStop(1,t.sky[2]);g.fillStyle=q;g.fillRect(0,0,w,h);g.fillStyle=t.fog;g.fillRect(0,h*.53,w,h);
 for(let i=0;i<260;i++){g.globalAlpha=rnd()*.8*(1-i/300);g.fillStyle='#fff';const y=rnd()*h*.32;g.fillRect(rnd()*w,y,1.3,1.3)}
 for(let i=0;i<46;i++){const x=rnd()*w,y=h*(.3+rnd()*.2),l=60+rnd()*190;g.globalAlpha=.05+rnd()*.1;g.fillStyle=rnd()<.6?t.sky[2]:t.sky[0];g.beginPath();g.ellipse(x,y,l,3+rnd()*9,0,0,7);g.fill()}
 const X=768,Y=h*.36;const s=g.createRadialGradient(X,Y,8,X,Y,130);g.globalAlpha=.7;s.addColorStop(0,t.disc);s.addColorStop(1,t.disc+'00');g.fillStyle=s;g.fillRect(X-140,Y-140,280,280);g.globalAlpha=1;g.fillStyle=t.disc;g.beginPath();g.arc(X,Y,15,0,7);g.fill();skyT.needsUpdate=true}
// drifting particles round the player
const PN=420,pp=new Float32Array(PN*3),pv=[];for(let i=0;i<PN;i++){pp[i*3]=(random()-.5)*36;pp[i*3+1]=random()*12;pp[i*3+2]=(random()-.5)*36;pv.push(random())}
const pgeo=new T.BufferGeometry();pgeo.setAttribute('position',new T.BufferAttribute(pp,3));const pmat=new T.PointsMaterial({size:.08,transparent:true,opacity:.6,depthWrite:false,map:glowTex}),dust=new T.Points(pgeo,pmat);dust.frustumCulled=false;scene.add(dust);

const DARK={varv:['#173f43','#1c4a4d'],skola:['#4a3a50','#6e4d5a'],bad:['#2a5268','#3a6a7d'],guld:['#7a3a3c','#9a4d42']};
function backdrop(id,b){const[c1,c2]=DARK[id],m1=new T.MeshBasicMaterial({color:new T.Color(c1).convertSRGBToLinear(),fog:false,side:T.DoubleSide}),m2=new T.MeshBasicMaterial({color:new T.Color(c2).convertSRGBToLinear(),fog:false,side:T.DoubleSide});
 const at=(a,d)=>[sin(a)*d,cos(a)*d];
 if(id==='varv'){for(let i=0;i<7;i++){const[x,z]=at(i*.9+.2,95),r=i*.9+.2,p=new T.Shape();p.moveTo(-26,14);p.quadraticCurveTo(-17,4,-16,-3);p.lineTo(20,-3);p.quadraticCurveTo(24,4,24,12);p.lineTo(10,12);p.lineTo(10,20);p.lineTo(5,20);p.lineTo(4,26);p.lineTo(1,26);p.lineTo(1,12);p.lineTo(-14,12);b.geo(i%2?m1:m2,new T.ShapeGeometry(p,8),x,0,z,r)}
  for(let i=0;i<6;i++){const a=i*1.05+.7,[x,z]=at(a,82),q=(w,h,d,ox,oy)=>b.box(m1,w,h,d,x+cos(a)*ox,oy,z-sin(a)*ox,0,a);q(1.2,34,1.2,-5,17);q(1.2,34,1.2,5,17);q(11,1.2,1.2,0,13);q(11,1.2,1.2,0,25);q(42,1.8,1.6,8,34);q(4,5,3,1,37);q(.25,16,.25,24,26)}}
 if(id==='skola')for(let r=0;r<2;r++)for(let i=0;i<74;i++){const a=i/74*2*PI+r*.05,d=(r?62:46)+rnd()*9,[x,z]=at(a,d),h=8+rnd()*9+r*5;for(let k=0;k<3;k++)b.geo(r?m2:m1,new T.ConeGeometry((3.4-k*.9)*h/14,h*.5,7),x,h*(.32+k*.24),z)}
 if(id==='bad'){for(let i=0;i<16;i++){const a=i/16*2*PI,[x,z]=at(a,96+rnd()*20),g=new T.SphereGeometry(1,16,8,0,2*PI,0,PI/2);g.scale(20+rnd()*16,7+rnd()*9,8);b.geo(i%2?m1:m2,g,x,-1,z,a)}for(let i=0;i<60;i++){const a=rnd()*2*PI,[x,z]=at(a,72+rnd()*10),h=7+rnd()*6;b.geo(m1,new T.ConeGeometry(1.8,h,6),x,h/2,z)}}
 if(id==='guld')for(let i=0;i<15;i++){const a=i/15*2*PI+rnd()*.2,[x,z]=at(a,92+rnd()*26),h=13+rnd()*22,w=12+rnd()*13;b.cyl(i%2?m1:m2,w*.55,w*.8,h*.55,x,h*.27,z,9);b.cyl(i%2?m1:m2,w*.42,w*.5,h*.5,x,h*.75,z,9)}}

function sign3(text,w,h,bg,fg){const t=tex(512,round(512*h/w),(g,W2,H2)=>{g.fillStyle=bg;g.fillRect(0,0,W2,H2);speck(g,W2,H2,260,['#0002','#fff3'],.5,26,3);g.strokeStyle=fg;g.lineWidth=10;g.strokeRect(16,16,W2-32,H2-32);g.fillStyle=fg;g.textAlign='center';g.textBaseline='middle';let s=H2*.55;g.font=s+'px "Saira Stencil One",Saira,sans-serif';while(g.measureText(text).width>W2-80&&s>12){s-=4;g.font=s+'px "Saira Stencil One",Saira,sans-serif'}g.fillText(text,W2/2,H2/2+4)});return new T.MeshStandardMaterial({map:t,roughness:.7})}

function decorate(id,b,b1,bR){const wood=col('#6b4a2f'),wh=col('#eee6d2'),iron=col('#2c3335',{metalness:.5,roughness:.5}),red=col('#c23f26');const tree=(x,z,h,c)=>{b.cyl(col('#4a3324'),.16,.26,h*.5,x,h*.25,z,8);for(let i=0;i<5;i++)b.geo(col(c[i%c.length]),new T.IcosahedronGeometry(h*(.16+rnd()*.08),1),x+(rnd()-.5)*h*.35,h*(.55+rnd()*.3),z+(rnd()-.5)*h*.35)};
 const H=W.half;
 if(id==='varv'){for(let i=0;i<14;i++){const s=i%2?1:-1,x=-H+4+i*(2*H-8)/13;b.cyl(red,.32,.32,.95,x,.48,s*(H-.45),14);b.cyl(wh,.33,.33,.1,x,.6,s*(H-.45),14)}for(let i=0;i<8;i++){b.cyl(col('#15181a',{roughness:.95}),.5,.5,.22,(i%2?1:-1)*(H-.62),.6+(i%3)*.2,-H+6+i*7,16,0,PI/2)}
  for(const o of W.boxes)if(o.kind==='cont'&&rnd()<.7){b.box(col('#e6b13a'),min(o.hx,1)*.9,.5,.03,o.x,1.7,o.z+o.hz+.02);b.box(iron,.05,2.2,.06,o.x+o.hx*.5,1.3,o.z+o.hz+.03)}}
 if(id==='skola'){b1.geo(sign3('Byskolan','4'*1,.9,'#3c5a41','#f3e6c0'),new T.PlaneGeometry(4,.9),-1.8,LH+.35,5.24);
  bR.box(mt('panel'),1.7,1.5,1.7,0,9.1,0,2);for(const x of[-.75,.75])for(const z of[-.75,.75])bR.box(wh,.14,1.2,.14,x,10.4,z);bR.geo(col('#7c3524'),new T.ConeGeometry(1.7,1.6,4),0,11.8,0,PI/4);bR.geo(col('#c8932f',{metalness:.7,roughness:.3}),new T.LatheGeometry([[.42,0],[.32,.12],[.24,.45],[0,.55]].map(p=>new T.Vector2(...p)),16),0,10.1,0);
  bR.box(col('#8a4a36'),.8,2.2,.8,-5,8.6,-1.5);
  // classroom wall charts, blackboard and coat rail sit flush with the walls
  b.box(col('#24463a',{roughness:.95}),.05,1.2,2.6,-1.76,1.7,-.4);b.box(wood,.08,.08,2.8,-1.78,1.06,-.4);b.box(wood,.06,.1,2.4,-7.76,1.7,-2.2);for(let i=0;i<5;i++){b.box(col(['#c23f26','#3a7a86','#e0a838','#6a8a4a','#7a4a72'][i]),.1,.5,.3,-7.72,1.42,-3.2+i*.5)}
  b1.box(wh,.03,1,1.4,-1.76,LH+1.5,-.6);b1.box(col('#5d9aa8'),.04,.8,1.2,-1.76,LH+1.5,-.6);b1.box(wood,2.6,1.6,.16,4.5,LH+.9,4.72);for(let i=0;i<16;i++)b1.box(col(['#a83c2a','#2b7370','#d9a53a','#54405e'][i%4]),.12,.36,.05,3.35+(i%8)*.3,LH+(i<8?.6:1.2),4.61);
  for(const p of[[20.5,-20.5],[-21,-4],[-21.5,20.5],[21,20.5],[7.5,-20.5],[-8,21]])tree(p[0],p[1],7+rnd()*3,['#c8662c','#dc9a34','#a8452a']);
  // hopscotch on the asphalt
  for(let i=0;i<7;i++)for(const o of i%3===1?[-.33,.33]:[0]){for(const e of[-.3,.3]){b.box(col('#e9dfc8'),.64,.012,.045,5+o,.025,7.3+i*.6+e);b.box(col('#e9dfc8'),.045,.012,.6,5+o+e*1.07,.026,7.3+i*.6)}}
  // castle turrets
  for(const x of[12.5,17.5])for(const z of[-16,-11]){b1.box(col('#8a3f2c'),.3,2.1,.3,x,LH+1,z);b1.geo(col('#37606a'),new T.ConeGeometry(.55,1,6),x,LH+2.5,z)}}
 if(id==='bad'){b1.geo(sign3('Kallbad',3.6,.8,'#1f5c69','#f4f0e2'),new T.PlaneGeometry(3.6,.8),-1,3.4,8.24);
  // striped awnings, lifebuoys, towels on the rails
  for(let i=0;i<10;i++)b1.box(col(i%2?'#e8604a':'#f4eedf'),.36,.05,1.6,-9.6+i*.36,LH+2.25,-6.5,0,0,.1);for(const x of[-9.5,-6.3])for(const z of[-7.7,-5.4])b1.cyl(wh,.05,.05,2.2,x,LH+1.1,z);
  for(const[x,y,z,ry]of[[10.23,1.8,.4,PI/2],[-10.23,1.8,1.4,PI/2],[0.2,1.9,8.23,0]]){b.geo(red,new T.TorusGeometry(.36,.1,8,22),x,y,z,ry)}
  for(let i=0;i<6;i++)b1.box(col(['#e8604a','#f2c14e','#3d8f9c'][i%3]),.75,.55,.05,-5+i*1.6+(i>2?2.4:0),LH+.72,-4.9);
  for(const[x,z]of[[-8,-14.7],[-15,-14.7],[-21.8,-20],[9.2,-15.2],[20.8,-15.2],[9.2,-20.8],[20.8,-20.8]]){b.cyl(wood,.14,.16,1.3,x,.45,z,9);b.cyl(wh,.15,.15,.1,x,1.05,z,9)}
  b1.box(wh,1.9,.06,.5,0,LH+.03,-2.75);for(let i=0;i<40;i++){const x=-22+rnd()*44,z=-13.7+rnd()*.7;b.geo(col('#6f8a4c'),new T.ConeGeometry(.05,.8+rnd()*.9,4),x,.4,z)}
  for(const p of[[-21.5,21],[21.5,8.5],[-21.5,-9.5],[6,21.6]])tree(p[0],p[1],7+rnd()*2,['#3d6350','#4f7a5c','#2f5144'])}
 if(id==='guld'){b1.geo(sign3('Hotell Kulissen',6,1.1,'#7c2f22','#ffd98a'),new T.PlaneGeometry(6,1.1),1.77,LH+3.2,-1,-PI/2);b1.box(mt('brada'),.3,2,12.4,1.95,LH+3.3,-1,2.6);
  for(const z of[-6.8,-4,-1.9,.6,4.8])b.box(wh,.2,2.8,.2,.12,1.4,z);for(const z of[-6.8,-2.2,.2,4.8]){b1.box(wh,.16,2.4,.16,.1,LH+1.2,z)}b1.box(mt('brada'),2.4,.12,12.4,.9,LH+2.5,-1,2,0,0,.06);
  // railway: sleepers, rails, tunnel mouths
  for(let z=-H;z<H;z+=.8)b.box(wood,2.2,.06,.26,W.train.x,.04,z);for(const s of[-.62,.62])b.box(col('#8f8a84',{metalness:.8,roughness:.3}),.09,.12,2*H,W.train.x+s,.1,0);
  for(const s of[-1,1]){b.box(mt('brada'),3.4,3.4,.5,W.train.x,1.7,s*(H+.1),2.6);b.box(col('#090605'),2.3,2.8,.1,W.train.x,1.4,s*(H-.2));b.box(red,3.6,.3,.6,W.train.x,3.45,s*(H+.05));b.geo(sign3('Akta tåget',1.6,.5,'#f2c14e','#2a1a12'),new T.PlaneGeometry(1.6,.5),W.train.x+2.3,2.2,s*(H-.05),s>0?PI:0)}
  // cacti, facade props and bar shelf
  for(const[x,z]of[[-22,8],[22.5,-21],[-5.5,-21.5],[21.8,20.5],[-22,22],[4,21.8]]){const g=col('#5f7a48');b.cyl(g,.26,.3,2.6,x,1.3,z,10);b.geo(g,new T.SphereGeometry(.26,10,8),x,2.6,z);b.cyl(g,.15,.15,.7,x+.42,1.3,z,8,0,PI/2);b.cyl(g,.15,.15,.9,x+.72,1.7,z,8);b.cyl(g,.14,.14,.6,x-.4,1.7,z,8,0,PI/2);b.cyl(g,.14,.14,.7,x-.65,2,z,8)}
  b.box(wood,.22,1.9,2.6,9.2,1.2,-.6+.1);for(let i=0;i<14;i++)b.cyl(col(['#3f7a5a','#a8602c','#6a2f2f'][i%3],{roughness:.2}),.05,.06,.3,9.05,.9+(i%2)*.55,-1.6+i*.17,8);
  b.cyl(mt('brada'),1.1,1.1,1.5,20,4.6,-5,14);b.geo(col('#5a2c1c'),new T.ConeGeometry(1.35,.9,14),20,5.8,-5);for(const x of[-.8,.8])for(const z of[-.8,.8])b.box(wood,.14,1.4,.14,20+x,3.2,-5+z)}
}

function buildScene(){const th=THEMES[W.theme],id=W.theme;if(wg){wg.traverse(e=>{if(e.geometry)e.geometry.dispose()});scene.remove(wg)}for(const m of[sm,km])if(m){m.traverse(e=>e.geometry&&!e.isSprite&&e.geometry.dispose());scene.remove(m)}
 for(const m of[...shotMs,...potMs,...tarMs])scene.remove(m);shotMs=[];potMs=[];tarMs=[];itemMs=[];gateMs=[];swing=[];steamMs=[];kitM=trainM=null;flick=[];
 scene.fog=new T.Fog(new T.Color(th.fog).convertSRGBToLinear(),th.near,th.far);paintSky(th);hemi.color.set(th.hemi[0]);hemi.groundColor.set(th.hemi[1]);hemi.intensity=th.hemi[2];moon.color.set(th.sun[0]);moon.intensity=th.sun[1];R.toneMappingExposure=th.exp;
 pmat.color.set({regn:'#a8d6d8',lov:'#e08a3c',dimma:'#d8eef2',damm:'#ffd9a0'}[th.part]);pmat.size={regn:.06,lov:.17,dimma:.5,damm:.09}[th.part];pmat.opacity={regn:.55,lov:.95,dimma:.12,damm:.5}[th.part];
 const b=new Batch,b1=new Batch,bR=new Batch,H=W.half,frame=col('#f0e8d6'),trim=id==='skola'||id==='bad'?frame:id==='guld'?col('#5a3422'):col('#e8dcc0');
 const wm=mt(th.wall),wi={skola:'panelIn',guld:'bradaIn'}[id],lowM=mt({varv:'low',skola:'lada',bad:'lada',guld:'halm'}[id]),hiM=mt({varv:'cont',skola:'brada',bad:'badhytt',guld:'lada'}[id]),edgeM=mt({varv:'low',skola:'panel',bad:'dack',guld:'brada'}[id]),deck=mt({varv:'dack',skola:'golv',bad:'dack',guld:'golv'}[id]);
 // ground, with patches
 const plane=(m,x,z,hx,hz,y,uv)=>{const g=new T.PlaneGeometry(hx*2,hz*2),u=g.attributes.uv;for(let i=0;i<4;i++)u.setXY(i,u.getX(i)*hx*2/uv,u.getY(i)*hz*2/uv);b.geo(m,g,x,y,z,0,-PI/2)};
 plane(mt({varv:'sten',skola:'gras',bad:'sten',guld:'sand'}[id]),0,0,H+1,H+1,0,8);plane(mt({varv:'sten',skola:'gras',bad:'vatten',guld:'sand'}[id]),0,0,190,190,-.3,14);
 for(const p of W.patch)plane(mt(p[0]),p[1],p[2],p[3],p[4],.012+W.patch.indexOf(p)*.002,3);
 const waterM=mt('vatten');waterM.roughness=.18;waterM.metalness=.1;waterM.emissive.set('#0b3a44');waterM.emissiveIntensity=.6;for(const r of W.water)plane(waterM,(r[0]+r[2])/2,(r[1]+r[3])/2,(r[2]-r[0])/2,(r[3]-r[1])/2,.024,7);
 for(const r of W.dry){plane(mt('dack'),(r[0]+r[2])/2,(r[1]+r[3])/2,(r[2]-r[0])/2,(r[3]-r[1])/2,.05,3)}
 if(id==='bad'){const r=W.water[0];for(const[x,z,w,d]of[[0,r[1]-.15,10.6,.3],[0,r[3]+.15,10.6,.3],[r[0]-.15,-.1,.3,7],[r[2]+.15,-.1,.3,7]])b.box(col('#dfe9e4'),w,.05,d,x,.03,z)}
 for(const o of W.boxes){const w=o.hx*2,h=o.y1-o.y0,d=o.hz*2,y=(o.y0+o.y1)/2,up=o.y0>=LH-.3,B=up?b1:b;
  if(o.kind==='op'||o.kind==='train'||o.kind==='awn')continue;
  if(o.kind==='roof'){bR.box(col('#8d8272'),w,h,d,o.x,y,o.z);continue}
  if(o.kind==='floor'){b1.box(deck,w,h,d,o.x,y,o.z,3);b1.box(trim,w+.06,.12,d+.06,o.x,y-.06,o.z);continue}
  if(o.kind==='rail'){const lx=w>d,L=max(w,d);if(o.ghost){const e=[o.x+(lx?0:.5),o.z+(lx?.5:0)],f=[o.x-(lx?0:.5),o.z-(lx?.5:0)];if(!floorAt(...e)&&!floorAt(...f))continue}
   b1.box(trim,lx?w:.11,.08,lx?.11:d,o.x,o.y1-.04,o.z);b1.box(trim,lx?w:.05,.05,lx?.05:d,o.x,o.y0+.42,o.z);const n=max(1,round(L/.42));for(let i=0;i<=n;i++){const t=(i/n-.5)*(L-.06);b1.box(trim,.055,h-.06,.055,o.x+(lx?t:0),y-.02,o.z+(lx?0:t))}continue}
  if(o.kind==='stairside'){const s=W.stairs.find(q=>abs(q.x-o.x)<=q.hx+.3&&abs(q.z-o.z)<=q.hz+.3),lx=s.ax==='x',L=s.len,a=atan2(LH,L)*s.dir;
   b.box(trim,lx?hypot(L,LH):.1,.09,lx?.1:hypot(L,LH),o.x,LH/2+.95,o.z,0,0,lx?0:-a,lx?a:0);b.box(wm,lx?hypot(L,LH):.12,.34,lx?.12:hypot(L,LH),o.x,LH/2-.05,o.z,2,0,lx?0:-a,lx?a:0);
   for(let i=0;i<7;i++){const t=(i+.5)/7,p=(t-.5)*L*s.dir;b.box(trim,.06,.95,.06,o.x+(lx?p:0),t*LH+.5,o.z+(lx?0:p))}continue}
  if(o.kind==='stairend')continue;
  if(o.kind==='edge'){b.box(edgeM,w,h,d,o.x,y,o.z,2.6);b.box(trim,w+.1,.12,d+.1,o.x,o.y1,o.z);continue}
  if(o.kind==='wall'){B.box(wm,w,h,d,o.x,y,o.z,2.6);const under=W.roofs.some(r=>abs(o.x-r.x)<r.hx&&abs(o.z-r.z)<r.hz);
   if(wi&&under){const lx=w>d;for(const s of[-1,1]){const px=o.x+(lx?0:s*(o.hx+.012)),pz=o.z+(lx?s*(o.hz+.012):0);if(W.roofs.some(r=>abs(px+(lx?0:s*.4)-r.x)<r.hx-.6&&abs(pz+(lx?s*.4:0)-r.z)<r.hz-.6))B.box(mt(wi),lx?w:.02,h,lx?.02:d,px,y,pz,2.6)}}
   B.box(trim,w+.06,.16,d+.06,o.x,o.y0+.08,o.z);B.box(trim,w+.08,.12,d+.08,o.x,o.y1-.06,o.z);continue}
  const M=o.kind==='cont'?hiM:lowM;B.box(M,w,h,d,o.x,y,o.z,o.kind==='cont'?2.6:1.3);
  if(o.kind==='cont'){B.box(trim,w+.08,.1,d+.08,o.x,o.y1,o.z);for(const i of[-1,1])for(const j of[-1,1])B.box(trim,.1,h,.1,o.x+i*o.hx,y,o.z+j*o.hz)}
  else if(id!=='guld'){for(const i of[-1,1])for(const j of[-1,1])B.box(trim,.08,h,.08,o.x+i*o.hx,y,o.z+j*o.hz);B.box(trim,w+.06,.07,d+.06,o.x,o.y1,o.z)}}
 for(const s of W.stairs){const n=12;for(let i=0;i<n;i++){const t=(i+.5)/n,p=(t-.5)*s.len*s.dir,lx=s.ax==='x',h=(i+1)/n*LH;b.box(deck,lx?s.len/n+.03:1.78,.07,lx?1.78:s.len/n+.03,s.x+(lx?p:0),h-.03,s.z+(lx?0:p),2);b.box(col('#4a3a2c'),lx?.04:1.76,LH/n,lx?1.76:.04,s.x+(lx?p-s.dir*s.len/n/2:0),h-LH/n/2,s.z+(lx?0:p-s.dir*s.len/n/2))}}
 for(const r of W.roofs){if(r.rise>1){const sl=hypot(r.hz+.5,r.rise),a=atan2(r.rise,r.hz+.5);for(const s of[-1,1]){bR.box(col('#8f4231'),r.hx*2+.6,.16,sl,r.x,r.y+.2+r.rise/2,r.z+s*(r.hz+.5)/2,0,0,s*a);for(let i=0;i<8;i++)bR.box(col('#6e2f22'),r.hx*2+.6,.06,.08,r.x,r.y+.31+r.rise*(1-(i+.5)/8),r.z+s*(r.hz+.5)*(i+.5)/8,0,0,s*a)}
   for(const s of[-1,1]){const p=new T.Shape();p.moveTo(-r.hz,0);p.lineTo(r.hz,0);p.lineTo(0,r.rise);const g=new T.ShapeGeometry(p),u=g.attributes.uv;for(let i=0;i<u.count;i++)u.setXY(i,u.getX(i)/2.6,u.getY(i)/2.6);bR.geo(wm,g,r.x+s*(r.hx-.35),r.y+.15,r.z,s*PI/2)}}
  else{bR.box(mt('brada'),r.hx*2,.25,r.hz*2,r.x,r.y+.3,r.z,2.6);bR.box(trim,r.hx*2+.2,.3,r.hz*2+.2,r.x,r.y+.05,r.z)}}
 // lamps
 W.lamps.forEach((l,i)=>{const[x,y,z,k]=l,B=y>LH?b1:b;if(k==='stolpe'){b.cyl(col('#23292b'),.07,.1,y,x,y/2,z,8);b.box(col('#23292b'),.5,.1,.5,x,y+.2,z)}else B.cyl(col('#23292b'),.02,.02,.14,x,y+.28,z,6);B.geo(col('#23292b'),new T.ConeGeometry(.24,.2,12,1,true),x,y+.16,z);B.geo(lit('#ffdf9a'),new T.SphereGeometry(.09,10,8),x,y+.03,z)});
 decorate(id,b,b1,bR);backdrop(id,b);
 wg=grp();const g0=b.done();g1=b1.done();gr=bR.done();wg.add(g0,g1,gr);
 W.lamps.forEach(l=>{const g=glow('#ffb765',1.7,.55);g.position.set(l[0],l[1],l[2]);(l[1]>LH&&l[3]!=='stolpe'?g1:wg).add(g);flick.push(g)});
 // windows and pallets are live objects
 for(const o of W.ops){const g=grp();g.position.set(o.x,o.y,o.z);if(o.ax==='x')g.rotation.y=PI/2;
  if(o.type==='win'){const w=o.w,top=o.l?2.6:3,q=new Batch;q.box(wm,w,1,.4,0,.5,0,2.6);q.box(frame,w+.22,.09,.6,0,1.03,0);q.box(wm,w,top-2.4,.4,0,(top+2.4)/2,0,2.6);q.box(frame,w+.2,.12,.5,0,2.4,0);for(const s of[-1,1]){q.box(frame,.11,1.4,.5,s*w/2,1.7,0);q.box(id==='guld'?col('#2f6d68'):id==='skola'?col('#3c5a41'):trim,.5,1.36,.05,s*(w/2+.33),1.7,.24);q.box(id==='guld'?col('#2f6d68'):id==='skola'?col('#3c5a41'):trim,.5,1.36,.05,s*(w/2+.33),1.7,-.24)}if(wi)for(const s of[-1,1]){const ex=o.ax==='x',ix=o.x+(ex?s*.7:0),iz=o.z+(ex?0:s*.7);if(W.roofs.some(r=>abs(ix-r.x)<r.hx-.4&&abs(iz-r.z)<r.hz-.4)){q.box(mt(wi),w,1,.02,0,.5,s*.212,2.6);q.box(mt(wi),w,top-2.4,.02,0,(top+2.4)/2,s*.212,2.6)}}q.box(trim,w,.16,.46,0,.08,0);q.box(trim,w,.12,.48,0,top-.06,0);g.add(...q.done().children);
   o.bar=grp(bx(w,.11,.07,col('#c23f26'),0,1.42,0),bx(w,.11,.07,col('#c23f26'),0,1.95,0));o.bar.children[0].rotation.z=.35;o.bar.children[1].rotation.z=-.35;g.add(o.bar)}
  else{const q=new Batch,pw=col('#e2b355',{roughness:.75}),pd=col('#a87a34');for(let i=0;i<6;i++)q.box(pw,.23,1.95,.045,-.68+i*.272,.975,.075);for(const y of[.2,.98,1.75]){q.box(pd,1.62,.13,.1,0,y,0)}for(let i=0;i<6;i++)for(const y of[.2,.98,1.75])q.box(col('#4a3a28'),.03,.03,.02,-.68+i*.272,y,.105);for(let i=0;i<3;i++)q.box(col('#cf4327'),.23,.1,.05,-.68+i*.544,1.55,.078);
   const p=o.piv=grp(),m=o.pm=grp(...q.done().children);p.add(m);g.add(p)}
  (o.l?g1:wg).add(g)}
 if(W.train){const q=new Batch,gn=col('#2f6d5c',{metalness:.3,roughness:.5}),rd=col('#b93b25'),bk=col('#17191a',{metalness:.4,roughness:.5}),br=col('#d1a03c',{metalness:.7,roughness:.3});
  q.cyl(gn,.62,.62,2.3,0,1.25,3.6,20,PI/2);q.cyl(bk,.66,.66,.3,0,1.25,4.75,20,PI/2);q.box(gn,1.6,2,1.5,0,1.5,1.7);q.box(rd,1.8,.14,1.8,0,2.55,1.7);q.cyl(bk,.2,.14,.8,0,2.2,4.3,12);q.cyl(bk,.28,.2,.2,0,2.6,4.3,12);q.geo(br,new T.SphereGeometry(.24,12,8),0,1.9,3.3);q.box(rd,1.7,.3,3.9,0,.5,3.2);q.geo(rd,new T.ConeGeometry(.85,.8,4),0,.35,5,PI/4);q.geo(lit('#fff0b0'),new T.SphereGeometry(.17,12,10),0,1.5,4.95);
  for(const z0 of[-.9,-3.9]){q.box(rd,1.75,.95,2.7,0,.95,z0);q.box(br,1.8,.08,2.75,0,1.42,z0);for(const x of[-.8,.8])for(const e of[-1.25,1.25])q.cyl(bk,.03,.03,1.1,x,1.9,z0+e,6);q.box(col('#efe3c4'),1.9,.08,2.9,0,2.45,z0);for(let i=0;i<4;i++)q.box(rd,1.92,.09,.32,0,2.45,z0-1.1+i*.73)}
  for(const z of[4.3,3.1,1.7,0,-1.8,-3,-4.8])for(const x of[-.8,.8])q.cyl(bk,.32,.32,.12,x,.32,z,14,0,PI/2);
  trainM=q.done();const g=glow('#fff0b0',3,.7);g.position.set(0,1.5,5.2);trainM.add(g);wg.add(trainM)}
 for(const p of G.items){const g=grp(cyl(.05,.05,.42,col('#c23f26'),0,.6,0,10),cyl(.052,.052,.07,col('#efe8d6'),0,.5,0,10),ball(.07,lit('#ff8a5a'),0,.84,0),glow('#ff5a3c',2.2,.75));g.children[3].position.y=.86;const h=M3(new T.CylinderGeometry(.03,.3,7,12,1,true),new T.MeshBasicMaterial({color:'#ff6a48',transparent:true,opacity:.13,depthWrite:false,blending:T.AdditiveBlending,side:T.DoubleSide,fog:false}),0,4,0);h.castShadow=false;g.add(h);g.position.set(p.x,p.y,p.z);wg.add(g);itemMs.push(g)}
 if(G.kit){kitM=grp(bx(.44,.3,.26,col('#efe8d6'),0,.55,0),bx(.24,.07,.28,col('#2f8f6a'),0,.55,0),bx(.07,.24,.28,col('#2f8f6a'),0,.55,0),glow('#8ff0c4',1.5,.45));kitM.children[3].position.y=.6;kitM.position.set(G.kit.x,G.kit.y,G.kit.z);wg.add(kitM)}
 if(G.esc)for(const p of W.gates){const ry=p.s?0:PI/2,k=col('#2a3032',{metalness:.5,roughness:.5}),g=grp(bx(.3,3.2,.4,k,-1.45,1.6,0),bx(.3,3.2,.4,k,1.45,1.6,0),bx(3.5,.36,.5,k,0,3.3,0)),door=bx(2.6,2.9,.1,mt('low'),0,1.45,0),l=ball(.13,new T.MeshBasicMaterial({color:'#e0402a',toneMapped:false}),0,3.62,0),q=glow('#e0402a',1.6,.8);q.position.y=3.62;const floorG=M3(new T.CircleGeometry(1.5,30),new T.MeshBasicMaterial({color:'#5ff0a0',transparent:true,opacity:.3,depthWrite:false}),0,.04,0);floorG.castShadow=false;floorG.rotation.x=-PI/2;g.add(door,l,q);g.rotation.y=ry;g.position.set(p.x+(p.s?0:1),0,p.z+p.s);const f=grp(floorG);f.position.set(p.x,0,p.z);wg.add(g,f);gateMs.push({door,l,q,f,open:0})}
 if(W.steam)for(let i=0;i<26;i++){const m=new T.Sprite(new T.SpriteMaterial({map:glowTex,color:'#eef6f4',transparent:true,opacity:0,depthWrite:false}));const a=rnd()*2*PI,r=Math.sqrt(rnd())*W.steam.r*.85;m.position.set(W.steam.x+cos(a)*r,.6+rnd()*2.2,W.steam.z+sin(a)*r);m.scale.setScalar(3.4+rnd()*2.4);m.userData={a:rnd()*6,y:m.position.y};wg.add(m);steamMs.push(m)}
 sm=survivorModel();km=killerModel(opt.k);scene.add(wg,sm,km);camInit=true}

/* ---------- Per-frame ---------- */
let shotMs=[],potMs=[],tarMs=[],parts=[],shake=0,camInit=true,camY=0,camD=4,fov=72,yaw=0,pitch=.22,topV=false,ph=0,kph=0;
const partG=new T.BoxGeometry(.12,.05,.2),cap={n:0};
function puff(x,y,z,c,n,v=5){for(let i=0;i<n&&parts.length<110;i++){const m=new T.Mesh(partG,lit(c));m.position.set(x,y,z);m.scale.setScalar(.5+random());scene.add(m);parts.push({m,vx:(random()-.5)*v,vy:random()*v*.8,vz:(random()-.5)*v,t:.8,f:y>LH?LH:0})}}
function cloud(x,y,z,c='#e8f1ea',s=.5,o=.5,up=1.6){if(parts.length>130)return;const m=glow(c,s,o);m.material.blending=T.NormalBlending;m.position.set(x,y,z);scene.add(m);parts.push({m,vx:(random()-.5)*.8,vy:up*(.6+random()),vz:(random()-.5)*.8,t:.7,s:1,o})}
function pose(m,phase,a,run){const u=m.userData,s=sin(phase),q=(l,v,k)=>{l.rotation.x=v;l.userData.lo.rotation.x=k};
 q(u.L,-s*a,max(0,sin(phase+1.2))*a*1.5+.05);q(u.R,s*a,max(0,-sin(phase+1.2))*a*1.5+.05);q(u.A,s*a*.85,-.25-a*.8*run);q(u.B,-s*a*.85,-.25-a*.8*run);u.b.position.y=abs(cos(phase))*a*.05;u.b.rotation.set(a*.1*run,s*a*.12,0)}
const arm=(l,x,k)=>{l.rotation.x=x;l.userData.lo.rotation.x=k};
function sync(ms,ds,make,upd){while(ms.length<ds.length){const m=make();ms.push(m);scene.add(m)}while(ms.length>ds.length){const m=ms.pop();m.traverse(e=>e.geometry&&!e.isSprite&&e.geometry.dispose());scene.remove(m)}ds.forEach((d,i)=>upd(ms[i],d))}
const v3=new T.Vector3();
function draw(dt,time,mode){const s=G.s,k=G.k,play=mode!=='menu',th=THEMES[W.theme],px=play?s.x:W.show[0],pz=play?s.z:W.show[1];
 // survivor
 sm.visible=play;const sv=hypot(s.vx,s.vz);ph+=sv*dt*2.7;pose(sm,ph,min(1,sv/4)*.95+.04,min(1,sv/4));sm.position.set(s.x,s.y-(s.wet?.32:0),s.z);sm.rotation.set(0,s.f,0);const su=sm.userData;
 if(s.st==='vault'){const u=min(1,s.t/s.d);sm.position.y=s.y+sin(u*PI)*.8;su.L.rotation.x=-1.5;su.L.userData.lo.rotation.x=1.6;su.R.rotation.x=-.4;arm(su.A,-.9,-.2);arm(su.B,.7,-.4)}
 if(s.st==='drop'){arm(su.A,-1.8,-.3);arm(su.B,-1.8,-.3)}if(s.air){arm(su.A,-2.6,-.3);arm(su.B,-2.6,-.3);su.L.rotation.x=-.7;su.R.rotation.x=.3}
 if(s.st==='down'){sm.rotation.x=-PI/2;sm.position.y=s.y+.28;arm(su.A,-2.4,-.2);arm(su.B,-2,-.2)}else if(s.hp<2&&!s.air){su.b.rotation.x+=.2;arm(su.A,-.5,-1.7)}
 // hunter
 const kv=hypot(k.vx,k.vz),kx=play?k.x:W.show[0],kz=play?k.z:W.show[1],ku=km.userData;kph+=kv*dt*2.1;pose(km,play?kph:sin(time*.9)*.2,play?min(1,kv/4)*.72+.04:.22,.6);
 km.position.set(kx,play?k.y-(!k.l&&k.y<.1&&wet(kx,kz)?.32:0):0,kz);km.rotation.set(0,play?k.f:.4+sin(time*.5)*.16,0);
 if(play){const w=time*9;if(k.st==='lunge')arm(ku.B,-2-sin(k.t*7)*.6,-.2);if(k.st==='aim')arm(ku.B,-2.9+.3*max(0,k.t),-.5);if(k.st==='pot')arm(ku.B,-2.7,-.4);if(k.st==='break')arm(ku.B,-1.5+sin(w)*.9,-.4);
  if(k.st==='stun'){km.rotation.x=-.16;km.rotation.z=sin(w)*.05;arm(ku.A,-2.3,-1.2);arm(ku.B,-2.3,-1.2)}if(k.st==='vault'){km.position.y=k.y+sin(clamp(1-k.t/1.7,0,1)*PI)*.75;arm(ku.A,-1.4,-.3);ku.L.rotation.x=-1.3}
  if(k.st==='wind'){km.position.x+=(random()-.5)*.05;if(random()<.6)cloud(kx,k.y+2.6,kz,'#f2f2ea',.7,.5,2.6)}if(k.st==='dash'){ku.b.rotation.x=.4;arm(ku.A,-1.4,-.2);arm(ku.B,-1.4,-.2);cloud(kx,k.y+2.3,kz,'#f2e6da',.9,.5);if(random()<.5)puff(kx,k.y+.1,kz,'#ff9a50',1,3)}
  if(k.st==='reload'){arm(ku.A,-.9+sin(w)*.3,-1.2);arm(ku.B,-.9-sin(w)*.3,-1.2)}if(k.st==='cool'&&k.t>.6)arm(ku.B,-.8,-1.5)}
 else if(opt.k==='panna'&&random()<.12)cloud(kx-.3,2.7,kz-.4,'#e8eee8',.6,.4);
 const lf=km.rotation.y,ky=play?k.y:0;lamp.intensity=play?k.deaf?.5:3.4:.7;lamp.position.set(kx+sin(lf)*.85,ky+2,kz+cos(lf)*.85);lamp.target.position.set(kx+sin(lf)*4,ky+.2,kz+cos(lf)*4);
 own.position.set(play?s.x:kx+1.2,play?s.y+2.2:2.4,play?s.z:kz+2.6);own.intensity=play?.35:1.1;
 // nearest lamps light up the area round the player
 const L=W.lamps.map(l=>[hypot(l[0]-px,l[2]-pz)+abs(l[1]-(play?s.y:0)-2)*.8,l]).sort((a,b)=>a[0]-b[0]);ptL.forEach((p,i)=>{const l=L[i];if(!l){p.intensity=0;return}p.position.set(l[1][0],l[1][1]-.25,l[1][2]);p.intensity=1.25+(calm?0:sin(time*13+i*3)*.04+sin(time*31+i)*.03)});
 // openings
 for(const o of W.ops){if(o.type==='win')o.bar.visible=o.block>0;else{o.pm.visible=!o.gone;const e=o.down?min(1,o.fall||1):0,q=e*e;o.pm.scale.x=.5+.5*q;if(o.down){o.piv.rotation.y=0;o.piv.position.set(0,0,-.95*q);o.pm.rotation.x=q*1.36;o.pm.position.y=q*.42}else{o.piv.rotation.y=PI/2;o.piv.position.set(-o.w/2+.13,0,0);o.pm.rotation.x=0;o.pm.position.y=0}}}
 const o=play&&!G.over&&s.st==='run'?near(s):null;ring.visible=!!o;if(o){ring.position.set(o.x,o.y+(o.type==='win'||o.down?1.14:.06),o.z);ring.material.color.set(o.block>0?'#ff5a3c':'#fff3c9');ring.scale.setScalar(1+sin(time*6)*.04)}
 pathLine.visible=play&&opt.path&&!G.over;if(pathLine.visible){const a=pg.attributes.position;let n=0;a.setXYZ(n++,k.x,k.y+.1,k.z);for(const c of k.path){if(n>=39)break;const st=stairAt(cx(c),cz(c));a.setXYZ(n++,cx(c),(st?prog(st,cx(c),cz(c))*LH:cl(c)*LH)+.1,cz(c))}pg.setDrawRange(0,n);a.needsUpdate=true}
 sync(shotMs,G.shots,()=>{const g=grp(cyl(.03,.07,.42,lit('#ffb070'),0,0,0,8),ball(.09,lit('#ff6326'),0,-.2,0),glow('#ff6a30',1.3,.9));return g},(m,p)=>{m.position.set(p.x,p.y,p.z);m.rotation.set(-PI/2,0,atan2(-p.vx,p.vz)+PI,'YXZ');if(random()<.4)puff(p.x,p.y,p.z,'#ff8a4a',1,1.5)});
 sync(potMs,G.pots,()=>{const e=M3(new T.RingGeometry(2.3,2.5,40).rotateX(-PI/2),new T.MeshBasicMaterial({color:'#ff5a3c',transparent:true,opacity:.8,depthWrite:false,toneMapped:false}));e.castShadow=false;return grp(ball(.2,col('#33393c')),e)},(m,p)=>{const u=p.t/p.d;m.children[0].position.set(p.fx+(p.x-p.fx)*u,p.fy+(p.y-p.fy)*u+sin(u*PI)*(p.l?.7:2),p.fz+(p.z-p.fz)*u);m.children[1].position.set(p.x,p.y+.07,p.z)});
 sync(tarMs,G.tar,()=>{const g=grp(),m=new T.MeshStandardMaterial({color:'#050406',roughness:.08,metalness:.4,transparent:true,opacity:.93});for(let i=0;i<9;i++){const r=i?1+random()*.45:1.9,a=i*.8,e=M3(new T.CircleGeometry(r,26),m,i?cos(a)*1.25:0,.03+i*.002,i?sin(a)*1.25:0);e.rotation.x=-PI/2;e.castShadow=false;e.receiveShadow=true;g.add(e)}return g},(m,p)=>{m.position.set(p.x,p.y,p.z);m.scale.setScalar(clamp(min(p.t*.8,(8-p.t)*6+.2),.01,1))});
 if(play&&k.moon===false&&kv>3&&!k.air&&random()<dt*9)cloud(k.x,k.y+.15,k.z,W.theme==='guld'?'#d9a878':'#9aa59f',.7,.25,.3);
 if(play&&s.wet&&sv>1&&random()<dt*16)puff(s.x,.1,s.z,'#a8e0e4',1,2.4);
 for(const p of parts){p.t-=dt;p.m.position.x+=p.vx*dt;p.m.position.z+=p.vz*dt;p.m.position.y=max(p.f||0,p.m.position.y+p.vy*dt);if(p.s){p.m.scale.multiplyScalar(1+dt*2.4);p.m.material.opacity=max(0,p.o*p.t/.7)}else{p.vy-=13*dt;p.m.rotation.x+=dt*8;p.m.rotation.z+=dt*5}if(p.t<=0){scene.remove(p.m);if(p.s)p.m.material.dispose()}}
 parts=parts.filter(p=>p.t>0);
 // quirks and goals
 if(trainM){const t=W.train;trainM.visible=t.box.on;trainM.position.set(t.x,0,t.box.z);if(t.box.on&&random()<.5)cloud(t.x,2.8,t.box.z+4.3,'#efe6dc',1,.5,2)}
 for(const m of steamMs){const e=clamp(min(W.steam.on,(10-W.steam.on)*1.4),0,1);m.visible=W.steam.on>0;m.material.opacity=e*.42;m.position.y=m.userData.y+sin(time*.7+m.userData.a)*.3;m.material.rotation=time*.1+m.userData.a}
 G.items.forEach((q,i)=>{itemMs[i].visible=!q.got;itemMs[i].children[0].parent.rotation.y=time*1.2+i;itemMs[i].children[3].material.opacity=.6+sin(time*7+i)*.15});if(kitM){kitM.visible=!G.kit.got;kitM.rotation.y=time}
 for(const g of gateMs){const on=G.got>=NEED;g.open+=((on?1:0)-g.open)*min(1,dt*2);g.door.position.y=1.45+g.open*2.7;g.door.visible=g.open<.97;g.l.material.color.set(on?'#5ff0a0':'#e0402a');g.q.material.color.set(on?'#5ff0a0':'#e0402a');g.f.visible=on;g.f.children[0].material.opacity=.25+sin(time*4)*.1}
 const wt=TX.vatten;if(wt&&!calm)wt.offset.set(time*.012,time*.008);
 {const a=pgeo.attributes.position,f=th.part;for(let i=0;i<PN;i++){let x=pp[i*3],y=pp[i*3+1],z=pp[i*3+2];const r=pv[i];if(f==='regn'){y-=dt*(11+r*5);x-=dt*1.4}else if(f==='lov'){y-=dt*(.5+r*.7);x+=dt*(1+sin(time*1.5+r*9)*1.3)}else{x+=dt*(.5+r);y+=dt*sin(time+r*9)*.15}
   if(y<0)y+=12;if(y>12)y-=12;const cX=cam.position.x,cZ=cam.position.z;x=cX+((((x-cX)+18)%36)+36)%36-18;z=cZ+((((z-cZ)+18)%36)+36)%36-18;pp[i*3]=x;pp[i*3+1]=y;pp[i*3+2]=z}a.needsUpdate=true;dust.visible=!calm&&!(play&&W.roofs.some(r=>abs(cam.position.x-r.x)<r.hx&&abs(cam.position.z-r.z)<r.hz&&cam.position.y<r.y+1))}
 // camera
 const w=innerWidth,h=innerHeight;cam.up.set(0,1,0);const under=W.floors.some(f=>inR(f,s.x,s.z))&&s.y<LH-.6;gr.visible=!(play&&topV);g1.visible=!(play&&topV&&under);
 if(!play){const small=w<=700;cam.fov=46;cam.position.set(W.show[0]+1.3+(calm?0:sin(time*.25)*.5),1.75,W.show[1]+(small?6.4:5.4));cam.lookAt(W.show[0],1.55,W.show[1]);const mw=small?0:min(520,w*.56);cam.setViewOffset(w,h,small?0:-mw/2,small?h*.31:0,w,h);camInit=true}
 else{cam.clearViewOffset();const vy=s.y+(s.st==='vault'?sin(min(1,s.t/s.d)*PI)*.3:0);if(camInit){camY=vy;camInit=false}camY+=(vy-camY)*min(1,dt*11);
  if(topV){cam.fov=50;cam.up.set(0,0,-1);cam.position.set(s.x,camY+24,s.z+.01);cam.lookAt(s.x,camY,s.z)}
  else{const want=(w<h?84:74)+(s.boost>0&&!calm?7:0);fov+=(want-fov)*min(1,dt*6);cam.fov=fov;const hx=s.x,hy=camY+1.75,hz=s.z,cd=3.9,ox=sin(yaw)*cos(pitch)*cd,oz=cos(yaw)*cos(pitch)*cd,oy=sin(pitch)*cd;
   const u=ray3(hx,hy,hz,hx+ox,hy+oy,hz+oz,.16,b=>b.kind!=='op'&&b.kind!=='rail'&&b.kind!=='stairside');const cdT=max(.08,u)*cd;camD=cdT<camD?cdT:camD+(cdT-camD)*min(1,dt*7);const r=camD/cd,j=calm?0:shake;
   cam.position.set(hx+ox*r+(random()-.5)*j,max(.35,hy+oy*r)+(random()-.5)*j,hz+oz*r+(random()-.5)*j);cam.lookAt(cam.position.x-ox,cam.position.y-oy,cam.position.z-oz);sm.visible=camD>.85}}
 shake=max(0,shake-dt);moon.target.position.set(px,0,pz);moon.position.set(px+17,30,pz+17);sky.position.copy(cam.position);
 cam.aspect=w/h;cam.updateProjectionMatrix();R.render(scene,cam)}
function size(){const hi=opt?.gfx!=='low';R.setPixelRatio(min(devicePixelRatio||1,hi?1.75:1));const ms=hi?2048:1024;if(moon.shadow.mapSize.x!==ms){moon.shadow.mapSize.set(ms,ms);if(moon.shadow.map){moon.shadow.map.dispose();moon.shadow.map=null}}lamp.castShadow=hi;R.setSize(innerWidth,innerHeight,false)}
addEventListener('resize',size);
