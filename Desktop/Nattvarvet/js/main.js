'use strict';
/* Input, menus, HUD, records and the main loop. */
const store={get(k,d){try{return JSON.parse(localStorage.getItem('nattvarvet.'+k))??d}catch{return d}},set(k,v){try{localStorage.setItem('nattvarvet.'+k,JSON.stringify(v))}catch{}}};
opt=Object.assign({k:'vakt',m:'skola',d:'1',s:'1',goal:'esc',path:false,hold:true,vol:70,mus:55,sens:100,gfx:'high'},store.get('opt',{}));
if(!KILLERS[opt.k])opt.k='vakt';if(!MAPS[opt.m]&&!TILES[opt.m])opt.m='skola';if(!LEVELS.some(l=>l[0]===String(opt.d)))opt.d='1';
const save=()=>store.set('opt',opt),isTouch=matchMedia('(pointer:coarse)').matches;
let mode='menu',last=performance.now(),acc=0,sayT=0,timers=[];
const later=(f,ms)=>{timers.push({f,t:ms/1000})};
const place=()=>MAPS[opt.m]||TILES[opt.m];

/* ---------- Input ---------- */
const keys={},joy={x:0,y:0,on:false};let act=false;
function input(){const x=(keys.KeyD||keys.ArrowRight?1:0)-(keys.KeyA||keys.ArrowLeft?1:0)+joy.x,y=(keys.KeyS||keys.ArrowDown?1:0)-(keys.KeyW||keys.ArrowUp?1:0)+joy.y,a=topV?0:yaw,sh=!!(keys.ShiftLeft||keys.ShiftRight);
 const r={x:x*cos(a)+y*sin(a),z:-x*sin(a)+y*cos(a),run:joy.on||(opt.hold?sh:!sh),act};act=false;return r}
addEventListener('keydown',e=>{if(e.code==='Escape'&&mode==='pause'&&!e.repeat){resume();return}if(mode!=='play')return;
 if(['Space','ArrowUp','ArrowDown','ArrowLeft','ArrowRight'].includes(e.code))e.preventDefault();if(e.repeat)return;keys[e.code]=true;
 if(e.code==='Space')act=true;if(e.code==='KeyV')topV=!topV;if(e.code==='KeyH'){opt.path=!opt.path;save()}if(e.code==='KeyR')start();if(e.code==='Escape'||e.code==='KeyP')pause()});
addEventListener('keyup',e=>keys[e.code]=false);
const release=()=>{for(const k in keys)keys[k]=false;joy.x=joy.y=0;joy.on=false;act=false};
addEventListener('blur',()=>{release();pause()});document.addEventListener('visibilitychange',()=>{if(document.hidden)pause()});
const cv=$('c');let drag=false,locked=false;
const lock=()=>{if(isTouch)return;try{cv.requestPointerLock()?.catch?.(()=>{})}catch{}},unlock=()=>{try{if(document.pointerLockElement)document.exitPointerLock()}catch{}};
document.addEventListener('pointerlockchange',()=>{const was=locked;locked=document.pointerLockElement===cv;if(was&&!locked&&mode==='play')pause()});
const look=(dx,dy)=>{const q=opt.sens/100;yaw-=dx*.0026*q;pitch=clamp(pitch+dy*.0022*q,-.45,1.15)};
document.addEventListener('mousemove',e=>{if(mode==='play'&&!isTouch&&(locked||drag))look(clamp(e.movementX,-250,250),clamp(e.movementY,-250,250))});
cv.addEventListener('mousedown',()=>{if(mode==='play'){drag=true;if(!locked)lock()}});addEventListener('mouseup',()=>drag=false);
const tid={j:null,l:null};let jx,jy,lx,ly;
cv.addEventListener('pointerdown',e=>{if(e.pointerType==='mouse'||mode!=='play')return;if(e.clientX<innerWidth*.5&&tid.j===null){tid.j=e.pointerId;jx=e.clientX;jy=e.clientY;$('stick').hidden=false;$('stick').style.left=jx+'px';$('stick').style.top=jy+'px';$('stick').firstElementChild.style.transform=''}else if(tid.l===null){tid.l=e.pointerId;lx=e.clientX;ly=e.clientY}});
addEventListener('pointermove',e=>{if(e.pointerId===tid.j){let x=(e.clientX-jx)/50,y=(e.clientY-jy)/50;const m=max(1,hypot(x,y));joy.x=x/m;joy.y=y/m;joy.on=true;$('stick').firstElementChild.style.transform=`translate(${joy.x*40}px,${joy.y*40}px)`}else if(e.pointerId===tid.l){look((e.clientX-lx)*2.2,(e.clientY-ly)*2);lx=e.clientX;ly=e.clientY}});
const tup=e=>{if(e.pointerId===tid.j){tid.j=null;joy.x=joy.y=0;joy.on=false;$('stick').hidden=true}if(e.pointerId===tid.l)tid.l=null};addEventListener('pointerup',tup);addEventListener('pointercancel',tup);
$('ta').addEventListener('pointerdown',e=>{e.preventDefault();act=true});$('tp').onclick=()=>pause();

/* ---------- Screens ---------- */
const fmt=t=>floor(t/60)+':'+String(floor(t%60)).padStart(2,'0');
function say(t,d=1.8){const e=$('say');e.textContent=t;e.style.opacity=1;sayT=d}
const recKey=()=>[isEsc()?'esc':'rec',opt.m,opt.k,opt.d,opt.s].join('.');
function show(m){mode=m;$('menu').hidden=m!=='menu';$('hud').hidden=m==='menu'||m==='end';$('pause').hidden=m!=='pause';$('end').hidden=m!=='end';$('touch').hidden=!isTouch}
function fresh(){timers=[];newGame();buildScene()}
function start(){audio();document.activeElement?.blur?.();fresh();if(AC)ambience(W.theme);yaw=0;pitch=.2;acc=0;tension=.2;release();sayT=0;show('play');pips();
 say(G.esc?'Tänd fem bloss och ta dig ut genom porten':'Håll dig undan så länge du kan',2.6);if(!locked)lock()}
function pause(){if(mode!=='play'||G.over)return;show('pause');unlock();$('resume').focus()}
function resume(){audio();document.activeElement?.blur?.();release();show('play');lock()}
function toMenu(){unlock();fresh();if(AC)ambience(W.theme);show('menu');menu()}
function finish(){if(mode!=='play')return;const t=G.t,s=G.stat,k=recKey(),old=store.get(k,0),n=s.fast+s.med+s.slow,win=G.won,better=G.esc?win&&(!old||t<old):t>old;if(better)store.set(k,t);
 $('etitle').textContent=win?'Du kom undan!':'Du blev fälld';$('etime').textContent=fmt(t);
 const who=KILLERS[opt.k].n+', '+place().n;$('erec').textContent=G.esc?win?(better?old?'Snabbaste flykten, förra var '+fmt(old):'Första flykten':'Din snabbaste flykt är '+fmt(old))+'. '+who+'.':'Du tände '+G.got+' av '+NEED+' bloss. '+who+'.':(!old?'Första tiden':better?'Nytt rekord, förra var '+fmt(old):'Ditt rekord är '+fmt(old))+'. '+who+'.';
 $('efacts').innerHTML=[[fmt(s.best),'längsta tid utan träff'],[n?s.fast+' av '+n:'0','snabba hopp'],[s.stun,'gånger omtumlad jägare'],[s.drop,'fällda pallar'],[s.early,'fällda för tidigt'],[s.dodge,'undvikna attacker']].map(([a,b])=>`<div><b>${a}</b>${b}</div>`).join('');
 $('ehitbox').hidden=!s.hits.length;$('ehits').innerHTML=s.hits.map(h=>`<li>${fmt(h.t)} ${WHY[h.why][1]}</li>`).join('');
 let tip='';if(s.hits.length){const l=s.hits[s.hits.length-1];tip=WHY[l.why][2];if(l.why==='loop'&&s.early>1)tip='Du fällde '+s.early+' pallar med över sex meters lucka. Vänta tills jägaren är nära, då räcker pallarna längre.';else if(l.why==='loop'&&n>3&&s.fast/n<.5)tip='Under hälften av dina hopp var snabba. Ta ett steg ut från väggen så att du kommer rakt mot fönstret i full fart.'}
 const next=LEVELS[+opt.d+1];$('etip').textContent=win?(s.hits.length?'Nästa gång: '+tip:'Felfritt, inte en enda träff.'+(next?' Prova '+next[1]+'.':'')):'Öva på: '+tip;show('end');unlock();$('again').focus()}
const btn=(id,v,n,on)=>`<button type="button" id="${id}-${v}" data-v="${v}" aria-pressed="${on}">${n}</button>`;
function group(id,list,key,then){$(id).innerHTML=list.map(([v,n])=>btn(id,v,n,String(opt[key])===v)).join('');$(id).onclick=e=>{const b=e.target.closest('button');if(!b)return;audio();if(AC)fx('ui');opt[key]=b.dataset.v;save();then?.()}}
// little floor plan of the chosen map
function plan(){const c=$('plan'),r=min(2,devicePixelRatio||1),s=150;c.width=c.height=s*r;const g=c.getContext('2d'),k=s*r/(2*W.half+1),X=v=>(v+W.half+.5)*k,box=(b,f)=>{g.fillStyle=f;g.fillRect(X(b.x-b.hx),X(b.z-b.hz),max(1.5,b.hx*2*k),max(1.5,b.hz*2*k))};
 g.fillStyle='#17393a';g.fillRect(0,0,c.width,c.height);for(const w of W.water)box({x:(w[0]+w[2])/2,z:(w[1]+w[3])/2,hx:(w[2]-w[0])/2,hz:(w[3]-w[1])/2},'#2b7f8c');for(const w of W.dry)box({x:(w[0]+w[2])/2,z:(w[1]+w[3])/2,hx:(w[2]-w[0])/2,hz:(w[3]-w[1])/2},'#17393a');
 for(const f of W.floors)box(f,'#35605e');if(W.train)box({x:W.train.x,z:0,hx:.8,hz:W.half},'#0d2526');for(const b of W.boxes)if(b.on&&b.lv&1&&!['op','train','stairend','stairside'].includes(b.kind))box(b,b.kind==='low'?'#8fa59c':'#f1eadb');for(const q of W.stairs)box(q,'#e85a3e');for(const o of W.ops)if(!o.l)box({x:o.x,z:o.z,hx:o.ax==='x'?.45:o.w/2,hz:o.ax==='x'?o.w/2:.45},o.type==='win'?'#7fd0dd':'#f2c14e')}
function menu(){const keep=document.activeElement?.id,re=()=>{fresh();if(AC)ambience(W.theme);menu()},M=MAPS[opt.m];
 group('pm',Object.entries(MAPS).map(([a,b])=>[a,b.n]),'m',re);group('pt',Object.entries(TILES).map(([a,b])=>[a,b.n]),'m',re);group('pk',Object.entries(KILLERS).map(([a,b])=>[a,b.n]),'k',re);
 group('pg',[['esc','Flykt'],['end','Uthållighet']],'goal',re);group('pd',LEVELS,'d',menu);group('ps',[['0.7','70 %'],['0.85','85 %'],['1','Fullt']],'s',menu);group('pq',[['high','Hög'],['low','Låg']],'gfx',()=>{size();menu()});
 const r=store.get(recKey(),0);$('aboutK').textContent=KILLERS[opt.k].about;$('aboutM').textContent=place().about;$('quirk').textContent=M?M.quirk:'';$('goals').hidden=!M;$('aboutG').textContent=isEsc()?'Tänd fem bloss och hitta ut. Brutna pallar är borta för gott, men det finns en förbandslåda.':'Överlev så länge du kan. Brutna pallar kommer tillbaka efter en stund.';
 $('best').textContent=r?(isEsc()?'Snabbaste flykt: ':'Rekord: ')+fmt(r):isEsc()?'Ingen flykt än':'Inget rekord än';
 $('ph').innerHTML=btn('ph','path','Visa jägarens väg',opt.path)+btn('ph','hold','Spring utan Shift',!opt.hold);$('ph').onclick=e=>{const b=e.target.closest('button');if(!b)return;opt[b.dataset.v]=!opt[b.dataset.v];save();menu()};
 for(const k of['vol','mus','sens'])$('r-'+k).value=opt[k];if(isTouch)$('keys').textContent='Dra till vänster för att springa och till höger för att titta. Knappen hoppar eller fäller pallen.';plan();if(keep)$(keep)?.focus({preventScroll:true})}
for(const k of['vol','mus','sens'])$('r-'+k).oninput=e=>{opt[k]=+e.target.value;save();if(k!=='sens'){audio();volumes()}};
$('start').onclick=start;$('again').onclick=start;$('resume').onclick=resume;$('restart').onclick=start;$('quit').onclick=$('tomenu').onclick=toMenu;

/* ---------- HUD ---------- */
const KST={stun:'Omtumlad',cool:'Återhämtar sig',vault:'Klättrar',break:'Bryter pallen',wind:'Bygger tryck!',dash:'Rusar!',aim:'Siktar!',pot:'Kastar tjära!',reload:'Laddar om'};
function pips(){$('pips').hidden=!G.esc;$('pips').innerHTML=G.items.map(()=>'<i></i>').join('')}
const mv=new THREE.Vector3();
function marker(){const e=$('mark'),s=G.s;let b=null,bd=1e9;if(G.esc&&!G.over){for(const p of G.got<NEED?G.items.filter(i=>!i.got):W.gates){const d=hypot(p.x-s.x,p.z-s.z)+abs((p.y||0)-s.y)*2;if(d<bd){bd=d;b=p}}}e.hidden=!b;if(!b)return;
 mv.set(b.x,(b.y||0)+1.5,b.z).applyMatrix4(cam.matrixWorldInverse);const back=mv.z>-.1;let x=mv.x,y=mv.y;if(!back){mv.applyMatrix4(cam.projectionMatrix);x=mv.x;y=mv.y}else{const l=hypot(x,y)||1;x=x/l*2;y=-.9}
 x=clamp(x,-.9,.9);y=clamp(y,-.62,.7);e.style.transform=`translate(-50%,-50%) translate(${(x+1)/2*innerWidth}px,${(1-y)/2*innerHeight}px)`;const up=(b.y||0)-s.y;e.lastElementChild.textContent=hypot(b.x-s.x,b.z-s.z).toFixed(0)+' m'+(up>1.5?', uppe':up<-1.5?', nere':'');e.classList.toggle('ut',G.got>=NEED)}
function hud(dt){const s=G.s,k=G.k;$('clock').textContent=fmt(G.t);[...$('hp').children].forEach((e,i)=>e.className=i<s.hp?'':'off');[...$('pips').children].forEach((e,i)=>e.className=i<G.got?'on':'');
 $('state').textContent=s.hp<=0?'Fälld':s.tar>0?'I tjära':s.wet?'Vadar':s.hp<2?'Skadad':'Oskadd';const d=hypot(k.x-s.x,k.z-s.z),dy=k.y-s.y;$('dist').textContent=d.toFixed(0)+' m'+(dy>1.5?' ovanför':dy<-1.5?' under':'');
 const lv=k.blood>35?3:k.blood>25?2:k.blood>15?1:0;$('kstate').textContent=k.deaf?'Har tappat bort dig':KST[k.st]||(lv?'Uppeldad '+lv:'Jagar');
 $('hurt').style.opacity=G.won?0:s.inv>0?s.inv/1.8*.85:s.hp<2?.2:0;$('slash').className=s.inv>1.45&&!G.won?'on':'';
 const o=s.st==='run'&&!G.over?near(s):null,h=o?(o.block>0?'Spärrat '+ceil(o.block)+' s':(isTouch?'':'<b>Mellanslag</b> ')+(o.type==='pal'&&!o.down?'fäll pallen':o.type==='win'?'hoppa, '+(3-o.used)+' kvar':'hoppa över')):'';if($('hint').dataset.h!==h){$('hint').dataset.h=h;$('hint').innerHTML=h}
 if(sayT>0){sayT-=dt;if(sayT<=0)$('say').style.opacity=0}marker()}
function frame(now){requestAnimationFrame(frame);const dt=min(.05,max(0,(now-last)/1000));last=now;
 if(mode==='play'){acc+=dt*opt.s;while(acc>=1/60&&mode==='play'){step(1/60,input());acc-=1/60}for(const t of[...timers]){t.t-=dt;if(t.t<=0){timers.splice(timers.indexOf(t),1);t.f()}}if(mode==='play')hud(dt)}
 soundFrame(dt,mode);draw(mode==='play'||mode==='menu'?dt:0,now/1000,mode)}
size();fresh();menu();show('menu');$('load').hidden=true;requestAnimationFrame(frame);
document.fonts?.ready.then(()=>{if(mode==='menu')fresh()});
