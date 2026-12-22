local _,F=...
function F.terminalUI(ui)
 local act,txt,draw,refresh,go=ui.action,ui.tiny,ui.draw,ui.refresh,ui.go
 local gold,gray,green,red=ui.gold,ui.gray,ui.green,ui.red
 local money=F.money
 local mode,selected,msg,cell,tag="All",nil,nil,nil,"Farming"
 local demandView=false
 local function reset(s) msg=s;ui.first();refresh() end
 local function pick(id,dst) msg=nil;cell=nil;demandView=false;selected=id;ui.first();go(dst or "Depth") end
 F.selectTicker=pick
 local function start(t) if ui.offset()>#t then ui.first() end;return ui.offset() end
 local function tabs(page)
  txt(7,10,583,page=="Hourly" and "Farming sessions" or page=="Timing" and "Price history" or "Stock from recent sales",gold)
 end
 local function cycle(t,k) for i,x in ipairs(t) do if x==k then return t[i%#t+1] end end;return t[1] end
 local function tint(v) return v and (v>0 and green or v<0 and red or gray) or gray end
 local function link(x,y,w,a,h)
  local fn=function() pick(a.id) end
  local b=h and ui.row(x,y,w,h,ui.icon(a.id)..a.name,fn) or act(x,y,w,ui.icon(a.id)..a.name,fn);b.t:SetJustifyH("LEFT")
  if b.t.SetWordWrap then b.t:SetWordWrap(true) end
  ui.tooltip(b,a.id)
 end
 local searchNote,noteAt
 local marketMode,researchFilter="Find","All research"
 function F.marketViewState()
  return {marketMode=marketMode,researchFilter=researchFilter,mode=mode,selected=selected,demandView=demandView}
 end
 function F.restoreMarketView(v)
  if not v then return end
  marketMode=v.marketMode or "Find";researchFilter=v.researchFilter or "All research"
  mode=v.mode or "All";selected=v.selected;demandView=v.demandView or false;msg=nil
 end
 function F.resetMarketLanding()
  marketMode="Find";researchFilter="All research";searchNote=nil;noteAt=nil
 end
 local function check(rows)
  searchNote=F.searchAuction(rows);noteAt=GetTime();refresh()
 end
 draw.Markets=function()
  local d=F.desk()
  if noteAt and GetTime()-noteAt>8 then searchNote=nil end
  local research=marketMode=="Research"
  local wallMode=research and researchFilter=="Wall watch"
  local rows,priced,cash=F.radar(marketMode,research and researchFilter~="All research" and researchFilter or nil)
  local limit,top,step=research and 5 or 4,research and 105 or 156,research and 42 or 40
  local first=ui.scroll(#rows,limit,top,limit*step,365)
  txt(9,8,408,F.marketIdentity(),gold)
  act(430,6,162,d.auto and "Auto scan: On" or "Auto scan: Off",function()
   d.auto=not d.auto;searchNote=nil;F.scanTick();refresh()
  end,d.auto)
  if research then
   act(7,40,142,"Trade ideas",function() F.resetMarketLanding();ui.first();refresh() end)
   act(155,40,145,researchFilter,function() researchFilter=cycle({"All research","Wall watch","Observation"},researchFilter);ui.first();refresh() end)
   act(435,40,157,"Price browser",function() go("Radar") end)
  else
   txt(8,40,409,F.scanStatus(),gray,nil,30)
   act(435,40,157,"Research",function() marketMode="Research";researchFilter="All research";searchNote=nil;ui.first();refresh() end)
   local selling=F.smartSaleSummary()
   if selling.items>0 then
    txt(9,76,448,"Sell from bags: "..selling.top.name.." ×"..selling.top.listQty.."  ·  "..money(selling.top.net).." net est.",green,function() go("Inventory") end,24)
    txt(463,76,128,"Check AH >",gold,function()
     local current=F.smartSaleSummary().top
     if current and current.id==selling.top.id then check({{source="AH",id=current.id,name=current.name}})
     else searchNote="Sale idea changed. Review the current batch.";noteAt=GetTime();refresh() end
    end,24)
   elseif selling.vendorItems==0 then
    txt(9,76,581,"No supported bag sales. Review my items.",gray,function() go("Inventory") end,24)
   end
   if selling.vendorItems>0 then
    txt(9,selling.items>0 and 101 or 76,581,"Vendor from bags: "..selling.vendorItems.." items · "..money(selling.vendorNet),gold,function() go("Inventory") end,24)
   end
   txt(8,127,210,"Buy ideas  ·  "..#rows,gold)
  end
  if #rows==0 then
   local native=F.nativeAvailable and F.nativeAvailable()
   local missing=not native and not (Auctionator and Auctionator.API and Auctionator.API.v1)
   local title=research and "No research matches" or cash==0 and "No spare gold" or priced==0 and "Waiting for prices" or "No supported trades"
   local help=research and "No qualifying price observations. Scan the AH or watch items to build history." or cash==0 and "Your savings and crafting reserves are protected." or missing and "Open the AH and search manually if the native scanner is unavailable."
    or priced==0 and "Open the AH and enable Auto scan to learn prices and check your items."
    or "No buy meets the evidence, depth, budget and margin checks."
   txt(15,research and 130 or 181,573,title,gold)
   ui.label(15,research and 166 or 217,549,help,gray,72)
  else
   local hy=research and 77 or 127
   for _,c in ipairs({{8,219,research and "Item" or "Buy ideas  ·  "..#rows},{227,102,wallMode and "Wall qty / tiers" or research and "Ask / low qty" or "Buy / qty"},{329,94,wallMode and "Next ask / ea" or research and "Ref / ea" or "Exit / ea"},{423,108,wallMode and "Removal cost" or research and "Ask gap / ea" or "Net est."}}) do
    if research or c[1]~=8 then txt(c[1],hy,c[2],c[3],gold) end
   end
   local batch={}
   for i=0,limit-1 do
    local a=rows[first+i]
    if a then
     local y=top+step*i
     link(7,y,217,a,step-2)
     local qty=a.units or a.trial and a.trial.n
     local cost=a.outlay or a.trial and a.trial.cost
     if wallMode and a.wall then
      local w=a.wall
      txt(227,y,101,w.units.." / "..w.tiers,ui.paper,nil,38)
      txt(329,y,93,money(w.nextPrice),ui.paper,nil,38)
      txt(423,y,108,money(w.cost)..(w.pressure and " / Refill" or ""),w.pressure and red or gray,nil,40)
     else
      txt(227,y,101,qty and (money(cost).." / "..qty) or money(a.ask)..(research and a.cheapUnits and " / "..a.cheapUnits or ""),ui.paper,nil,38)
      txt(329,y,93,money(research and a.researchRef or a.relist),ui.paper,nil,38)
      local tag=research and (a.strategy=="Wall watch" and "Wall watch" or a.signal or "Observation") or (a.strategy or (a.profit and "Flip" or "Trial"))
      txt(423,y,108,money(research and a.researchGap or a.profit or a.trial and a.trial.profit).."  /  "..tag,not research and a.profit and green or gray,nil,40)
     end
     if a.name:match("^Item %d+$") then txt(535,y+4,58,"…")
     else act(535,y,58,"Check",function() check({a}) end);batch[#batch+1]=a end
    end
   end
   if #batch>1 then act(167,362,260,"Check "..#batch..(F.nativeAvailable and F.nativeAvailable() and " now" or " in Auctionator"),function() check(batch) end) end
  end
  txt(9,321,581,searchNote or (research and "Observed references only. No exit, trade size or estimated profit." or "Net includes estimated fees and one lost deposit. Verify live prices."),gray,nil,36)
 end
 draw.Radar=function()
  local d=F.terminal()
  for i,s in ipairs({"All","Risk","Watch","Hot"}) do
   local k=s;act(7+(i-1)*84,7,80,k,function() mode=k;reset() end,mode==k)
  end
  act(352,7,239,"Min. discount   "..d.cut.."%",function() d.cut=cycle({10,20,30,40,50},d.cut);reset() end)
  local rows=F.radar(mode)
  local pos=ui.scroll(#rows,5,98,210,365)
  for _,c in ipairs({{7,228,"Item  /  "..#rows},{235,95,"Ask"},{330,83,"vs base"},{413,92,"Ask gap"},{505,88,"Signal"}}) do txt(c[1],63,c[2],c[3],gold) end
  if #rows==0 then ui.label(12,129,563,mode=="Hot" and "Open AH and enable Auto scan to build the dynamic watchlist." or "No matching observations. Open the AH and enable Auto scan.",gray,82) end
  for i=0,4 do
   local a=rows[pos+i]
   if a then
    local y=98+42*i
    link(7,y,226,a,40);txt(235,y+4,95,money(a.ask));txt(330,y+4,83,a.gap and string.format("%+d%%",a.gap) or a.n.." hrs",a.gap and tint(-a.gap) or gray)
    txt(413,y+4,92,money(a.rawGap),gray)
    txt(505,y+4,88,({Sampling="No history",Pass="Skip",Steady="Normal",Check="Review"})[a.flag] or a.flag,a.profit and green or (a.flag=="Spike" or a.flag=="Thin low") and red or gray)
   end
  end
  txt(7,315,585,mode=="Hot" and "Smart watchlist: bags, learned professions, recent trades, discounts and demand." or "Baseline needs three earlier hours across two dates. Ask gap is not a confirmed sale.",gray,nil,37)
  act(188,362,215,"Refresh",function() reset() end)
 end
 local function current()
  if not selected then
   local first=F.radar("All")[1]
   if first then selected=first.id else ui.label(8,128,570,"Choose an item under Opportunities or Price browser.",gray,44);return end
  end
  return F.flipInfo(selected)
 end
 draw.Depth=function()
  local a=current();if not a then return end
  txt(8,8,423,ui.icon(a.id)..a.name,gold,nil,38)
  act(439,6,151,demandView and "Trade details" or "Demand",function() demandView=not demandView;refresh() end,demandView)
  if demandView then
   local rate,adequate=F.scoutDemand(a.id)
   local flow=F.scoutFlow(a.id)
   local trend=F.askTrend(a.id,a.history)
   local w=a.wall
   txt(8,49,580,"Own paid sales (7d): "..(a.volume or 0).." units  ·  "..(a.saleCount or 0).." receipts / "..(a.saleDays or 0).." import days",ui.paper,nil,28)
   txt(8,80,580,rate and ("Partial-lot activity proxy: "..string.format("%.1f",rate).."/day  ·  "..(adequate and "Evidence met" or "Learning")) or "Partial-lot activity: insufficient recent detail",gold,nil,28)
   if flow then
    txt(8,111,580,string.format("Weighted observations: %.1fh sampled · last %.1fh ago",flow.hours,flow.age/3600),gray,nil,27)
    txt(8,140,580,string.format("Reduced %.0f · new/increased %.0f (near floor %.0f) · vanished %.0f",flow.reduced,flow.added,flow.near,flow.vanished),ui.paper,nil,28)
    txt(8,169,580,flow.pressure and "Refill pressure: cheap supply repeatedly reappears. Trials paused." or not flow.ready and "Supply evidence still learning." or "No strong refill signal in sampled intervals.",flow.pressure and red or gray,nil,30)
   else txt(8,111,580,"Supply flow unavailable. Need repeated complete stable-ID commodity books.",gray,nil,70) end
   txt(8,201,580,trend.low and ("Prior daily ask middle range: "..money(trend.low).."–"..money(trend.high).."  ·  "..trend.days.." sampled days") or ("Ask history: "..trend.days.." completed sampled days (need 3)."),gray,nil,29)
   txt(8,231,580,trend.change and ("Recent 3 vs prior 3 sampled days: "..string.format("%+d%%",trend.change).."  ·  "..money(trend.recent).." vs "..money(trend.prior)) or "Ask trend needs 6 completed sampled days.",gray,nil,28)
   if w then
    txt(8,261,580,"Wall: "..w.units.." units / "..w.tiers.." tiers · removal cost "..money(w.cost).." · next ask "..money(w.nextPrice),gold,nil,33)
    txt(8,294,580,"Remaining "..w.remaining.." units  ·  Budget "..(w.share and string.format("%.0f%%",w.share) or "unknown").."  ·  Activity coverage "..(w.coverage and string.format("%.1fd",w.coverage) or "unknown"),gray,nil,31)
   else txt(8,261,580,"No verified fresh multi-unit price wall.",gray,nil,49) end
   txt(8,325,580,"Changes are not confirmed sales. Wall removal cost is an observation, not a buy plan.",gray,nil,29)
   act(8,355,172,"Price history",function() ui.price(a.id,a.name) end)
   act(188,355,149,(F.db.watch or {})[a.id] and "Unwatch" or "Watch item",function()
    F.db.watch=F.db.watch or {};if F.db.watch[a.id] then F.db.watch[a.id]=nil else F.db.watch[a.id]=a.name end;refresh()
   end)
   if not a.name:match("^Item %d+$") then act(346,355,234,"Search AH",function() msg=F.searchAuction({a});demandView=false;refresh() end,true) end
   return
  end
  local b=a.book
  txt(8,48,578,"Ask / ea   "..money(a.ask).."   ·   "..(a.fresh and ("Exact "..math.floor(a.bookAge or 0).."s ago") or "Cached / browse"),ui.paper)
  if a.fresh and b and not b.partial and not b.unknown then
   txt(8,76,580,"Lowest tier: "..(a.cheapUnits or 0).." units  ·  Clear cost "..money(a.cheapCost).."  ·  Total "..b.total,gray,nil,29)
   txt(8,105,580,"Next tier: "..money(a.nextAsk).."  /  "..(a.nextUnits or 0).." units  ·  Own: "..(b.ownSupply or 0),gray,nil,27)
  else
   local why=a.fresh and b and b.grouped and "Grouped quantities: checkout unverified." or a.fresh and "Incomplete / ambiguous order book." or "Exact order depth unavailable. Search at the AH."
   txt(8,76,580,why,gray,nil,49)
  end
  local rate,adequate=F.scoutDemand(a.id)
  local evidence=(a.saleCount or 0).." paid receipts / "..(a.saleDays or 0).." import days"
  if rate then evidence=evidence.."  ·  Activity est. "..string.format("%.1f",rate).."/day"..(adequate and "" or " (learning)") end
  txt(8,133,580,evidence,gray,nil,32)
  if a.profit or a.trial then
   local q=a.units or a.trial.n
   local cost=a.outlay or a.trial.cost
   local dep=a.deposit or a.trial.deposit
   local gain=a.profit or a.trial.profit
   txt(8,169,580,(a.profit and ((a.strategy or "Flip").." · sales-backed") or "Small trial · activity estimate").."  ·  Exit / ea "..money(a.relist),gold,nil,36)
   txt(8,207,580,"Buy "..q.." for "..money(cost).."  ·  Posting deposit "..money(dep),ui.paper,nil,35)
   txt(8,243,580,"Potential net "..money(gain).."   ·   Capital "..money(cost+dep).."   ·   ROI "..(a.roi or 0).."%",a.profit and green or gold,nil,27)
   if a.stress then txt(8,271,580,"Exit −20%: "..money(a.stress)..(a.coverage and ("  ·  "..(a.profit and "Own sales" or "Activity").." coverage "..string.format("%.1f",a.coverage).."d") or ""),tint(a.stress),nil,27) end
  elseif a.research then
   txt(8,169,580,(a.strategy=="Wall watch" and "Wall watch" or "Research only").."  ·  "..a.signal.." "..money(a.researchRef).."  ·  Ask gap "..money(a.researchGap),gold,nil,41)
   txt(8,214,580,"No supported buy size, exit price or profit estimate.",gray,nil,43)
   if a.wall then txt(8,260,580,"Wall: "..a.wall.units.." units / "..a.wall.tiers.." tiers · removal cost "..money(a.wall.cost)..". See Demand.",gold,nil,35) end
  else
   txt(8,169,580,"No supported trade",gold,nil,35)
  end
  txt(8,300,582,msg or a.reason or "No reliable resale evidence. Verify current listings in the AH.",gray,nil,49)
  act(8,355,172,"Price history",function() ui.price(a.id,a.name) end)
  act(188,355,149,(F.db.watch or {})[a.id] and "Unwatch" or "Watch item",function()
   F.db.watch=F.db.watch or {}
   if F.db.watch[a.id] then F.db.watch[a.id]=nil else F.db.watch[a.id]=a.name end
   refresh()
  end)
  if not a.name:match("^Item %d+$") then act(346,355,234,"Search AH",function() msg=F.searchAuction({a});refresh() end,true) end
 end
 local herb,recipeIndex=nil,1
 local function change(n) return n and string.format("%+d%%",n) or "—" end
 draw.Raids=function()
  local data=F.raidWatch()
  local d=F.terminal()
  local row
  for _,v in ipairs(data) do if v.id==herb then row=v end end
  act(7,6,110,row and "< Mats" or "< Opportunities",function()
   msg=nil
   if row then herb=nil;refresh() else go("Terminal") end
  end)
  txt(124,10,305,"Raid watch   /   "..(d.raidStart and date("%d %b %H:%M",d.raidStart) or "Last 24h"),gold)
  act(429,6,168,d.raidStart and "Rolling 24h" or "Mark start now",function()
   F.markRaid();reset()
  end)
  if row then
   link(7,49,330,row)
   txt(344,53,247,row.signal.."   "..change(row.move),gold)
   txt(7,88,590,"Before "..money(row.base).." ("..row.n.."h)   /   Recent "..money(row.latest).." ("..row.m.."h)   /   "..row.rising.." outputs up")
   txt(7,119,580,(row.live and "Recent ask " or "Cached ask ")..money(row.ask).."   /   Used in these products",gold)
   for i=0,3 do
    local v=row.links[recipeIndex+i]
    if v then link(7,149+i*35,408,v);txt(425,153+i*35,154,change(v.move),gray) end
   end
   if #row.links>4 then act(7,295,150,"More recipes",function() recipeIndex=recipeIndex+4<=#row.links and recipeIndex+4 or 1;refresh() end) end
   act(170,295,174,"Watch material",function()
    F.db.watch=F.db.watch or {};F.db.watch[row.id]=row.name;msg="Added to Watchlist.";refresh()
   end)
   act(352,295,236,"Search material",function() msg=F.searchAuction({row});refresh() end)
   txt(7,338,580,msg or "Watch = 2+ products up 10% with the material between -10% and +5%. Listing prices only. No forecast of actual sales.",gray,nil,58)
   return
  end
  txt(7,46,590,"Median asks vs prior 7 days. Watch for potions rising before their materials.",gray,nil,36)
  txt(7,87,259,"Material",gold);txt(270,87,94,"Change",gold);txt(365,87,95,"Up / uses",gold);txt(463,87,132,"Signal",gold)
  local pos=start(data)
  for i=0,4 do
   local r=data[pos+i]
   if r then
    local y=111+i*36
    local b=act(7,y,259,ui.icon(r.id)..r.name,function() herb=r.id;recipeIndex=1;msg=nil;refresh() end)
    b.t:SetJustifyH("LEFT");ui.tooltip(b,r.id)
    txt(270,y+4,94,change(r.move))
    txt(365,y+4,95,r.rising.." / "..#r.links)
    txt(463,y+4,132,r.signal,r.lag and gold or gray)
   end
  end
  txt(7,296,582,msg or "Scans update automatically. Need 3 earlier hours across 2 dates and 2 recent hours. Mark start at raid launch to freeze the baseline.",gray,nil,56)
  ui.pager(#data,5,362)
  act(164,362,270,"Search watch signals",function()
   local t={};for _,r in ipairs(data) do if r.lag and #t<20 then t[#t+1]=r end end
   msg=#t>0 and F.searchAuction(t) or "No watch signals yet.";refresh()
  end)
 end
 local signals=false
 draw.Timing=function()
  tabs("Timing")
  act(430,43,163,signals and "Show prices" or "Sale signals",function() signals=not signals;cell=nil;refresh() end)
  local a,grid,total,expired
  if signals then
   grid,total,expired=F.signalGrid()
   txt(7,46,419,"All items  ·  28d  ·  "..total.." sold / "..expired.." expired",gold)
  else
   a=current();if not a then return end;grid=a.grid
   txt(7,46,419,a.name.."    ·    28 days    ·    Local time",gold)
  end
  for j=0,5 do txt(65+j*88,76,86,string.format("%02d–%02d",j*4,(j+1)*4),gold) end
  for i,k in ipairs({"Mon","Tue","Wed","Thu","Fri","Sat","Sun"}) do
   local y=102+(i-1)*31;txt(7,y+3,56,k)
   for j=1,6 do
    local idx=(i-1)*6+j;local t=grid[idx];local x=64+(j-1)*88
    if signals and t then
     local button=act(x,y,85,t[1].." / "..t[2],function() cell=t;refresh() end)
     button:SetBackdropColor(.08,.14+.32*t[1]/math.max(1,total),.12,.96)
    elseif t then
     local m=math.floor((t[math.ceil(#t/2)]+t[math.floor(#t/2)+1])/2)
     local delta=a.base and math.floor(100*(m/a.base-1)+.5)
     local button=act(x,y,85,delta and string.format("%+d%%",delta) or #t.." obs",function() cell={m,#t};refresh() end)
     if delta and #t>=2 then button:SetBackdropColor(delta<0 and .09 or .30,delta<0 and .25 or .13,.10,.95) end
    else txt(x+22,y+3,53,"—") end
   end
  end
  if signals then
   txt(7,326,585,cell and (cell[1].." sold   ·   "..cell[2].." expired") or "Sold / expired notices received online. Local time.",gold)
   txt(7,353,587,"Dashes mean no events observed. Counts depend on play time and client support.",gray,nil,39)
   return
  end
  txt(7,326,585,cell and ("Median  "..money(cell[1]).."     ·     "..cell[2].." hourly samples") or "Select a cell. Green = cheaper, red = higher. Color requires 2+ hours.",gold)
  txt(7,353,587,a.live.." full search samples. Others are cache observations, not sale times.",gray,nil,39)
 end
 draw.Restock=function()
  tabs("Restock")
  local d=F.terminal()
  act(7,45,145,d.days.." day target",function() d.days=cycle({1,3,7},d.days);reset() end)
  act(159,45,127,"Refresh",function() reset() end)
  act(296,45,142,"Queue",function() go("Queue") end)
  act(447,45,144,"Sales",function() go("Sales") end)
  local list=F.restock();local pos=start(list)
  for _,c in ipairs({{7,207,"Proven items"},{214,65,"7d"},{279,63,"Bags"},{342,60,"AH"},{402,79,"Queue"},{481,109,"Crafts"}}) do txt(c[1],85,c[2],c[3],gold) end
  if #list==0 then ui.label(9,148,570,"No proven recipes. Open your professions, scan with Auctionator and import paid receipts in Sales.",gray,69) end
  for i=0,4 do
   local a=list[pos+i]
   if a then
    local y=115+i*39
    link(7,y,206,{id=a.r[5],name=a.r[7]})
    for j,v in ipairs({a.sold,a.bags or "?",a.listed or "?",a.queued}) do txt(214+(j-1)*63,y+4,65,v) end
    if a.ok then act(478,y,112,"+"..a.k,function()
     for _,check in ipairs(F.restock()) do
      if check.r==a.r and check.ok and check.k==a.k and F.queueCraft(a.r,a.k) then F.invalidateTrade();reset("Added "..a.k.." crafts. Shared materials recalculated.");return end
     end
     reset("Stock changed. Review the current suggestion.")
    end,true)
    else txt(477,y+4,118,a.listed==nil and "Check AH" or a.k==0 and "Hold" or "Check cost") end
   end
  end
  txt(7,314,587,msg or "Open My Auctions to update stock. Unknown active listings block queueing.",gold)
  txt(7,337,586,"Uses 7d sales, full batches and budget. Bank and alts excluded.")
  ui.pager(#list,5,364)
 end
 draw.Hourly=function()
  tabs("Hourly")
  local r=F.activity()
  if r then
   txt(7,47,384,r.tag.."   ·   "..r.zone.."   ·   "..math.floor(r.seconds/60).." min",gold)
   act(389,43,96,"Refresh",function() reset() end)
   act(490,43,103,"Finish",function() local v=F.activity(true);reset(v.rate and "Run saved." or "Record at least one minute.") end,true)
   txt(7,82,586,"Cash  "..money(r.net).."   ·   Cash/h  "..money(r.rate).."   ·   Est/h  "..money(r.estimate))
  else
   act(7,43,175,tag,function() tag=cycle({"Farming","Dungeon","Crafting","Trading","Questing"},tag);reset() end)
   act(191,43,148,"Start run",function() F.beginActivity(tag);reset() end,true)
   txt(7,82,586,"Choose activity, start, then finish before logging out or reloading.")
  end
  local rows=F.activityRank();local pos=start(rows)
  txt(7,115,581,"Activity and zone                           Min           Cash / h             Est. / h",gold)
  for i=0,4 do
   local v=rows[pos+i]
   if v then
    local y=143+i*32
    txt(7,y,246,v.tag);txt(258,y,64,math.floor(v.seconds/60));txt(323,y,129,money(v.rate),tint(v.rate));txt(459,y,138,money(v.estimate),tint(v.estimate))
   end
  end
  txt(7,305,585,msg or "Ranked by wallet change per hour. Estimate adds unbound bag changes.",gold)
  txt(7,329,585,"Transfers distort results. Missing bag values hide estimates. Last 100 runs.")
  ui.pager(#rows,5,363)
 end
end
