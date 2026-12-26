'use strict';
/* Helpers, map building, line tests and navigation. Two levels: 0 (ground) and 1 (LH metres up). */
const $=id=>document.getElementById(id);
const {sin,cos,abs,min,max,hypot,PI,random,floor,sign,atan2,exp,ceil,round}=Math;
const clamp=(v,a,b)=>v<a?a:v>b?b:v;
const angd=(a,b)=>{let d=(b-a)%(2*PI);return d>PI?d-2*PI:d<-PI?d+2*PI:d};
const LH=3,CELL=.5;
let W=null;

/* ---------- Practice loops ---------- */
const TILES={
 lt:{n:'L och T',about:'Två fönster, ingen pall. Växla mellan fönstren innan jägaren hinner runt väggen.',f:t=>{
  t.wall(-5,-4,-5,-.7);t.win(-5,0,'x');t.wall(-5,.7,-5,3.5);t.wall(-5,-4,-1.5,-4);
  t.wall(3,-3.5,3,.3);t.win(3,1,'x');t.wall(3,1.7,3,5);t.wall(3,-1.5,6,-1.5)}},
 verk:{n:'Verkstan',about:'Fönster och pall i samma loop. Tjäna varv på fönstret och spara pallen till sist.',f:t=>{
  t.wall(-5.5,-2.6,-2.2,-2.6);t.win(-1.5,-2.6,'z');t.wall(-.8,-2.6,5,-2.6);t.wall(5,-2.6,5,2.6);
  t.wall(5,2.6,1.4,2.6);t.pal(.5,2.6,'z');t.wall(-.4,2.6,-4,2.6)}},
 lang:{n:'Långväggen',about:'En lång vägg med fönster och en pall i ena änden. Här vinner den som läser vilket håll jägaren väljer.',f:t=>{
  t.wall(-5.5,0,1.6,0);t.win(2.3,0,'z');t.wall(3,0,6,0);t.wall(6,0,6,2.5);t.pal(-6.4,0,'z');t.box(-8,0,1.4,1.6,1)}},
 skjul:{n:'Skjulet',about:'Fyra väggar, två dörrar, ett starkt fönster och en pall i dörren. Varvets säkraste plats.',f:t=>{
  t.wall(-3.8,-3.2,.1,-3.2);t.win(.8,-3.2,'z');t.wall(1.5,-3.2,3.8,-3.2);
  t.wall(3.8,-3.2,3.8,-1.7);t.wall(3.8,.3,3.8,3.2);t.wall(3.8,3.2,-3.8,3.2);
  t.wall(-3.8,3.2,-3.8,2.4);t.pal(-3.8,1.5,'x');t.wall(-3.8,.6,-3.8,-3.2)}},
 lag:{n:'Lågstapeln',about:'Låg och osäker pall. Ni ser varandra hela tiden, så det går bara att hålla rätt avstånd.',f:t=>{
  t.box(1.4,0,5,1.8,0);t.pal(-2,0,'z');t.box(-4.2,0,2.6,1.8,1)}},
 gang:{n:'Containergången',about:'Två höga staplar med en pall mitt i gången. Fäll den när jägaren står i gången, inte innan.',f:t=>{
  t.box(0,-2,7,2.2,1);t.box(0,2,7,2.2,1);t.pal(0,0,'x')}}
};

/* ---------- Big maps ---------- */
const MAPS={
 varv:{n:'Nattvarvet',about:'Nio platser i slumpad ordning runt Skjulet. Ny bana varje gång, inget andra plan.',quirk:'',theme:'varv',half:30,s:[0,8],k:[9.5,16],show:[0,8.5]},
 skola:{n:'Byskolan',about:'Två våningar, en trappa och ett hål i golvet att släppa sig igenom. Hoppa ut från övervåningen när det brinner.',quirk:'Skolklockan: när den ringer tappar jägaren bort dig i några sekunder.',theme:'skola',half:24,s:[0,9.5],k:[-1,-9],show:[0,10]},
 bad:{n:'Kallbadhuset',about:'Soldäck runt bassängen, två trappor och ett hopptorn. Vatten bromsar er båda och släcker Pannans rusning.',quirk:'Bastun: ånga väller ut och skymmer sikten så att jägaren inte kan sikta.',theme:'bad',half:24,s:[0,12],k:[0,-11],show:[0,12.2]},
 guld:{n:'Guldkulissen',about:'Nedlagd westernpark. Hotellet har två plan och balkong mot gatan, med kulisser på andra sidan spåret.',quirk:'Parktåget: hör du visslan, lura ut jägaren på spåret.',theme:'guld',half:24,s:[-4,16],k:[-4,-7],show:[-4.2,5.6]}
};
const themeOf=m=>MAPS[m]?MAPS[m].theme:'varv';

function build(w,cx,cz,rot=0,mir=false){
 const tr=(x,z)=>{if(mir)x=-x;for(let i=0;i<rot;i++)[x,z]=[-z,x];return[cx+x,cz+z]},sw=rot%2;
 const lvOf=(y0,y1)=>(y0<1.8&&y1>.1?1:0)|(y1>LH+.2&&y0<LH+1.8?2:0);
 const add=(x,z,sx,sz,y0,y1,kind,ex={})=>{const[a,b]=tr(x,z);const q={x:a,z:b,hx:(sw?sz:sx)/2,hz:(sw?sx:sz)/2,y0,y1,kind,on:true,lv:lvOf(y0,y1),...ex};w.boxes.push(q);return q};
 const T={
  add,
  wall(x1,z1,x2,z2,l=0,kind='wall'){const a=abs(x1-x2),b=abs(z1-z2),rail=kind==='rail',th=rail?.14:.4,y=l*LH;
   add((x1+x2)/2,(z1+z2)/2,a>b?a:th,a>b?th:b,y,y+(rail?.95:l?2.6:3),kind)},
  box(x,z,sx,sz,high,l=0){add(x,z,sx,sz,l*LH,l*LH+(high?2.6:1.05),high?'cont':'low')},
  op(x,z,ax,type,l=0,wd=type==='win'?1.4:1.8){const[a,b]=tr(x,z),A=sw?(ax==='x'?'z':'x'):ax;
   const o={type,x:a,z:b,ax:A,w:wd,l,y:l*LH,down:type==='win',gone:false,used:0,block:0,back:0,fall:0};
   const n=type==='win'?.4:.7;o.box=add(x,z,ax==='x'?n:wd,ax==='x'?wd:n,l*LH,l*LH+1,'op',{op:o});o.box.on=o.down;w.ops.push(o)},
  win(x,z,ax,l){T.op(x,z,ax,'win',l)},pal(x,z,ax,l){T.op(x,z,ax,'pal',l)},
  // straight wall with openings: [position along the wall, 'win' | 'pal' | 'door' , width]
  run(x1,z1,x2,z2,ops=[],l=0,kind='wall'){const h=abs(x2-x1)>abs(z2-z1),c=h?z1:x1;let p=h?min(x1,x2):min(z1,z2);const end=h?max(x1,x2):max(z1,z2);
   const seg=(a,b)=>{if(b-a>.05)h?T.wall(a,c,b,c,l,kind):T.wall(c,a,c,b,l,kind)};
   for(const[at,type,wd=type==='win'?1.4:1.8]of[...ops].sort((a,b)=>a[0]-b[0])){seg(p,at-wd/2);if(type!=='door')T.op(h?at:c,h?c:at,h?'z':'x',type,l);p=at+wd/2}seg(p,end)},
  floor(x1,z1,x2,z2,holes=[]){const xs=[x1,x2],zs=[z1,z2];for(const h of holes){xs.push(h[0],h[2]);zs.push(h[1],h[3])}
   xs.sort((a,b)=>a-b);zs.sort((a,b)=>a-b);
   for(let j=0;j<zs.length-1;j++){let st=null;for(let i=0;i<xs.length;i++){const mx=(xs[i]+xs[i+1])/2,mz=(zs[j]+zs[j+1])/2;
     const solid=i<xs.length-1&&zs[j+1]>zs[j]&&xs[i+1]>xs[i]&&!holes.some(h=>mx>h[0]&&mx<h[2]&&mz>h[1]&&mz<h[3]);const skip=i<xs.length-1&&xs[i+1]===xs[i];if(skip)continue;
     if(solid&&st===null)st=xs[i];if(!solid&&st!==null){const q=add((st+xs[i])/2,(zs[j]+zs[j+1])/2,xs[i]-st,zs[j+1]-zs[j],LH-.2,LH,'floor');q.lv=0;w.floors.push(q);st=null}}}},
  // stairs climb towards dir along ax
  stairs(x,z,ax,dir,len=5,wd=1.8){const s={x,z,ax,dir,len,hx:(ax==='x'?len:wd)/2,hz:(ax==='x'?wd:len)/2};w.stairs.push(s);
   const o=wd/2+.08,e=len/2;
   for(const k of[-1,1])add(ax==='x'?x:x+k*o,ax==='x'?z+k*o:z,ax==='x'?len:.16,ax==='x'?.16:len,0,LH+.95,'stairside');
   const bx=ax==='x'?x+dir*e:x,bz=ax==='x'?z:z+dir*e;add(bx,bz,ax==='x'?.16:wd,ax==='x'?wd:.16,0,LH-.25,'stairend').lv=1;
   const cx=ax==='x'?x-dir*(e+.05):x,cz=ax==='x'?z:z-dir*(e+.05);add(cx,cz,ax==='x'?.14:wd,ax==='x'?wd:.14,LH,LH+.95,'rail',{lv:2,ghost:true})}
 };return T}

const LAYOUT={
 skola(w){const t=build(w,0,0),K=(id,x,z,r=0,m=false)=>TILES[id].f(build(w,x,z,r,m));
  // schoolhouse 16 x 10, two floors
  t.run(-8,-5,8,-5,[[-5,'win'],[1,'door'],[4.2,'win']]);t.run(-8,5,8,5,[[-4.5,'win'],[2.6,'pal']]);
  t.run(-8,-5,-8,5,[[2,'door']]);t.run(8,-5,8,5,[[-3.2,'door']]);t.run(-1.5,-5,-1.5,5,[[-3,'door'],[2.5,'pal']]);
  t.stairs(6.8,1,'z',-1,5);
  t.floor(-8,-5,8,5,[[5.9,-1.5,7.7,3.5],[-5.6,-2.6,-3.4,-.4]]);
  t.run(-8,-5,8,-5,[[3,'win']],1);t.run(-8,5,8,5,[[-5,'win'],[1.5,'win']],1);t.run(-8,-5,-8,5,[[0,'win']],1);t.run(8,-5,8,5,[],1);
  t.run(-1.5,-5,-1.5,5,[[-3.4,'pal'],[2.8,'door']],1);
  w.roofs.push({x:0,z:0,hx:8.5,hz:5.6,y:LH+2.6,rise:2.6});
  // play castle
  t.floor(12.5,-16,17.5,-11);t.stairs(15,-8.5,'z',-1,5);
  t.run(12.5,-16,17.5,-16,[],1,'rail');t.run(17.5,-16,17.5,-11,[[-13.5,'door']],1,'rail');t.run(12.5,-16,12.5,-11,[[-13.5,'door']],1,'rail');
  t.run(12.5,-11,14,-11,[],1,'rail');t.run(16,-11,17.5,-11,[],1,'rail');
  t.run(12.6,-15.9,17.4,-15.9,[[15,'win']]);t.run(12.6,-15.9,12.6,-13.6);t.run(17.4,-15.9,17.4,-13.6);
  K('lt',-15.5,-13,0);K('verk',-15,14,0,true);K('lang',15,13.5,0);
  t.box(-15.5,0,4,1.6,0);t.box(15.5,3.5,1.6,3.4,0);t.box(1,-14,5,1.6,0);t.pal(-2.4,-14,'z');t.box(-4.6,-14,2.6,1.6,1);
  w.bell={t:26,ring:0,x:0,z:0};w.patch.push(['asfalt',0,9,9,4],['asfalt',15,-13.5,4.5,4.5],['asfalt',0,-10,11,2.4],['golv',0,0,8,5]);
  w.lamps.push([-4.5,2.6,2,'in'],[3.2,2.6,0,'in'],[2,5.4,0,'in'],[-8.5,2.7,2,'ut'],[2.6,2.9,5.5,'ut'])},
 bad(w){const t=build(w,0,0),K=(id,x,z,r=0,m=false)=>TILES[id].f(build(w,x,z,r,m));
  t.run(-10,-8,10,-8,[[-5,'win'],[4,'pal']]);t.run(-10,-5,7,-5,[[-7.6,'door'],[0,'win'],[5,'door']]);
  t.run(10,-8,10,8,[[-2,'win'],[3.6,'pal']]);t.run(7,-5,7,8,[[-1,'door'],[5.4,'win']]);
  t.run(-10,-8,-10,8,[[-2,'door'],[5,'win']]);t.run(-10,8,7,8,[[-3.5,'pal'],[4,'door']]);t.run(7,8,10,8);
  t.run(-6,1,-6,8,[[3,'door']]);t.run(-10,1,-6,1);
  t.floor(-10,-8,10,-5);t.floor(7,-5,10,8);t.floor(-1,-5,1,-2.6);
  t.stairs(-12.5,-6.5,'x',1,5);t.stairs(8.5,10.5,'z',-1,5);
  t.run(-10,-8,10,-8,[],1,'rail');t.run(10,-8,10,8,[[-2,'door']],1,'rail');t.run(-10,-5,7,-5,[[0,'door',2],[-7,'door']],1,'rail');t.run(7,-5,7,8,[[2,'door']],1,'rail');
  t.box(-3,-6.6,1.6,1.1,1,1);t.box(9.4,4.8,.8,2,0,1);
  t.add(-7.9,-6.5,3.8,1.8,LH+2.1,LH+2.5,'awn').lv=0;
  w.water.push([-5,-3.6,5,3.4],[-24,-24,24,-13.5]);w.dry.push([9,-21,21,-15],[-22,-20,-8,-14.6]);
  K('lag',14.6,-18,0);K('lang',-14,-17.3,0);K('gang',-15,16,0);K('lt',17.4,16.5,0);K('verk',17.6,-2.5,1);K('lag',-17.5,3,1,true);
  t.box(0,17.5,5,1.5,0);w.steam={x:-1,z:6,r:4.6,t:14,on:0};
  w.patch.push(['dack',0,0,11.5,9.5],['dack',15,-18,6,3],['dack',-15,-17.3,7,2.7],['dack',0,-12.5,2,3.4]);
  w.lamps.push([-8,2.7,5,'in'],[8.5,2.5,0,'in'],[0,2.9,-5.6,'in'],[-10.5,2.7,-2,'ut'],[4,2.8,8.5,'ut'])},
 guld(w){const t=build(w,0,0),K=(id,x,z,r=0,m=false)=>TILES[id].f(build(w,x,z,r,m));
  // hotel with balcony over the street
  t.run(2,-7,2,5,[[-2.6,'pal'],[2.6,'win']]);t.run(2,5,14,5,[[6,'win'],[11.8,'door']]);t.run(14,-7,14,5,[[2,'pal']]);t.run(2,-7,14,-7,[[3.3,'door'],[12.2,'win']]);
  t.stairs(7.3,-5.8,'x',1,5);t.run(9.5,-4.8,9.5,5,[[-2.8,'door'],[2.6,'win']]);t.box(5.8,.4,4,1,0);
  t.floor(2,-7,14,5,[[4.8,-6.7,9.8,-4.9]]);t.floor(0,-7,2,5);
  t.run(2,-7,2,5,[[-3.6,'door'],[-.5,'win'],[2.8,'door']],1);t.run(2,5,14,5,[[9,'win']],1);t.run(14,-7,14,5,[[-1,'win']],1);t.run(2,-7,14,-7,[[12,'win']],1);
  t.run(8,-4.8,8,5,[[-2.8,'door'],[2.6,'pal']],1);
  t.run(0,-7,0,5,[[-1,'door',2.2]],1,'rail');t.run(0,-7,2,-7,[],1,'rail');t.run(0,5,2,5,[],1,'rail');
  t.add(.9,-1,2.5,12.4,LH+2.3,LH+2.6,'awn').lv=0;
  w.roofs.push({x:8,z:-1,hx:6.4,hz:6.4,y:LH+2.6,rise:.5});
  K('lt',-17,-15,0);K('verk',-17.2,0,0,true);K('gang',-17,15,0);K('lang',11,13,0);K('lag',14.4,-15.6,0);K('lt',.4,-16.4,0,true);
  t.box(20,-5,2.4,2.4,1);t.box(-4.2,-1,2.6,1.4,0);t.box(-3.4,10.8,3,1.4,0);t.box(20.4,5.5,1.4,3,0);
  w.train={x:-9,t:18,state:'off',hl:5.2,v:9};w.train.box=t.add(-9,-90,1.9,10.4,0,2.5,'train');w.train.box.on=false;
  w.patch.push(['tra',.9,-1,1.1,6.4],['golv',8,-1,6,6]);
  w.lamps.push([5.5,2.6,0,'in'],[11.6,2.6,0,'in'],[5,5.4,0,'in'],[1.2,2.7,-4.4,'ut'],[-6.4,4.6,12.5,'stolpe'])}
};

function makeWorld(m){
 const M=MAPS[m],w={id:m,theme:themeOf(m),half:M?M.half:17,boxes:[],ops:[],floors:[],stairs:[],water:[],dry:[],roofs:[],patch:[],lamps:[],gates:[],
  s:M?M.s:[0,11],k:M?M.k:[0,-11.5],show:M?M.show:[0,11.8]};
 if(m==='varv'){const bag=['lt','verk','lang','lag','gang','lt','verk','lag'].sort(()=>random()-.5);
  for(let i=-1;i<2;i++)for(let j=-1;j<2;j++)TILES[i||j?bag.pop():'skjul'].f(build(w,i*19,j*19,floor(random()*4),random()<.5));
  for(const[x,z]of[[-9.5,-9.5],[9.5,-9.5],[-9.5,9.5],[9.5,9.5]]){build(w,x,z,floor(random()*2)).box(0,0,2,1.4,random()<.5);w.lamps.push([x,4.6,z,'stolpe'])}
 }else if(M)LAYOUT[m](w);else{TILES[m].f(build(w,0,0));w.lamps.push([-10,4.6,8,'stolpe'],[10,4.6,-8,'stolpe'])}
 const H=w.half,t=build(w,0,0);for(const[x,z,a,b]of[[0,-H-.5,2*H+2,1],[0,H+.5,2*H+2,1],[-H-.5,0,1,2*H+2],[H+.5,0,1,2*H+2]])t.add(x,z,a,b,0,2.2,'edge').lv=3;
 for(const r of w.roofs){t.add(r.x,r.z,r.hx*2-.4,r.hz*2-.4,r.y,r.y+.2,'roof').lv=0}
 nav(w);return w}

/* ---------- Queries ---------- */
const inR=(b,x,z)=>abs(x-b.x)<=b.hx&&abs(z-b.z)<=b.hz;
const floorAt=(x,z,w=W)=>w.floors.some(b=>inR(b,x,z));
const stairAt=(x,z,w=W)=>w.stairs.find(b=>inR(b,x,z));
const prog=(s,x,z)=>clamp(((s.ax==='x'?x-s.x:z-s.z)*s.dir/s.len)+.5,0,1);
const wet=(x,z,w=W)=>{const q=r=>x>r[0]&&x<r[2]&&z>r[1]&&z<r[3];return w.water.some(q)&&!w.dry.some(q)};
// horizontal segment vs boxes on one level: fraction travelled (1 = clear)
function ray2(x1,z1,x2,z2,r,l,test){let best=1;const dx=x2-x1,dz=z2-z1,bit=l?2:1;
 for(const b of W.boxes){if(!b.on||!(b.lv&bit)||(test&&!test(b)))continue;let a=0,e=1;const hx=b.hx+r,hz=b.hz+r;
  if(abs(dx)<1e-6){if(abs(x1-b.x)>=hx)continue}else{let p=(b.x-hx-x1)/dx,q=(b.x+hx-x1)/dx;if(p>q)[p,q]=[q,p];a=max(a,p);e=min(e,q)}
  if(abs(dz)<1e-6){if(abs(z1-b.z)>=hz)continue}else{let p=(b.z-hz-z1)/dz,q=(b.z+hz-z1)/dz;if(p>q)[p,q]=[q,p];a=max(a,p);e=min(e,q)}
  if(a<=e&&a<best)best=a}return best}
function ray3(x1,y1,z1,x2,y2,z2,r,test){let best=1;const o=[x1,y1,z1],d=[x2-x1,y2-y1,z2-z1];
 for(const b of W.boxes){if(!b.on||b.ghost||(test&&!test(b)))continue;const c=[b.x,(b.y0+b.y1)/2,b.z],h=[b.hx+r,(b.y1-b.y0)/2+r,b.hz+r];let a=0,e=1,ok=true;
  for(let i=0;i<3&&ok;i++){if(abs(d[i])<1e-6){if(abs(o[i]-c[i])>=h[i])ok=false}else{let p=(c[i]-h[i]-o[i])/d[i],q=(c[i]+h[i]-o[i])/d[i];if(p>q)[p,q]=[q,p];a=max(a,p);e=min(e,q);if(a>e)ok=false}}
  if(ok&&a<best)best=a}return best}
function sees(a,b){const t=W.steam;if(t&&t.on>0&&hypot(a.x-b.x,a.z-b.z)>2.2){const dx=b.x-a.x,dz=b.z-a.z,u=clamp(((t.x-a.x)*dx+(t.z-a.z)*dz)/(dx*dx+dz*dz||1),0,1);if(hypot(a.x+dx*u-t.x,a.z+dz*u-t.z)<t.r)return false}
 return ray3(a.x,a.y+1.6,a.z,b.x,b.y+1.2,b.z,0)>=1}
function walkSeg(ax,az,al,bx,bz,bl){
 if(al!==bl){const s=stairAt(ax,az);if(!s||s!==stairAt(bx,bz))return false}
 if(ray2(ax,az,bx,bz,.33,al)<1)return false;
 if(al||bl){const n=ceil(hypot(bx-ax,bz-az)/.3);for(let i=1;i<=n;i++){const x=ax+(bx-ax)*i/n,z=az+(bz-az)*i/n;if(!floorAt(x,z)&&!stairAt(x,z))return false}}return true}
function collide(p,r){let hit=null;const bit=p.l?2:1;for(let n=0;n<2;n++)for(const b of W.boxes){if(!b.on||!(b.lv&bit))continue;
  const dx=p.x-b.x,dz=p.z-b.z,cx=clamp(dx,-b.hx,b.hx),cz=clamp(dz,-b.hz,b.hz),ex=dx-cx,ez=dz-cz,d=hypot(ex,ez);
  if(d>=r)continue;hit=b;
  if(d>1e-5){p.x+=ex/d*(r-d);p.z+=ez/d*(r-d)}
  else if(b.hx-abs(dx)<b.hz-abs(dz))p.x=b.x+(dx<0?-1:1)*(b.hx+r);else p.z=b.z+(dz<0?-1:1)*(b.hz+r)}
 return hit}
// height, stairs and falling. Returns 'land' on touchdown.
function ground(e,dt){const s=stairAt(e.x,e.z);
 if(s){const p=prog(s,e.x,e.z);if(abs(e.y-p*LH)<1.1){const was=e.air;e.y=p*LH;e.l=p>.5?1:0;e.air=false;e.vy=0;return was?'land':''}}
 if(e.l){if(floorAt(e.x,e.z)){e.y=LH;return''}e.l=0;e.air=true;e.vy=0}
 if(e.y>0){e.air=true;e.vy=(e.vy||0)-19*dt;e.y+=e.vy*dt;if(e.y<=0){e.y=0;e.vy=0;e.air=false;return'land'}}return''}

/* ---------- Navigation: grid with two layers, Dijkstra outward from the target ---------- */
function nav(w){const H=w.half,N=w.N=2*H/CELL,Q=w.Q=N*N;
 w.base=new Uint8Array(2*Q);w.opi=new Int16Array(2*Q);w.col=new Uint8Array(2*Q);w.fl=new Uint8Array(Q);w.sc=new Int8Array(Q).fill(-1);w.air=new Uint8Array(Q);w.dist=new Float32Array(2*Q);
 for(let q=0;q<Q;q++){const x=-H+(q%N+.5)*CELL,z=-H+(floor(q/N)+.5)*CELL,s=stairAt(x,z,w);if(s)w.sc[q]=prog(s,x,z)>.5?1:0;w.fl[q]=floorAt(x,z,w)?1:0;
  for(const b of w.boxes){if(!b.lv||b.kind==='train')continue;const dx=max(0,abs(x-b.x)-b.hx),dz=max(0,abs(z-b.z)-b.hz);if(dx*dx+dz*dz>=.39*.39)continue;
   for(let l=0;l<2;l++)if(b.lv&(l?2:1)){const c=q+l*Q;if(b.op){w.opi[c]=w.ops.indexOf(b.op)+1;w.col[c]=abs(b.op.ax==='x'?z-b.z:x-b.x)<.3?1:0;if(l&&w.col[c])w.fl[q]=1}else w.base[c]=1}}}
 for(let j=1;j<N-1;j++)for(let i=1;i<N-1;i++){const q=j*N+i;if(!w.base[q]&&!w.base[q+Q]&&!w.fl[q]&&w.sc[q]<0&&!w.opi[q]&&[q-1,q+1,q-N,q+N].some(p=>w.fl[p]&&!w.base[p+Q]))w.air[q]=1}}
const xyOf=(x,z)=>{const N=W.N;return clamp(floor((z+W.half)/CELL),0,N-1)*N+clamp(floor((x+W.half)/CELL),0,N-1)};
const nodeOf=(q,l)=>q+(W.sc[q]>=0?W.sc[q]:l)*W.Q;
const cx=c=>-W.half+(c%W.Q%W.N+.5)*CELL,cz=c=>-W.half+(floor(c%W.Q/W.N)+.5)*CELL,cl=c=>c>=W.Q?1:0;
const closed=o=>o.down&&!o.gone;
function enter(c){if(W.base[c])return-1;const q=c%W.Q;if(c>=W.Q&&!W.fl[q]&&W.sc[q]<0)return-1;const o=W.opi[c];if(o&&closed(W.ops[o-1]))return W.col[c]?(W.ops[o-1].type==='win'?3.2:4.2):-1;return 0}
const hk=[],hv=[];
function hpush(k,v){let i=hk.length;hk.push(k);hv.push(v);while(i){const p=(i-1)>>1;if(hk[p]<=k)break;hk[i]=hk[p];hv[i]=hv[p];i=p}hk[i]=k;hv[i]=v}
function hpop(){const v=hv[0],k=hk.pop(),l=hv.pop(),n=hk.length;if(n){let i=0;for(;;){let c=2*i+1;if(c>=n)break;if(c+1<n&&hk[c+1]<hk[c])c++;if(hk[c]>=k)break;hk[i]=hk[c];hv[i]=hv[c];i=c}hk[i]=k;hv[i]=l}return v}
function field(tx,tz,tl,pen){const{N,Q}=W,D=W.dist;D.fill(1e9);hk.length=hv.length=0;const s=xyOf(tx,tz),si=s%N,sj=floor(s/N);
 for(let r=0;r<5&&!hk.length;r++)for(let j=max(0,sj-r);j<=min(N-1,sj+r);j++)for(let i=max(0,si-r);i<=min(N-1,si+r);i++){const c=nodeOf(j*N+i,tl);if(cl(c)!==tl&&r)continue;if(enter(c)>=0&&D[c]>1e8&&(!r||ray2(tx,tz,cx(c),cz(c),.02,tl)>=1)){D[c]=hypot(cx(c)-tx,cz(c)-tz);hpush(D[c],c)}}
 while(hk.length){const k=hk[0],c=hpop();if(k>D[c]+1e-4)continue;const q=c%Q,l=c>=Q?1:0,i=q%N,j=floor(q/N);
  for(let b=-1;b<2;b++)for(let a=-1;a<2;a++){if(!a&&!b)continue;const x=i+a,y=j+b;if(x<0||y<0||x>=N||y>=N)continue;const p=y*N+x;
   if(!l&&W.air[q]&&!(a&&b)&&W.fl[p]&&W.sc[p]<0){const u=p+Q,e=enter(u);if(e>=0&&k+2+e<D[u]-1e-4){D[u]=k+2+e;hpush(D[u],u)}}
   const n=nodeOf(p,l),e=enter(n);if(e<0)continue;
   if(a&&b&&(enter(nodeOf(j*N+x,l))!==0||enter(nodeOf(y*N+i,l))!==0))continue;
   let g=k+(a&&b?.7071:.5)*(cl(n)?1:wet(cx(n),cz(n))?1.25:1)+e;if(pen&&cl(n)===pen.l){const dx=cx(n)-pen.x,dz=cz(n)-pen.z;if(dx*dx+dz*dz<2.2)g+=5}
   if(g<D[n]-1e-4){D[n]=g;hpush(g,n)}}}}
function route(x,z,l,n){const{N,Q}=W,D=W.dist,out=[];let c=nodeOf(xyOf(x,z),l);
 if(D[c]>1e8){let b=1e9,bc=c;const q=c%Q,i=q%N,j=floor(q/N);for(let v=-2;v<3;v++)for(let u=-2;u<3;u++){const a=i+u,e=j+v;if(a<0||e<0||a>=N||e>=N)continue;const m=nodeOf(e*N+a,l);if(cl(m)!==l)continue;const s=D[m]+hypot(u,v)*3;if(s<b&&s<1e8&&ray2(x,z,cx(m),cz(m),.2,l)>=1){b=s;bc=m}}c=bc;out.push(c)}
 for(;n--;){let b=D[c],bc=-1;const q=c%Q,L=c>=Q?1:0,i=q%N,j=floor(q/N);
  for(let v=-1;v<2;v++)for(let u=-1;u<2;u++){if(!u&&!v)continue;const a=i+u,e=j+v;if(a<0||e<0||a>=N||e>=N)continue;const p=e*N+a;
   if(L&&W.sc[q]<0&&!(u&&v)&&W.air[p]&&D[p]+1.5<b){b=D[p]+1.5;bc=p}
   const m=nodeOf(p,L);if(enter(m)<0)continue;if(u&&v&&(enter(nodeOf(j*N+a,L))!==0||enter(nodeOf(e*N+i,L))!==0))continue;if(D[m]<b){b=D[m];bc=m}}
  if(bc<0)break;c=bc;out.push(c)}return out}
