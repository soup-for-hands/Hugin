"""Kör den riktiga sidan i Chrome med en lokal testsynk."""
import shutil
import subprocess
import tempfile
from pathlib import Path

chrome=shutil.which("google-chrome") or shutil.which("chromium")
if not chrome:
    raise SystemExit("Google Chrome required for window tests")
fixture="""<script>
window.homeReads=0
window.panels=['roster','prices','favorites','materials']
window.fetch=async (route,options={})=>route==='layout'?(window.panels=JSON.parse(options.body),{ok:true,status:204}):({ok:true,json:async()=>route==='home'?(window.homeReads++,{panels:window.panels,watches:[{name:'Copper Ore',id:2770,low:125,day:25,week:null}]}):route==='pins'?[{kind:'guide',name:'Blacksmithing',id:'profession:blacksmithing'}]:route==='account'?[{name:'Bengt Hoven',class:'Warrior',level:27,money:85452,stamp:Date.now()/1000,bags:[{id:2770,name:'Copper Ore',count:7}],bank:[{id:2770,name:'Copper Ore',count:3}],bankStamp:Date.now()/1000,gear:[{id:42,name:'Example Sword',count:1,slot:16,quality:3,itemLevel:29}],stats:[{key:'health',value:1994},{key:'power',value:100},{key:'dodge',value:0}],powerType:'RAGE',bagUnits:7,bankUnits:3}]:route.startsWith('trade-history?')?{records:1,characters:1,receiptNet:100,receiptCount:1,matchedGain:-20,matchedCount:1,buyCost:0,manualCount:0,excluded:0,conflicts:0,days:[],rows:[]}:route==='notifications'?{unread:1,native:false,enabled:false,rows:[{key:'test:1',kind:'update',title:'Hugin update available',body:'Restart Hugin',stamp:Date.now()/1000,read:0}]}:route==='market-news'?[]:route.startsWith('catalog?')?{rows:[{id:'profession:blacksmithing',name:'Blacksmithing'}],meta:{guide_helper_version:'test'}}:route.startsWith('guide?')?{
 id:'profession:blacksmithing',name:'Blacksmithing',kind:'profession',routes:{h:[{a:100,b:112,n:'Heavy Sharpening Stone'}]},plan:{character:'Bengt Hoven',stamp:Date.now()/1000,skill:{rank:101,cap:150},faction:'h',step:{n:'Heavy Sharpening Stone'},target:112,crafts:22,materials:[{id:2838,name:'Heavy Stone',needed:22,bags:4,missing:18,price:150,available:100}]}
}:route==='state'?{
 desktop:'0.27.0', action:'Check for updates',character:{name:'Bengt Hoven',class:'Warrior',
 level:27,zone:'Orgrimmar',money:85452,stamp:Date.now()/1000,xp:3100,maxXP:22000,
 skills:[{name:'Mining',rank:119,cap:150}],bags:[{name:'Copper Ore',id:2770,count:7}],gear:[{id:42,name:'Example Sword',count:1,slot:16,quality:3,itemLevel:29}],stats:[{key:'health',value:1994},{key:'strength',value:120},{key:'dodge',value:0}],race:'Orc'}
}:{market:'umbral:eu:113',count:1,stamp:Date.now()/1000,status:'Test',knowledge:[],candles:[],
 rows:[{label:'Copper Ore',id:2770,qty:500,low:200,reference:300}]}})
</script>"""
checks="""<script>
setTimeout(async()=>{
 function check(ok,step){if(!ok){document.title='Failed '+step;throw Error(step)}}
 check(el('offers').textContent.includes('Copper Ore'),'initial listings')
 setup({setup:true,scanned:true,paths:['D:/Games/WoW/_forever_']})
 check(document.getElementById('gamePath').value==='D:/Games/WoW/_forever_','detected folder')
 check(!document.getElementById('setup').hidden,'setup visible')
 setup({setup:false})
 check(document.getElementById('setup').hidden,'setup closed')
 check(document.querySelector('#hero').textContent.includes('Bengt Hoven'),'sync')
 check(el('watch').textContent.includes('+25%')&&el('watch').textContent.includes('—'),'watch data')
 check(el('materialRows').textContent.includes('Heavy Stone'),'materials')
 el('editHome').click()
 el('editControls').querySelector('[aria-label="Move Characters down"]').click()
 check(el('homePanels').firstElementChild.id==='prices','preview order')
 el('cancelHome').click()
 check(el('homePanels').firstElementChild.id==='roster','cancel')
 el('editHome').click()
 el('editControls').querySelector('input').click()
 check(el('roster').hidden,'preview hide')
 await el('saveHome').onclick()
 const count=window.homeReads
 go('database');go('overview');await new Promise(resolve=>setTimeout(resolve,30))
 check(window.homeReads>count&&el('roster').hidden&&window.panels.length===3,'saved on return')
 el('editHome').click();el('defaultHome').click();await el('saveHome').onclick()
 check(!el('roster').hidden&&window.panels.length===4,'reset')
 check(document.documentElement.scrollWidth<=innerWidth,'overview width')
 for(const name of ['guides','database','settings','characterView']){
  document.querySelector('[data-page='+name+']').click()
  check(!document.getElementById(name).hidden,name)
  check(document.documentElement.scrollWidth<=innerWidth,name+' width')
 }
 settingsPage('notifications')
 check(!document.getElementById('settings-notifications').hidden,'notification settings')
 check(document.getElementById('settings-general').hidden,'settings pane isolation')
 document.getElementById('bell').click();await new Promise(resolve=>setTimeout(resolve,30))
 check(document.getElementById('notifications').textContent.includes('Hugin update available'),'notification center')
 check(document.getElementById('unreadCount').textContent==='1','unread count')
 document.getElementById('bell').click()
 await displayGuide('profession:blacksmithing');go('guides')
 check(document.getElementById('guideContent').textContent.includes('18 missing from bags'),'profession materials')
 check(document.documentElement.scrollWidth<=innerWidth,'profession width')
 go('characterView')
 await account()
 check(document.getElementById('gear').textContent.includes('Main hand · iLvl 29'),'equipment slots')
 check(document.getElementById('attributes').textContent.includes('Strength120'),'actual attributes')
 check(!document.getElementById('attributes').textContent.includes('Stamina'),'missing attribute')
 const alt=accountCharacters[0];chooseCharacter(alt)
 check(document.getElementById('attributes').textContent.includes('Rage100'),'alternate character')
 chooseCharacter(null)
 check(document.getElementById('characterName').textContent==='Bengt Hoven','full name')
 document.getElementById('accountQuery').value='Copper';await account()
 check(document.getElementById('accountResults').textContent.includes('Copper Ore × 10'),'account aggregate')
 document.querySelector('#bags button').click()
 await new Promise(resolve=>setTimeout(resolve,30))
 check(!document.getElementById('markets').hidden,'market')
 document.getElementById('transactionPanel').open=true;await transactions(snapshot)
 check(document.getElementById('transactions').textContent.includes('Matched cost-basis gain'),'archive UI')
 check(document.getElementById('owned').textContent==='7 in bags','count')
 check(document.getElementById('offers').textContent.includes('Copper Ore'),'listing')
 document.getElementById('dismiss').click()
 await new Promise(resolve=>setTimeout(resolve,30))
 check(document.getElementById('inspect').hidden,'dismiss')
 document.title='Hugin UI passed'
},100)
</script>"""
with tempfile.TemporaryDirectory() as d:
    page=Path(d)/'panel.html'
    html=Path(__file__).with_name('index.html').read_text('utf-8')
    page.write_text(html.replace('</head>',fixture+'</head>').replace('</body>',checks+'</body>'),encoding='utf-8')
    for width in (360,480,640,800,890,1366):
        result=subprocess.run([chrome,'--headless','--no-sandbox','--disable-gpu','--disable-dev-shm-usage',
                '--user-data-dir='+d+'/profile','--window-size='+str(width)+',800',
                '--virtual-time-budget=900','--dump-dom',page.as_uri()],capture_output=True,timeout=35)
        if b'<title>Hugin UI passed</title>' not in result.stdout:
            raise RuntimeError((result.stdout[:350],result.stderr[-500:]))
        print('PASS Hugin Desktop',width)
