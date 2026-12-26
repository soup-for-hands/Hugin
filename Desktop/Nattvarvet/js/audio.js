'use strict';
/* All sound is synthesised here: positional effects, footsteps, ambience and an adaptive chase score. */
let AC=null,NB,bus={},amb=[],tension=0,beatT=0,mStep=0,mNext=0,birdT=3,sPh=0,kPh=0;
function audio(){if(AC){AC.resume?.();return}try{
 AC=new(window.AudioContext||window.webkitAudioContext)();NB=AC.createBuffer(1,AC.sampleRate*2,AC.sampleRate);const a=NB.getChannelData(0);for(let i=0;i<a.length;i++)a[i]=random()*2-1;
 const comp=AC.createDynamicsCompressor();comp.threshold.value=-16;comp.ratio.value=5;comp.connect(AC.destination);
 const mk=(to,v=1)=>{const g=AC.createGain();g.gain.value=v;g.connect(to);return g};bus.master=mk(comp);bus.sfx=mk(bus.master);bus.amb=mk(bus.master);bus.mus=mk(bus.master);
 const L=floor(AC.sampleRate*1.7),ir=AC.createBuffer(2,L,AC.sampleRate);for(let c=0;c<2;c++){const d=ir.getChannelData(c);for(let i=0;i<L;i++)d[i]=(random()*2-1)*(1-i/L)**3.2}
 const cv=AC.createConvolver();cv.buffer=ir;cv.connect(mk(bus.master,.32));bus.rev=mk(cv);volumes()}catch(e){AC=null}}
function volumes(){if(!AC)return;const t=AC.currentTime;bus.sfx.gain.setTargetAtTime(opt.vol/70,t,.05);bus.amb.gain.setTargetAtTime(opt.vol/70*.8,t,.05);bus.mus.gain.setTargetAtTime(opt.mus/70*.7,t,.05)}
// output node for a sound at a place in the world
function at(p,range=26){const g=AC.createGain();let v=1;if(p&&G){const c=G.s,dx=p.x-c.x,dz=p.z-c.z,d=hypot(dx,dz,((p.y||0)-c.y)*1.4);v=clamp(1-d/range,0,1)**1.5;if(AC.createStereoPanner){const q=AC.createStereoPanner(),y=topV?0:yaw;q.pan.value=d<.5?0:clamp((dx*cos(y)-dz*sin(y))/max(3,d),-1,1)*.85;g.connect(q);q.connect(bus.sfx);q.connect(bus.rev)}else g.connect(bus.sfx)}else{g.connect(bus.sfx);g.connect(bus.rev)}g.gain.value=v;g.v=v;return g}
function env(g,t,v,a,d){g.gain.setValueAtTime(.0001,t);g.gain.linearRampToValueAtTime(v,t+a);g.gain.exponentialRampToValueAtTime(.0001,t+a+d)}
function tone(out,f1,f2,d,v,type='sine',dl=0,a=.004){if(out.v<.01)return;const t=AC.currentTime+dl,o=AC.createOscillator(),g=AC.createGain();o.type=type;o.frequency.setValueAtTime(f1,t);o.frequency.exponentialRampToValueAtTime(max(18,f2),t+d);env(g,t,v,a,d);o.connect(g).connect(out);o.start(t);o.stop(t+a+d+.05)}
function hiss(out,f1,f2,q,d,v,type='bandpass',dl=0,a=.004){if(out.v<.01)return;const t=AC.currentTime+dl,s=AC.createBufferSource(),f=AC.createBiquadFilter(),g=AC.createGain();s.buffer=NB;s.loop=true;f.type=type;f.Q.value=q;f.frequency.setValueAtTime(f1,t);f.frequency.exponentialRampToValueAtTime(max(30,f2),t+d);env(g,t,v,a,d);s.connect(f).connect(g).connect(out);s.start(t,random());s.stop(t+a+d+.05)}
const SND={
 hit(p,o){hiss(o,2600,300,.8,.22,.8);tone(o,170,45,.4,.8,'triangle');tone(o,520,210,.28,.16,'sawtooth',.03);shake=.3},
 down(p,o){tone(o,110,32,1.3,.7,'triangle',.1);hiss(o,300,80,1,.5,.6,'lowpass',.25)},
 wood(p,o){for(const[f,d]of[[340,0],[520,.02],[230,.05]])tone(o,f*(.95+random()*.1),f*.6,.12,.4,'triangle',d);hiss(o,1500,260,.7,.25,.9);tone(o,95,50,.25,.7);shake=max(shake,.12);if(p)puff(p.x,p.y+.5,p.z,'#d9b06a',12)},
 breakK(p,o){for(let i=0;i<4;i++){hiss(o,900,300,1,.12,.6,'bandpass',.35+i*.48);tone(o,210-i*15,90,.12,.5,'triangle',.35+i*.48)}},
 smash(p,o){hiss(o,2400,200,.6,.5,1);for(let i=0;i<7;i++)tone(o,250+random()*500,120,.09,.3,'triangle',random()*.3);tone(o,80,35,.35,.8);puff(p.x,p.y+.7,p.z,'#d9b06a',30,6)},
 stun(p,o){tone(o,880,660,.5,.18,'sine');tone(o,1130,840,.45,.12,'sine',.05);tone(o,150,70,.6,.5,'sawtooth',.02);puff(p.x,p.y+2,p.z,'#fff0b0',12)},
 vault(p,o){hiss(o,700,250,1,.14,.55);tone(o,170,85,.12,.5,'triangle');hiss(o,1800,700,.7,.16,.2,'bandpass',.08)},
 vaultK(p,o){tone(o,110,55,.25,.7,'triangle');hiss(o,420,160,1,.35,.6);tone(o,95,45,.25,.6,'triangle',.9)},
 land(p,o){tone(o,120,48,.16,.7,'triangle');hiss(o,500,150,.8,.16,.6);cloud(p.x,p.y+.15,p.z,'#b8b0a0',.9,.4,.3)},
 landK(p,o){tone(o,85,34,.32,.95,'triangle');hiss(o,350,90,.8,.28,.8);shake=max(shake,.12*o.v);cloud(p.x,p.y+.2,p.z,'#b8b0a0',1.4,.5,.4)},
 lunge(p,o){hiss(o,500,1600,1.2,.3,.45);tone(o,140,95,.35,.3,'sawtooth')},miss(p,o){hiss(o,1700,500,1,.24,.4)},
 steam(p,o){hiss(o,3000,7000,.5,1.1,.55,'highpass',0,.3);tone(o,130,430,1.1,.22,'sawtooth',0,.4)},fizz(p,o){hiss(o,6000,1500,.5,1.4,.7,'highpass');cloudBurst(p)},
 dash(p,o){hiss(o,300,900,.6,1.6,.9,'bandpass',0,.05);tone(o,440,310,1.2,.2,'sawtooth');tone(o,65,95,1.6,.5,'square')},
 crash(p,o){tone(o,75,28,.5,1,'triangle');hiss(o,1300,120,.5,.45,1);for(const f of[523,787,1090])tone(o,f,f*.97,.7,.08,'sine');shake=max(shake,.25*o.v)},
 aim(p,o){tone(o,290,640,.7,.16,'triangle',0,.1);tone(o,435,960,.7,.08,'sine',0,.1)},throw(p,o){hiss(o,900,2600,1,.18,.6);tone(o,260,120,.12,.3,'triangle')},
 clink(p,o){for(const f of[1870,2690,3310])tone(o,f,f*.98,.22,.12,'sine');puff(p.x,max(.1,p.y),p.z,'#ffb070',6,3)},
 splash(p,o){tone(o,190,60,.3,.6);hiss(o,700,160,1.2,.5,.8,'lowpass');puff(p.x,p.y+.2,p.z,'#0d0b0c',18,4)},
 bell(p,o){for(let i=0;i<9;i++)for(const[f,v]of[[784,.24],[1570,.12],[2110,.07],[2790,.04]])tone(o,f,f*.995,.8,v,'sine',i*.48)},
 whistle(p,o){for(const[d,l]of[[0,.5],[.7,1.3]])for(const f of[392,494,587])tone(o,f*.96,f,l,.13,'sawtooth',d,.06);hiss(o,2600,2200,.6,1.6,.2,'bandpass')},
 item(p,o){[523,659,880].forEach((f,i)=>tone(o,f,f,.45,.2,'triangle',i*.08));hiss(o,2000,5000,.6,.7,.3,'highpass');puff(p.x,p.y+.8,p.z,'#ff8a5a',18,4)},
 heal(p,o){[392,494,587,784].forEach((f,i)=>tone(o,f,f,.6,.14,'sine',i*.09))},gate(p,o){tone(o,60,48,1.6,.6,'sawtooth',0,.2);hiss(o,300,200,1,1.6,.5,'bandpass',0,.2);[587,740,880].forEach((f,i)=>tone(o,f,f,1.2,.13,'triangle',.4+i*.12))},
 win(p,o){[392,494,587,784,988,1175].forEach((f,i)=>{tone(o,f,f,1.4,.15,'triangle',i*.11);tone(o,f/2,f/2,1.4,.12,'sine',i*.11)})},nope(p,o){tone(o,170,150,.14,.3,'square');tone(o,130,115,.18,.3,'square',.12)},ui(p,o){tone(o,620,780,.06,.12,'triangle')}
};
function cloudBurst(p){for(let i=0;i<14;i++)cloud(p.x+(random()-.5),p.y+.5+random(),p.z+(random()-.5),'#eef4f2',1,.6,2)}
const GLOBAL=['bell','gate','win','item','heal','hit','down','nope','ui'];
function fx(n,p){const f=SND[n];if(!f)return;if(AC){f(p,at(GLOBAL.includes(n)?null:p,n==='whistle'?70:n==='dash'||n==='steam'?34:26))}else if(['wood','smash','stun','land','landK','clink','splash','item','fizz'].includes(n)){/* visuals still play without audio */
  if(n==='wood'&&p)puff(p.x,p.y+.5,p.z,'#d9b06a',12);if(n==='smash')puff(p.x,p.y+.7,p.z,'#d9b06a',30,6);if(n==='item')puff(p.x,p.y+.8,p.z,'#ff8a5a',18,4)}}
function surface(e){if(wet(e.x,e.z)&&!e.l&&e.y<.1)return'vatten';if(e.y>.1)return'tra';for(const p of W.patch)if(abs(e.x-p[1])<p[3]&&abs(e.z-p[2])<p[4])return p[0]==='asfalt'?'sten':'tra';if(W.dry.some(r=>e.x>r[0]&&e.x<r[2]&&e.z>r[1]&&e.z<r[3])||W.roofs.some(r=>abs(e.x-r.x)<r.hx-.5&&abs(e.z-r.z)<r.hz-.5))return'tra';return THEMES[W.theme].step}
function stepSound(e,heavy){const o=at(heavy?e:null,17),v=(heavy?.75:.2)*(.85+random()*.3),r=.9+random()*.2;({
 sten(){hiss(o,900*r,300,1,.07,v);tone(o,(heavy?80:140)*r,50,.07,v*.8,'triangle')},gras(){hiss(o,2300*r,900,.7,.11,v*.8);tone(o,(heavy?70:110)*r,45,.07,v*.6)},sand(){hiss(o,1500*r,600,.6,.12,v*.9);tone(o,(heavy?65:100)*r,42,.07,v*.6)},
 tra(){tone(o,(heavy?120:210)*r,(heavy?60:110),.09,v*1.1,'triangle');hiss(o,600*r,250,1.4,.06,v*.7)},vatten(){hiss(o,900*r,2400,.7,.2,v*1.1);tone(o,300*r,620,.09,v*.25)}})[surface(e)]()}

/* ---------- Ambience ---------- */
function ambience(id){if(!AC)return;for(const n of amb){try{n.stop()}catch{}}amb=[];const loop=(type,f,q,v,rate,depth)=>{const s=AC.createBufferSource(),b=AC.createBiquadFilter(),g=AC.createGain(),l=AC.createOscillator(),lg=AC.createGain();s.buffer=NB;s.loop=true;b.type=type;b.frequency.value=f;b.Q.value=q;g.gain.value=v;l.frequency.value=rate;lg.gain.value=v*depth;l.connect(lg).connect(g.gain);s.connect(b).connect(g).connect(bus.amb);s.start(0,random());l.start();amb.push(s,l)};
 ({varv(){loop('lowpass',240,.4,.13,.09,.5);loop('highpass',5200,.3,.018,.21,.3)},skola(){loop('bandpass',420,.5,.11,.11,.7);loop('highpass',4200,.4,.012,.17,.8)},bad(){loop('lowpass',420,.6,.13,.16,.75);loop('bandpass',1300,.7,.03,.23,.9)},guld(){loop('bandpass',300,.8,.12,.07,.8);loop('highpass',6500,.5,.008,.4,.7)}})[id]()}
function critters(dt,id){birdT-=dt;if(birdT>0)return;const g=AC.createGain();g.gain.value=1;g.v=1;const p=AC.createStereoPanner?AC.createStereoPanner():null;if(p){p.pan.value=random()*1.6-.8;g.connect(p);p.connect(bus.amb);p.connect(bus.rev)}else g.connect(bus.amb);
 if(id==='varv'){tone(g,58,56,2.8,.12,'sawtooth',0,.5);birdT=12+random()*14}
 if(id==='skola'){for(const[d,l]of[[0,.35],[.6,.22],[.9,.7]])tone(g,370,350,l,.05,'sine',d,.06);birdT=9+random()*12}
 if(id==='bad'){for(let i=0;i<3+random()*3;i++)tone(g,1150,740,.22,.035,'triangle',i*.3,.03);birdT=7+random()*10}
 if(id==='guld'){for(let i=0;i<14;i++)tone(g,4300,4250,.025,.03,'sine',i*.055);birdT=1.2+random()*2.4}}

/* ---------- Adaptive score: sixteen-step loop, layers follow the hunter ---------- */
const KEY={varv:146.83,skola:164.81,bad:138.59,guld:130.81};
const BASS=[0,0,12,0, 0,3,0,12, 0,0,10,0, 1,0,12,7],LEADN=[24,-1,-1,27,-1,-1,25,-1,24,-1,31,-1,30,-1,27,-1],ROOT=[0,0,-4,-2,0,0,3,1];
function mus(f,d,v,type,t,cut,a=.005){const o=AC.createOscillator(),o2=AC.createOscillator(),b=AC.createBiquadFilter(),g=AC.createGain();o.type=o2.type=type;o.frequency.value=f;o2.frequency.value=f*1.007;b.type='lowpass';b.frequency.setValueAtTime(cut,t);b.frequency.exponentialRampToValueAtTime(max(80,cut*.3),t+d);env(g,t,v,a,d);o.connect(b);o2.connect(b);b.connect(g);g.connect(bus.mus);o.start(t);o2.start(t);o.stop(t+a+d+.05);o2.stop(t+a+d+.05)}
function drum(t,k,v){const g=AC.createGain();g.connect(bus.mus);if(k==='k'){const o=AC.createOscillator();o.frequency.setValueAtTime(125,t);o.frequency.exponentialRampToValueAtTime(38,t+.16);env(g,t,v,.002,.22);o.connect(g);o.start(t);o.stop(t+.3)}else{const s=AC.createBufferSource(),f=AC.createBiquadFilter();s.buffer=NB;f.type=k==='h'?'highpass':'bandpass';f.frequency.value=k==='h'?7500:1700;f.Q.value=.8;env(g,t,v,.001,k==='h'?.045:.16);s.connect(f).connect(g);s.start(t,random());s.stop(t+.3)}}
function music(level,id){const now=AC.currentTime;if(mNext<now-.3)mNext=now+.05;while(mNext<now+.14){const q=60/(id==='guld'?132:id==='bad'?118:124)/4,i=mStep%16,bar=floor(mStep/16)%8,rt=KEY[id]/4*2**(ROOT[bar]/12),t=mNext,L=level;
  if(i===0){mus(rt,q*15,.09+.05*L,'sawtooth',t,260+L*500,.3);mus(rt*1.5,q*15,.035,'sawtooth',t,300,.5)}
  if(L>.22&&(i%2===0||L>.7)){const n=BASS[i];mus(rt*2**(n/12),q*1.5,.13*min(1,L*1.6),'square',t,280+L*900)}
  if(L>.35){if(i===0||i===6||i===10||(L>.8&&i===14))drum(t,'k',.55*L);if(i===4||i===12)drum(t,'s',.26*L);if(L>.5)drum(t,'h',(i%4===2?.13:.055)*L)}
  if(L>.62&&LEADN[i]>=0&&(bar%2||L>.85))mus(rt*2**(LEADN[i]/12),q*2.2,.05*L,id==='guld'?'triangle':'sawtooth',t,1700+L*1500,.01);
  if(L>.86&&i%2===0)mus(rt*2**((36+(i%4?1:0))/12),q*1.1,.022,'sawtooth',t,3800,.01);
  mNext+=q;mStep++}}
function soundFrame(dt,mode){if(!AC||!W)return;critters(dt,W.theme);if(mode==='menu'){tension+=(.12-tension)*dt;music(tension,W.theme);return}if(mode!=='play')return;
 const s=G.s,k=G.k,d=hypot(k.x-s.x,k.z-s.z,(k.y-s.y)*1.5),aim=G.over?0:clamp(1.12-d/26,.15,1);tension+=(aim-tension)*min(1,dt*(aim>tension?1.6:.6));music(tension,W.theme);
 beatT-=dt;if(!G.over&&beatT<=0&&d<24){const c=1-d/24,o=at(null);tone(o,64,38,.13,.2+.45*c);tone(o,56,34,.13,.14+.35*c,'sine',.17);beatT=1.1-.66*c}
 const a=hypot(s.vx,s.vz),b=hypot(k.vx,k.vz);if(s.st==='run'&&!s.air){sPh+=a*dt;if(sPh>1.25){sPh=0;stepSound(s,false)}}if(!k.air&&k.st!=='vault'){kPh+=b*dt;if(kPh>1.55){kPh=0;stepSound(k,true)}}
 if(W.train&&W.train.box.on){W.train.ck=(W.train.ck||0)-dt;if(W.train.ck<=0){W.train.ck=.17;const o=at({x:W.train.x,z:W.train.box.z,y:0},38);hiss(o,700,300,1,.08,.5);tone(o,90,60,.09,.5,'triangle')}}}
