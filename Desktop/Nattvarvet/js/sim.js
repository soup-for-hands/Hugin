'use strict';
/* Rules: survivor, hunters, map quirks, objectives. No drawing here; fx() and say() are defined in audio.js and main.js. */
const KILLERS={
 vakt:{n:'Nattvakten',spd:4.6,about:'Ingen kraft, bara ben. Bäst för att nöta loopar, vinklar och finter.'},
 panna:{n:'Pannan',spd:4.6,about:'Snabb rusare. Fräser i en dryg sekund och skjuter fram i 11 m/s. En rusning fäller dig direkt, men svänger dåligt.'},
 nit:{n:'Nitaren',spd:4.4,about:'Kastar glödande nitar över låga hinder. Bryt sikten, eller byt riktning när armen går upp.'},
 tjar:{n:'Tjärkokaren',spd:4.6,about:'Stör loopar. Kastar tjära dit du är på väg. Den saktar dig och stoppar snabba hopp.'}
};
const LEVELS=[['0','Följer efter'],['1','Genar'],['2','Lurar dig'],['3','Mardröm']];
const ACC=[.25,.65,.95,1],LEAD=[0,.35,.7,.8],TURN=[0,.14,.34,.5],SPREAD=[.1,.05,.025,.015];
const NEED=5;
let G=null,opt=null;

const nrm=(o,p)=>o.ax==='x'?p.x-o.x:p.z-o.z,alg=(o,p)=>o.ax==='x'?p.z-o.z:p.x-o.x;
const sideAt=(o,s,d,al=0)=>o.ax==='x'?{x:o.x+s*d,z:o.z+al}:{x:o.x+al,z:o.z+s*d};
const isEsc=()=>opt.goal==='esc'&&!!MAPS[opt.m];

function newGame(){
 W=makeWorld(opt.m);const e=(p,f)=>({x:p[0],z:p[1],y:0,l:0,vx:0,vz:0,vy:0,air:false,f});
 G={t:0,over:false,won:false,esc:isEsc(),items:[],kit:null,got:0,
  s:{...e(W.s,PI),hp:2,st:'run',straight:0,buf:0,boost:0,inv:0,tar:0,slow:0,lastOp:null,lastOpT:-9},
  k:{...e(W.k,0),st:'chase',t:1,cd:4,ammo:5,blood:0,db:null,think:1,rt:0,moon:false,path:[]},
  shots:[],pots:[],tar:[],hist:[],
  stat:{fast:0,med:0,slow:0,drop:0,early:0,stun:0,brk:0,dodge:0,hits:[],best:0,since:0}};
 if(MAPS[opt.m])placeGoals();
}
// flares, first-aid kit and gates go on cells that can be walked to from the start
function placeGoals(){field(W.s[0],W.s[1],0);const D=W.dist,ok=[];
 for(let c=0;c<2*W.Q;c++)if(D[c]<1e8&&!W.opi[c]&&W.sc[c%W.Q]<0&&!(W.train&&abs(cx(c)-W.train.x)<1.8))ok.push(c);
 const taken=[{x:W.s[0],z:W.s[1],y:0}],pick=(list,gap)=>{for(let g=gap;g>=0;g-=1)for(let n=0;n<60;n++){const c=list[floor(random()*list.length)],p={x:cx(c),z:cz(c),y:cl(c)*LH,l:cl(c)};if(taken.every(t=>hypot(t.x-p.x,t.z-p.z)+abs(t.y-p.y)>=g)){taken.push(p);return p}}};
 if(G.esc){const up=ok.filter(c=>cl(c)),dn=ok.filter(c=>!cl(c));for(let i=0;i<NEED;i++)G.items.push({...pick(i===0&&up.length?up:dn,13),got:false});G.kit={...pick(ok,9),got:false}}
 for(const s of[-1,1]){const z=s*(W.half-1.2);for(let i=0;i<W.half*2-6;i++){const x=(i%2?1:-1)*ceil(i/2);if([-1,0,1].every(d=>D[xyOf(x+d,z)]<1e8)&&!(W.train&&abs(x-W.train.x)<3)&&!wet(x,z)){W.gates.push({x,z,s});break}}}
 if(W.gates.length<2)for(let i=0;i<40;i++){const z=(i%2?1:-1)*ceil(i/2),x=W.half-1.2;if([-1,0,1].every(d=>D[xyOf(x,z+d)]<1e8)&&!wet(x,z)){W.gates.push({x,z,s:0});break}}}

const near=p=>{if(p.air)return null;let b=null,bd=9;for(const o of W.ops){if(o.gone||o.l!==p.l||abs(o.y-p.y)>.6)continue;const n=abs(nrm(o,p)),a=abs(alg(o,p));if(n<1.35&&a<o.w/2+.3&&n+a*.5<bd){bd=n+a*.5;b=o}}return b};
const WHY={
 fonster:['Träffad i fönstret','Träffad i fönstret','Du påbörjade hoppet för sent. Var framme vid fönstret med minst tre meters lucka, annars fortsätter du förbi och tar nästa hinder.'],
 pallhopp:['Träffad vid pallen','Träffad när du hoppade över en pall','Vänta på andra sidan av en fälld pall tills jägaren väljer att bryta den eller gå runt. Jägaren når över den.'],
 girig:['För girig med pallen','Träffad bredvid en stående pall','Du hade en pall inom räckhåll men väntade för länge. Fäll den när jägaren är ungefär tre meter bort.'],
 oppet:['Träffad i öppet fält','Träffad i öppet fält','Du var långt från fönster och pallar. Bestäm nästa plats medan du fortfarande har försprång.'],
 loop:['Ifattagen i loopen','Ifattagen runt loopen','Jägaren tog in på dig runt hörnen. Håll dig tätt mot väggen, ta snäva svängar och titta bakåt för att se om jägaren vänder.'],
 trappa:['Ifattagen i trappan','Ifattagen i eller vid en trappa','En trappa är en återvändsgränd i några sekunder. Gå bara upp med minst fem meters lucka, och bestäm innan var du ska hoppa ner.'],
 rus:['Påkörd av Pannan','Påkörd i en rusning','När det börjar fräsa: gå runt ett hörn, ner i vatten eller upp på ett annat plan. Spring aldrig rakt bort över öppen mark.'],
 nit:['Träffad av en nit','Träffad av en nit','Lägg en hög vägg mellan er när armen går upp. Om det inte går, vänd tvärt precis när den släpper.'],
 tjar:['Ifattagen i tjäran','Ifattagen medan du satt i tjära','Lämna loopen så fort tjäran flyger. I tjära går det varken att springa ikapp eller hoppa snabbt.']};
function hitBy(why,dmg=1){const s=G.s,k=G.k;if(s.inv>0||G.over)return false;s.hp-=dmg;
 G.stat.best=max(G.stat.best,G.t-G.stat.since);G.stat.since=G.t;G.stat.hits.push({t:G.t,why});
 s.inv=1.8;s.boost=1.8;s.slow=0;k.blood=0;fx('hit',s);
 if(s.hp<=0){s.hp=0;G.over=true;s.st='down';fx('down',s);later(finish,1500)}else say(WHY[why][0]);return true}
function cause(){const s=G.s;if(s.st==='vault')return s.op.type==='win'?'fonster':'pallhopp';
 if(s.tar>0)return'tjar';if(s.lastOp&&G.t-s.lastOpT<.9)return s.lastOp.type==='win'?'fonster':'pallhopp';
 if(W.stairs.some(t=>hypot(t.x-s.x,t.z-s.z)<t.len/2+1.2)&&(s.l||s.y>.1))return'trappa';
 let d=99;for(const o of W.ops){if(o.gone||o.l!==s.l)continue;const e=hypot(o.x-s.x,o.z-s.z);if(!o.down&&e<2.2)return'girig';d=min(d,e)}return d>8?'oppet':'loop'}
function dropPallet(o){const s=G.s,k=G.k,sd=sign(nrm(o,s))||1,kn=nrm(o,k),dk=hypot(k.x-s.x,k.z-s.z,k.y-s.y);
 o.down=true;o.box.on=true;o.fall=.001;G.stat.drop++;const a=clamp(alg(o,s),-o.w/2+.3,o.w/2-.3);if(abs(nrm(o,s))<.7)Object.assign(s,sideAt(o,sd,.7,a));
 s.st='drop';s.t=.28;s.vx=s.vz=0;fx('wood',o);
 if(k.l===o.l&&!k.air&&abs(k.y-o.y)<.6&&abs(kn)<1.15&&abs(alg(o,k))<o.w/2+.45&&!['vault','stun'].includes(k.st)){stun(2);say('Pall i skallen!');
   const ks=sign(kn)||-sd;if(abs(kn)<.8)Object.assign(k,sideAt(o,ks,.8,clamp(alg(o,k),-o.w/2+.3,o.w/2-.3)))}
 else if(dk>6.5){G.stat.early++;say('Tidig pall, du hade '+dk.toFixed(0)+' m på dig')}}
function stun(t){const k=G.k;k.st='stun';k.t=t;k.cd=max(k.cd,3);k.blood=0;k.db=null;k.vx=k.vz=0;G.stat.stun++;fx('stun',k)}
function vault(o,run){const s=G.s,sd=sign(nrm(o,s))||1,v=hypot(s.vx,s.vz)||1,into=-(o.ax==='x'?s.vx:s.vz)*sd/v,win=o.type==='win';let q,d;
 if(!run){q='slow';d=win?1.5:1.1}else if(s.tar<=0&&into>.8&&s.straight>.22){q='fast';d=win?.5:.7}else{q='med';d=win?.95:.9}
 G.stat[q]++;say({fast:'Snabbt hopp',slow:'Långsamt hopp, du gick',med:s.tar>0?'Tjäran bromsade hoppet':'Mellanhopp, spring rakare mot öppningen'}[q],.9);
 const a=clamp(alg(o,s),-o.w/2+.35,o.w/2-.35);
 Object.assign(s,{st:'vault',op:o,t:0,d,from:{x:s.x,z:s.z},to:sideAt(o,-sd,.95,a),q});s.f=atan2(s.to.x-s.x,s.to.z-s.z);
 o.used++;fx('vault',o);if(win&&o.used>=3){o.block=25;o.used=0;s.late='Fönstret är spärrat i 25 sekunder'}}

function stepSurvivor(dt,inp){const s=G.s;
 s.buf=inp.act?.22:max(0,s.buf-dt);s.boost=max(0,s.boost-dt);s.inv=max(0,s.inv-dt);s.slow=max(0,s.slow-dt);s.tar=max(0,s.tar-dt);
 if(!s.air)for(const p of G.tar)if(p.l===s.l&&hypot(p.x-s.x,p.z-s.z)<p.r)s.tar=.6;
 s.wet=!s.l&&s.y<.1&&wet(s.x,s.z);
 if(s.st==='down'){s.vx=s.vz=0;ground(s,dt);return}
 if(s.st==='drop'){s.t-=dt;ground(s,dt);if(s.t<=0)s.st='run';return}
 if(s.st==='vault'){s.t+=dt;const u=min(1,s.t/s.d);s.x=s.from.x+(s.to.x-s.from.x)*u;s.z=s.from.z+(s.to.z-s.from.z)*u;s.vx=(s.to.x-s.from.x)/s.d;s.vz=(s.to.z-s.from.z)/s.d;
  if(u>=1){s.st='run';s.lastOp=s.op;s.lastOpT=G.t;s.straight=.3;if(s.late){say(s.late);s.late=''}}return}
 const m=hypot(inp.x,inp.z),go=m>.15;let sp=go?(s.boost>0?6:inp.run?4:2.26):0;if(s.tar>0)sp*=.82;if(s.wet)sp*=.8;if(s.slow>0)sp*=.6;
 const nx=go?inp.x/m*sp:0,nz=go?inp.z/m*sp:0;
 if(go){const h=atan2(nx,nz);s.straight=abs(angd(s.h??h,h))<.12&&inp.run?s.straight+dt:max(0,s.straight-dt*3);s.h=h;s.f+=angd(s.f,h)*min(1,dt*14)}else s.straight=0;
 const e=1-exp(-dt*(s.air?3:18));s.vx+=(nx-s.vx)*e;s.vz+=(nz-s.vz)*e;
 if(s.buf>0){const o=near(s);if(o&&!(o.block>0)){s.buf=0;if(o.type==='pal'&&!o.down)dropPallet(o);else vault(o,inp.run&&go);return}else if(o){s.buf=0;fx('nope');say('Fönstret är spärrat i '+ceil(o.block)+' s')}}
 s.x+=s.vx*dt;s.z+=s.vz*dt;collide(s,.3);
 if(ground(s,dt)==='land'){s.slow=.32;fx('land',s)}}

function kMove(vx,vz,dt,sm=12){const k=G.k,w=!k.l&&k.y<.1&&wet(k.x,k.z)?.8:1,e=1-exp(-dt*(k.air?3:sm));k.vx+=(vx*w-k.vx)*e;k.vz+=(vz*w-k.vz)*e;k.x+=k.vx*dt;k.z+=k.vz*dt;
 if(hypot(k.vx,k.vz)>.4)k.f+=angd(k.f,atan2(k.vx,k.vz)+(k.moon?PI:0))*min(1,dt*9);return collide(k,.38)}
function breakOp(o){o.gone=true;o.down=false;o.box.on=false;o.back=G.esc?1e9:MAPS[opt.m]?50:22;G.stat.brk++;fx('smash',o)}
function stepKiller(dt){const k=G.k,s=G.s,K=KILLERS[opt.k],L=+opt.d;
 k.cd-=dt;k.t-=dt;k.blood+=dt;
 if(k.st!=='vault'&&ground(k,dt)==='land'){fx('landK',k);if(k.st==='lunge'||k.st==='dash'){k.st='cool';k.t=.8}else if(k.st==='chase'){k.st='cool';k.t=.3}}
 const dx=s.x-k.x,dz=s.z-k.z,d=hypot(dx,dz),dy=abs(s.y-k.y),same=dy<1.3,los=sees(k,s);
 const slow=v=>kMove(d>.8?dx/d*v:0,d>.8?dz/d*v:0,dt);
 if(G.esc&&hypot(d,dy*2)>17)k.blood=0;
 if(G.over){kMove(0,0,dt);return}
 switch(k.st){
 case'stun':case'reload':kMove(0,0,dt);if(k.t<=0){if(k.st==='reload')k.ammo=5;k.st='chase'}return;
 case'cool':slow(same&&d>1.2&&(!k.l||walkSeg(k.x,k.z,k.l,s.x,s.z,s.l))?.9:0);if(k.t<=0){k.st='chase';k.rt=0}return;
 case'vault':{const u=clamp(1-k.t/1.7,0,1);k.x=k.from.x+(k.to.x-k.from.x)*u;k.z=k.from.z+(k.to.z-k.from.z)*u;k.vx=k.vz=0;if(k.t<=0){k.st='chase';k.rt=0}return}
 case'break':k.vx=k.vz=0;if(k.op.gone)k.st='chase';else if(k.t<=0){breakOp(k.op);k.blood=0;k.st='chase';k.rt=0}return;
 case'lunge':kMove(sin(k.lf)*6.6,cos(k.lf)*6.6,dt,30);k.lf+=clamp(angd(k.lf,atan2(dx,dz)),-3*dt,3*dt);
   if(d<1.3&&same&&los&&hitBy(cause())){k.st='cool';k.t=2.7;return}
   if(k.t<=0){k.st='cool';k.t=1.4;if(s.inv<=0){G.stat.dodge++;say('Miss!')}fx('miss',k)}return;
 case'wind':slow(2.6);k.f+=angd(k.f,atan2(dx,dz))*min(1,dt*8);if(k.t<=0){k.st='dash';k.t=2.6;k.lf=atan2(dx,dz);fx('dash',k)}return;
 case'dash':{if(los)k.lf+=clamp(angd(k.lf,atan2(dx,dz)),-1.05*dt,1.05*dt);const px=k.x,pz=k.z;k.vx=sin(k.lf)*11;k.vz=cos(k.lf)*11;k.x+=k.vx*dt;k.z+=k.vz*dt;k.f=k.lf;
   if(d<1.05&&same&&los&&hitBy('rus',2)){k.st='cool';k.t=2.8;return}
   if(!k.l&&k.y<.1&&wet(k.x,k.z)){k.st='stun';k.t=1.6;k.cd=9;k.vx=k.vz=0;G.stat.dodge++;say('Vattnet släckte Pannan');fx('fizz',k);return}
   const b=collide(k,.38);if(b&&b.op&&b.op.type==='pal'){breakOp(b.op);k.st='stun';k.t=1.2;k.cd=8;return}
   if(b&&hypot(k.x-px,k.z-pz)<11*dt*.55){k.st='stun';k.t=2.2;k.cd=8;G.stat.dodge++;say('Pannan körde in i väggen');fx('crash',k);return}
   if(k.t<=0){k.st='cool';k.t=1.3;k.cd=8;G.stat.dodge++}return}
 case'aim':slow(3);k.f+=angd(k.f,atan2(dx,dz))*min(1,dt*10);k.lost=los?max(0,k.lost-dt):k.lost+dt;
   if(k.lost>.6){k.st='chase';k.cd=.9;return}
   if(k.t<=0&&los){const V=21,tt=max(.05,d/V),a=ACC[L]*(.75+random()*.4),ax=dx+s.vx*tt*a,az=dz+s.vz*tt*a,h=atan2(ax,az)+(random()-.5)*SPREAD[L];
     G.shots.push({x:k.x,y:k.y+1.3,z:k.z,vx:sin(h)*V,vy:(s.y+1-k.y-1.3)/tt,vz:cos(h)*V,t:1.4});k.ammo--;k.cd=1.9;k.st='cool';k.t=.45;fx('throw',k)}return;
 case'pot':slow(3.4);k.f+=angd(k.f,atan2(dx,dz))*min(1,dt*10);if(k.t<=0){const tt=.3+.35*min(2,L);let x=s.x+s.vx*tt,z=s.z+s.vz*tt;const l=s.air?0:s.l;
     if(L){let b=5;for(const o of W.ops){if(o.gone||o.l!==l)continue;const e=hypot(o.x-s.x,o.z-s.z),f=(o.x-s.x)*s.vx+(o.z-s.z)*s.vz;if(e<b&&f>0){b=e;x=o.x;z=o.z}}}
     const H=W.half-.6;x=clamp(x,-H,H);z=clamp(z,-H,H);if(l&&!floorAt(x,z)){x=s.x;z=s.z}
     G.pots.push({fx:k.x,fy:k.y+1.8,fz:k.z,x,y:l*LH,z,l,t:0,d:.75});k.ammo--;k.cd=5.5;k.st='chase';fx('throw',k)}return}
 // --- chasing ---
 const ring=W.bell&&W.bell.ring>0&&!(d<3.2&&same&&los);if(ring!==!!k.deaf){k.deaf=ring;if(ring)k.mem={x:s.x,z:s.z,l:s.air?0:s.l};k.rt=0}
 if(k.air){kMove(k.vx,k.vz,dt);return}
 if(!ring&&s.inv<=.25&&same&&los&&d<2.35&&(s.st!=='vault'||d<1.9)&&(d<1.25||s.st==='vault'||ray2(k.x,k.z,s.x,s.z,0,k.l)>=1)){k.st='lunge';k.t=.42;k.lf=atan2(dx,dz);k.moon=false;fx('lunge',k);return}
 if(k.ammo<=0){k.st='reload';k.t=3.2;return}
 if(k.cd<=0&&s.inv<=0&&!ring){
  if(opt.k==='panna'&&dy<.3&&d>4.5&&d<24&&los&&!stairAt(k.x,k.z)&&ray2(k.x,k.z,s.x,s.z,.34,k.l,b=>!(b.op&&b.op.type==='pal'))>=1&&(!k.l||walkSeg(k.x,k.z,1,s.x,s.z,1))){k.st='wind';k.t=1.15;fx('steam',k);return}
  if(opt.k==='nit'&&d>3.2&&d<20&&los){k.st='aim';k.t=1;k.lost=0;fx('aim',k);return}
  if(opt.k==='tjar'&&d>2.8&&d<15&&dy<4){k.st='pot';k.t=.45;fx('aim',k);return}}
 k.rt-=dt;k.think-=dt;
 if(k.db){k.db.t-=dt;if(k.db.t<=0||(los&&d<4))k.db=null}
 if(k.think<=0){k.think=.8;if(!los&&!ring&&d>2.8&&d<9&&!k.db&&random()<TURN[L]&&k.path.length>5){const c=k.path[5];k.db={x:cx(c),z:cz(c),l:cl(c),t:1.5};k.moon=L>1&&random()<.6;k.rt=0}}
 if(!k.db)k.moon=false;
 if(k.rt<=0){k.rt=.12;let tx=s.x,tz=s.z,tl=s.air?0:s.l;
  if(ring){tx=k.mem.x;tz=k.mem.z;tl=k.mem.l}
  else if(L===0){const h=G.hist[max(0,G.hist.length-6)];if(h&&!los){tx=h.x;tz=h.z;tl=h.l}}
  else if(s.st==='vault'){tx=s.to.x;tz=s.to.z;if(tl&&!floorAt(tx,tz))tl=0}
  else if(d>3.5&&!s.air&&!stairAt(s.x,s.z)){const l=LEAD[L],x=s.x+s.vx*l,z=s.z+s.vz*l,u=ray2(s.x,s.z,x,z,.33,s.l)*.9;tx=s.x+s.vx*l*u;tz=s.z+s.vz*l*u;if(tl&&!floorAt(tx,tz)){tx=s.x;tz=s.z}}
  k.tg={x:tx,z:tz};field(tx,tz,tl,k.db)}
 k.path=route(k.x,k.z,k.l,30);
 let tx=k.tg.x,tz=k.tg.z,op=null;
 if(ring||!(same&&k.l===s.l&&!s.air&&walkSeg(k.x,k.z,k.l,s.x,s.z,s.l))){let last=null;
  for(const c of k.path){const o=W.opi[c];if(o&&closed(W.ops[o-1])){op=W.ops[o-1];break}if(last===null||walkSeg(k.x,k.z,k.l,cx(c),cz(c),cl(c)))last=c;else break}
  if(op){const sd=sign(nrm(op,k))||1,p=sideAt(op,sd,.85);if(op.l===k.l&&abs(nrm(op,k))<1.25&&abs(alg(op,k))<op.w/2+.1){k.moon=false;
     if(op.type==='win'){k.st='vault';k.t=1.7;k.from={x:k.x,z:k.z};k.to=sideAt(op,-sd,.95);k.f=atan2(k.to.x-k.x,k.to.z-k.z);fx('vaultK',op)}else{k.st='break';k.t=2.35;k.op=op;k.f=atan2(op.x-k.x,op.z-k.z);fx('breakK',op)}return}
   if(last===null||walkSeg(k.x,k.z,k.l,p.x,p.z,op.l)){tx=p.x;tz=p.z}else{tx=cx(last);tz=cz(last)}}
  else if(last!==null){tx=cx(last);tz=cz(last)}else if(ring){tx=k.x;tz=k.z}}
 else{tx=s.x;tz=s.z}
 const sp=K.spd+(k.blood>35?.6:k.blood>25?.4:k.blood>15?.2:0),l=hypot(tx-k.x,tz-k.z);
 kMove(l>.05?(tx-k.x)/l*sp:0,l>.05?(tz-k.z)/l*sp:0,dt)}

/* ---------- Quirks ---------- */
function quirks(dt){const s=G.s,k=G.k,b=W.bell,m=W.steam,t=W.train;
 if(b){if(b.ring>0)b.ring-=dt;b.t-=dt;if(b.t<=3&&!b.warn){b.warn=true;say('Klockan ringer snart')}if(b.t<=0){b.t=42;b.warn=false;b.ring=4.5;fx('bell',b);say('Klockan ringer, byt väg nu!')}}
 if(m){if(m.on>0)m.on-=dt;m.t-=dt;if(m.t<=0){m.t=30;m.on=10;fx('steam',{...m,y:0});say('Ånga från bastun, göm dig!')}}
 if(t){const B=t.box,E=W.half+t.hl+3;t.t-=dt;
  if(t.state==='off'&&t.t<=3){t.state='warn';fx('whistle',{x:t.x,y:0,z:-W.half});say('Tåget kommer!')}
  if(t.state==='warn'&&t.t<=0){t.state='go';B.z=-E;B.on=true}
  if(t.state==='go'){B.z+=t.v*dt;for(const e of[s,k]){if(e.y>1.5||e.st==='down')continue;const ahead=e.z-(B.z+t.hl);if(abs(e.x-t.x)<1.2&&ahead>-1.2&&ahead<.35){const sd=sign(e.x-t.x)||1;e.x=t.x+sd*1.7;fx('crash',e);
     if(e===k){if(k.st!=='stun'){stun(3.2);say('Tåget tog jägaren!')}}else if(s.st!=='vault'){s.st='drop';s.t=.7;s.vx=s.vz=0;say('Akta tåget!')}}}
   if(B.z>E){B.on=false;t.state='off';t.t=30;t.z=0}}}}

function goals(){const s=G.s;if(!G.esc||G.over)return;
 for(const i of G.items)if(!i.got&&hypot(i.x-s.x,i.z-s.z)<1&&abs(i.y-s.y)<1){i.got=true;G.got++;G.k.blood=0;fx('item',i);say(G.got<NEED?'Bloss '+G.got+' av '+NEED:'Alla bloss tända, portarna är öppna!',2.4);if(G.got===NEED)fx('gate')}
 const q=G.kit;if(q&&!q.got&&s.hp<2&&hypot(q.x-s.x,q.z-s.z)<1&&abs(q.y-s.y)<1){q.got=true;s.hp=2;fx('heal',q);say('Omplåstrad')}
 if(G.got>=NEED)for(const g of W.gates)if(hypot(g.x-s.x,g.z-s.z)<1.5&&s.y<.5){G.over=true;G.won=true;G.stat.best=max(G.stat.best,G.t-G.stat.since);s.inv=9;fx('win');later(finish,1200);break}}

function step(dt,inp){if(!G.over)G.t+=dt;quirks(dt);stepSurvivor(dt,inp);stepKiller(dt);const s=G.s;
 if(!G.over){G.ht=(G.ht||0)-dt;if(G.ht<=0){G.ht=.1;G.hist.push({x:s.x,z:s.z,l:s.air?0:s.l});if(G.hist.length>30)G.hist.shift()}}
 for(const o of W.ops){if(o.block>0)o.block-=dt;if(o.fall)o.fall=min(1,o.fall+dt*5);
  if(o.gone){o.back-=dt;if(o.back<=0&&hypot(o.x-s.x,o.z-s.z)>3&&hypot(o.x-G.k.x,o.z-G.k.z)>2){o.gone=false;o.down=false;o.fall=0;o.used=0}}}
 for(const p of G.shots){const n=ray3(p.x,p.y,p.z,p.x+p.vx*dt,p.y+p.vy*dt,p.z+p.vz*dt,.06);p.x+=p.vx*dt*n;p.y+=p.vy*dt*n;p.z+=p.vz*dt*n;p.t-=dt;
  if(hypot(p.x-s.x,p.z-s.z)<.55&&abs(p.y-s.y-1)<1.1&&hitBy('nit')){p.t=0;G.k.cd=3;G.k.st='cool';G.k.t=1.6;p.hit=true}
  if(n<1||p.y<0)p.t=0;if(p.t<=0&&!p.hit){if(s.inv<=0)G.stat.dodge++;fx('clink',p)}}
 G.shots=G.shots.filter(p=>p.t>0);
 for(const p of G.pots){p.t+=dt;if(p.t>=p.d){G.tar.push({x:p.x,y:p.y,z:p.z,l:p.l,r:2.5,t:8});fx('splash',p)}}
 G.pots=G.pots.filter(p=>p.t<p.d);for(const p of G.tar)p.t-=dt;G.tar=G.tar.filter(p=>p.t>0);goals()}
