local _,F=...
function F.deskUI(ui)
 local act,txt,go,refresh=ui.action,ui.tiny,ui.go,ui.refresh
 local note,confirm
 local function money(n) return F.money(n) end
 local function tone(n) return n and n>0 and ui.green or n and n<0 and ui.red or ui.gray end
 local function reset() confirm=nil;ui.first();refresh() end
 local function header(cur)
  if cur=="Accumulate" then
   act(7,6,176,"Scanner",function() go("Scanner") end)
  else txt(7,9,575,cur=="Scanner" and "Auctionator & alerts" or cur=="Ledger" and "Trade history" or "Record a trade",ui.gold) end
 end
 local function item(r,y,w,fn)
  local b=act(7,y,w,ui.icon(r.id)..r.name,fn or function() F.selectTicker(r.id) end)
  b.t:SetJustifyH("LEFT");ui.tooltip(b,r.id)
 end
 local function start(t) if ui.offset()>#t then ui.first() end;return ui.offset() end
 ui.draw.Accumulate=function()
  header("Accumulate")
  local t=F.accumulation()
  local pos=start(t)
  txt(7,48,580,"Bottom quartile  ·  "..F.terminal().cut.."%+ below daily median  ·  Last 28 days",ui.gold)
  for _,v in ipairs({{7,191,"Item"},{198,99,"Ask"},{297,107,"Median"},{404,73,"Bounces"},{477,115,"Discount"}}) do txt(v[1],80,v[2],v[3]) end
  if #t==0 then txt(7,127,566,"No qualifying discounts yet. Collect prices on five previous dates with Auctionator. Today's prices stay out of the baseline.",ui.gray,nil,86) end
  for i=0,4 do
   local a=t[pos+i]
   if a then
    local y=111+i*38;item(a,y,190)
    txt(198,y+4,99,money(a.ask));txt(297,y+4,107,money(a.base));txt(404,y+4,73,a.recovered,a.recovered>0 and ui.green or ui.gray)
    txt(477,y+4,118,a.discount.."% "..(a.live and "AH" or "cache"),ui.gold)
   end
  end
  txt(7,308,586,note or "Bounces: prior 20% dips that recovered to 95% of peak. Falling runs hidden. Check live depth before buying.",ui.gray,nil,43)
  ui.pager(#t,5,362)
  act(109,362,157,"Refresh",function() note=nil;reset() end)
  act(271,362,201,"Search top 20",function() while #t>20 do table.remove(t) end;note=F.searchAuction(t);refresh() end)
 end
 local portfolioMode="Positions"
 ui.draw.Portfolio=function()
  act(7,6,142,"Positions",function() portfolioMode="Positions";reset() end,portfolioMode=="Positions")
  act(155,6,142,"Transactions",function() portfolioMode="Transactions";reset() end,portfolioMode=="Transactions")
  local d=F.desk()
  if portfolioMode=="Positions" then
   local t=F.portfolio()
   local pos=ui.scroll(#t.list,5,121,195,365)
   txt(7,40,586,"Recorded cost "..money(t.cost).."  ·  Matched P/L "..money(t.real),ui.gold,nil,29)
   txt(7,68,586,"Indicative ask mark "..(t.fresh+t.cached>0 and money(t.open) or "Unknown").."  ·  "..t.fresh.." recent / "..t.cached.." cached / "..t.missing.." missing",ui.gray,nil,31)
   for _,v in ipairs({{7,191,"Item"},{201,57,"Qty"},{258,113,"Cost"},{372,71,"Share"},{444,151,"Ask mark P/L"}}) do txt(v[1],99,v[2],v[3],ui.gold) end
   if #t.list==0 then txt(7,157,580,"No recorded positions. Purchase invoices populate holdings.",ui.gray,nil,50) end
   for i=0,4 do
    local r=t.list[pos+i]
    if r then
     local y=121+i*39
     item(r,y,190)
     txt(201,y,57,r.qty)
     txt(258,y,113,money(r.cost))
     txt(372,y,71,r.share.."%",r.share>=50 and ui.gold or ui.gray)
     txt(444,y,149,r.gain and (money(r.gain).." · "..(r.fresh and "recent" or "cache")) or "Unknown",tone(r.gain),nil,36)
    end
   end
   txt(7,324,586,"Recorded purchases only, not bank or bag inventory. Ask marks exclude unsold deposits and do not promise a sale.",ui.gray,nil,42)
   return
  end
  local rows={}
  local paid,earned=0,0
  local today=F.safe(GetServerTime) or time()
  for _,v in ipairs(d.log) do
   if not v.receipt and today-v.at<=30*86400 then
    local buy=v.kind=="Buy"
    if buy then paid=paid+v.total else earned=earned+v.total end
    rows[#rows+1]={at=v.at,name=v.name,buy=buy,n=v.n,total=v.total,gain=v.gain}
   end
  end
  for _,v in ipairs(F.tradeDB().receipts or {}) do
   if today-v.at<=30*86400 then
    earned=earned+v.net
    rows[#rows+1]={at=v.at,name=v.name,n=v.qty,total=v.net,gain=v.gain}
   end
  end
  table.sort(rows,function(a,b) if a.at~=b.at then return a.at>b.at end;return a.name<b.name end)
  local pos=start(rows)
  txt(7,40,583,"Last 30 days    ·    Spent  "..money(paid).."     /     Received  "..money(earned),ui.gold,nil,37)
  txt(7,76,583,F.tradeDB().autoSales==false and "Mailbox updates are off in Settings." or "Purchases appear here. Open your mailbox to update sales.",ui.gray)
  if #rows==0 then txt(10,162,560,"No auction transactions recorded yet.",ui.gray) end
  for _,v in ipairs({{7,209,"Item"},{217,75,"Qty"},{292,75,"Trade"},{367,107,"Amount"},{474,121,"Matched P/L"}}) do txt(v[1],103,v[2],v[3],ui.gold) end
  for i=0,4 do
   local r=rows[pos+i]
   if r then
    local y=127+i*37
    txt(7,y,209,r.name,ui.paper,nil,35);txt(217,y+6,75,r.n or "?")
    txt(292,y+6,75,r.buy and "Buy" or "Sale",r.buy and ui.gray or ui.green)
    txt(367,y+6,107,money(r.total),ui.paper,nil,29)
    txt(474,y+6,121,r.buy and "—" or r.gain and money(r.gain) or "Unknown",tone(r.gain),nil,29)
   end
  end
  txt(7,316,585,"Profit uses matched average purchase costs. Farmed items and lost deposits can change the result.",ui.gray,nil,42)
  ui.pager(#rows,5,362)
 end
 ui.draw.Ledger=function()
  header("Ledger")
  local t=F.desk().log;local pos=start(t)
  txt(7,48,578,"Last 500 trades    /    Total paid or received    /    Realized P/L",ui.gold)
  if #t==0 then txt(7,119,580,"No trades recorded yet.") end
  for i=0,5 do
   local a=t[pos+i]
   if a then local y=81+39*i
    item(a,y,190);txt(199,y+4,183,date("%d %b",a.at).."  "..(a.mail and "AH buy" or a.receipt and "AH sale" or a.kind).." x"..a.n)
    txt(382,y+4,108,money(a.total));txt(490,y+4,110,money(a.gain),tone(a.gain))
   end
  end
  ui.pager(#t,6,363)
  if t[1] then act(108,363,369,confirm==t[1] and "Confirm undo latest" or "Undo latest trade",function()
   if confirm==t[1] then F.undoTrade();reset() else confirm=t[1];refresh() end
  end) end
 end
 ui.draw.Scanner=function()
  header("Scanner")
  local d=F.desk()
  act(7,54,277,d.auto and "Auto scan: On" or "Auto scan: Off",function() d.auto=not d.auto;F.scanTick();refresh() end,d.auto)
  act(293,54,298,d.alert and "Sniper bell: On" or "Sniper bell: Off",function() d.alert=not d.alert;refresh() end,d.alert)
  txt(7,99,585,F.scanStatus(),ui.gold)
  txt(7,128,585,d.last and (date("%d %b %H:%M",d.last).."   /   "..d.count.." prices sampled") or "No completed scan recorded.")
  local native=F.nativeAvailable and F.nativeAvailable()
  local stats=native and F.nativeStats()
  txt(7,161,582,native and ("Native browse + watchlist + exact checks. "..stats.checked.." checked · "..stats.requests.."/45 requests/min · "..stats.errors.." interrupted/failed. Pauses for your AH activity.") or "Legacy Auctionator mode: every 30 minutes at most. Keep AH open.",ui.gray,nil,55)
  act(7,222,279,"Min gain  "..money(d.threshold),function() d.threshold=({[500]=1000,[1000]=5000,[5000]=10000,[10000]=500})[d.threshold] or 500;refresh() end)
  act(291,222,299,"Test bell",function() F.playBell() end)
  txt(7,267,582,"Bell: sales-backed checked flips and watch targets. Research and trials never trigger trade alerts. Sound cooldown 30s; signal cooldown 15m.",ui.gray,nil,52)
  if d.alertID then act(7,333,580,date("%H:%M",d.alertAt).."  "..d.lastAlert,function() F.selectTicker(d.alertID) end) end
 end
end
