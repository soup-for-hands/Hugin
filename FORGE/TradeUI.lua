local _,F=...
function F.tradeUI(ui)
 local draw,action,tiny,label=ui.draw,ui.action,ui.tiny,ui.label
 local go,refresh,money=ui.go,ui.refresh,F.money
 local gold,gray,green,red=ui.gold,ui.gray,ui.green,ui.red
 local drop,limits=0,false
 local prof,mode,order,n=nil,"Profit","net",1
 local context,board,budget,note,confirm
 local function invalidate(reset) context=nil;board=nil;if reset then note=nil;confirm=nil;limits=false end end
 F.invalidateTrade=invalidate
 local function ctx()
  if not context then context=F.tradeContext() end
  return context
 end
 local function update(msg,keep)
  invalidate();note=msg;confirm=nil
  if not keep then ui.first() end
  refresh()
 end
 local function tint(v) return v and (v>0 and green or red) or gray end
 local function cycle(list,x)
  for i,v in ipairs(list) do if v==x then return list[i%#list+1] end end
  return list[1]
 end
 local function tabs(page)
  if page=="Deals" then tiny(7,9,585,"Watch targets",gold);return end
  local dst=page=="Queue" and "Shopping" or "Queue"
  tiny(7,9,372,page=="Queue" and "Craft in this order" or "Missing materials",gold)
  action(395,6,198,dst,function() go(dst) end)
 end
 local function item(x,y,w,id,title,fn)
  local b=action(x,y,w,ui.icon(id)..title,fn)
  b.t:SetJustifyH("LEFT");ui.tooltip(b,id)
 end
 local function search(rows) note=F.searchAuction(rows);refresh() end
 local function pageStart(rows)
  if ui.offset()>#rows then ui.first() end
  return ui.offset()
 end
 local function badge(s)
  if s.bound then return "Bound output. No sale assumed." end
  if s.unknownBags then return "Bag count unknown. Check quantities before buying." end
  if s.unverified then return "Unverified recipes. Open your professions and refresh." end
  if not s.net then return "Missing prices. Scan the AH. No profit assumed." end
  return "Listing estimates after "..F.db.options.fee.."% fee. Deposits and sale speed unknown."
 end
 draw.CraftFilters=function()
  local function choices(y,title,items,chosen,fn)
   tiny(7,y,580,title,gold)
   local w=math.floor(589/#items)
   for i,v in ipairs(items) do
    local k=v[1]
    action(7+w*(i-1),y+25,w-4,v[2],function() fn(k);update() end,k==chosen)
   end
  end
  local books={{0,"All"}}
  for _,id in ipairs(F.myBooks()) do books[#books+1]={id,F.prof[id]} end
  choices(7,"Profession",books,prof or 0,function(k) prof=k~=0 and k or nil end)
  choices(83,"Recipes",{{"Profit","Profitable"},{"Proven","Proven"},{"In bags","In bags"},{"Budget","Budget"},{"All learned","All learned"}},mode,function(k) mode=k end)
  choices(158,"Batch",{{1,"x1"},{5,"x5"},{10,"x10"},{20,"x20"},{50,"x50"}},n,function(k) n=k end)
  choices(233,"Test a lower sale price",{{0,"Listed"},{10,"-10%"},{20,"-20%"},{30,"-30%"}},drop,function(k) drop=k end)
  action(8,340,577,"Show crafts",function() go("Profit") end,true)
 end
 draw.Profit=function()
  local d=F.tradeDB()
  tiny(7,8,398,(prof and F.prof[prof] or "All professions").."   ·   "..mode.."   ·   x"..n,gold)
  action(423,6,170,"Filters",function() go("CraftFilters") end)
  action(7,43,580,"Queue",function() go("Queue") end)
  if not board then board,budget=F.tradeBoard(ctx(),prof,n,mode,order,drop) end
  local start=pageStart(board)
  tiny(7,81,226,mode=="Proven" and "Units 7d  ·  Recipe" or "Learned recipe  ·  "..#board,gold)
  for i,v in ipairs({{"net","Profit"},{"roi","ROI"},{"edge","vs raw"}}) do
   local k=v[1];tiny(235+(i-1)*94,81,94,v[2]..(k==order and " v" or ""),order==k and gold or gray,function() order=k;update() end)
  end
  if #board==0 then label(14,129,570,#ctx().known==0 and "Open each profession in WoW, then click Refresh. Only confirmed recipes are included." or mode=="Proven" and "No profitable match with 3+ priced receipts in 30 days and a sale in 7 days. Open your mailbox to update sales." or "No matches. Try All learned to check losses or missing prices. Scan with Auctionator first.",gray,70) end
  for i=0,4 do
   local s=board[start+i]
   if s then
    local r=s.r;local y=108+i*40
    item(7,y,225,r[5],(s.sold and s.sold.." x  " or "")..r[7],function() ui.open(r,n) end)
    tiny(235,y+4,94,money(s.net),tint(s.net))
    tiny(329,y+4,94,s.roi and s.roi.."%" or "--",tint(s.roi))
    tiny(423,y+4,98,money(s.edge),tint(s.edge))
    local stock=0
    if s.sold then
     stock=ctx().count(r[5]) or 0
     for spell,qty in pairs(d.queue) do
      local job=F.bySpell[spell]
      if job and job[5]==r[5] then stock=stock+qty*job[6] end
     end
    end
    local warn=s.sold and stock+n*r[6]>s.sold
    action(525,y,69,"+"..n..(warn and " !" or ""),function()
     local ok=F.queueCraft(r,n)
     update(not ok and "Open your profession to verify the recipe." or warn and "Queued. Bags + queue exceed observed 7-day sales." or "Queue   ·   "..d.queue[r[1]].." x "..r[7],true)
    end,warn)
   end
  end
  tiny(7,309,588,note or (drop>0 and "Stress test   ·   Only this board assumes "..drop.."% lower sale prices." or mode=="Budget" and "Available after queue  ·  "..money(budget) or mode=="Proven" and "! = bags plus queued batch would exceed 7-day sales." or "Recipe → Buy or craft for break-even. + adds to Queue."),gold)
  tiny(7,333,588,mode=="Proven" and "30d sales. Profit uses the lower of your median net and current estimate." or "vs raw = extra gold over selling owned inputs. Listings only. No lost deposits.")
  ui.pager(#board,5,362)
  action(177,362,236,"Refresh",function() F.scanKnown();update() end)
 end
 local function queuePage(tab)
  tabs(tab)
  local q=F.tradeQueue(ctx())
  local rows=F.orders(ctx(),q,tab=="Queue" and "Steps" or tab)
  local start=pageStart(rows)
  if q.unverified then q.net=nil end
  tiny(7,45,290,"Spend now   "..money(q.cash),q.cash and q.cash>F.spendable() and red or gold)
  tiny(300,45,290,"Est. profit   "..money(q.net),tint(q.net))
  tiny(7,70,586,note or badge(q),note and gold or gray)
  if #rows==0 then label(15,140,553,#q.jobs==0 and "Add a batch from Profit or a learned recipe." or "Nothing to buy. Intermediate crafts are in Queue.",gray,51) end
  for i=0,4 do
   local v=rows[start+i]
   if v then
    local y=102+i*43
    if tab=="Queue" and v.final then
     local r=v.r
     item(7,y,287,r[5],r[7],function() ui.open(r,v.n) end)
     tiny(298,y+4,89,v.n.." crafts",gold)
     for j,a in ipairs({{-1,"-"},{1,"+"},{-v.n,"Done"}}) do
      local delta=a[1]
      action(388+(j-1)*68,y,64,a[2],function() F.queueCraft(r,delta);update(nil,true) end)
     end
    elseif tab=="Queue" then
     item(7,y,300,v.id,v.n.." x "..v.name,function() ui.open(v.r,v.n) end)
     tiny(310,y+5,175,v.source,v.final and gold or gray)
     tiny(484,y+5,112,"Makes "..v.qty)
    else
     item(7,y,278,v.id,v.name,function() ui.price(v.id,v.name) end)
     tiny(290,y+4,86,"x "..v.n,gold);tiny(378,y+4,87,v.source)
     local cap=limits and F.buyLimit(q,v,F.tradeDB().minROI)
     if limits and v.source=="AH" then
      tiny(466,y+4,128,cap and money(cap) or "--",cap and v.cost<=cap*v.n and green or red)
     else tiny(466,y+4,128,money(v.cost),v.cost and gold or red) end
    end
   end
  end
  if tab=="Shopping" then
   action(7,318,145,limits and "AH cap each" or "Stack totals",function() limits=not limits;refresh() end,limits)
   tiny(158,313,436,limits and ("Max per AH unit at "..F.tradeDB().minROI.."% ROI. Change only one price at a time. Vendors show totals.") or "Click Stack totals for AH limits. Verify listings and vendor packs.",gray,nil,40)
  else tiny(7,323,586,"Done removes a job. Materials in the queue are protected in Worth selling.") end
  ui.pager(#rows,5,359)
  action(105,359,148,"Refresh",function() F.scanKnown();update() end)
  if tab=="Shopping" then action(263,359,201,"Search AH",function() if q.unverified or q.unknownBags then note="Verify recipes and bags before searching.";refresh() else search(rows) end end,true)
  elseif tab=="Queue" then action(263,359,201,confirm and "Confirm clear" or "Clear queue",function()
   if confirm then F.tradeDB().queue={};update() else confirm=true;refresh() end
  end) end
 end
 for _,tab in ipairs({"Queue","Shopping"}) do local k=tab;draw[k]=function() queuePage(k) end end
 draw.Deals=function()
  tabs("Deals")
  local rows=F.watchSignals();local start=pageStart(rows)
  tiny(6,47,210,"Watchlist",gold);tiny(220,47,92,"Now");tiny(315,47,92,"Median");tiny(410,47,96,"Buy at");tiny(504,47,98,"Resale*")
  if #rows==0 then label(8,145,580,"Open Worth selling, choose an item and select Watch item or Set target.",gray,60) end
  for i=0,4 do
   local v=rows[start+i]
   if v then
    local y=78+42*i
    item(7,y,210,v.id,v.name,function() ui.price(v.id,v.name) end)
    local gain=v.median and v.price and F.margin(v.price,v.median,1,F.db.options.fee)
    tiny(219,y+5,98,money(v.price),v.hit and green or gray)
    tiny(315,y+5,98,money(v.median))
    tiny(410,y+5,96,money(v.target or v.median and math.floor(.8*v.median)),v.hit and green or gold)
    tiny(504,y+5,98,money(gain),tint(gain))
   end
  end
  tiny(7,289,588,"* Per unit if resold at median after fee. Based on 3+ saved price changes.")
  tiny(7,311,588,"Green = at target or 20% below median by default. Verify live listings.")
  tiny(7,333,588,note or "Scans save changed watch prices. Snapshot also works manually.",gold)
  ui.pager(#rows,5,362)
  action(108,362,178,"Snapshot",function()
   local count=0;for _,v in ipairs(rows) do if F.record(v.id)=="Price recorded." then count=count+1 end end
   update("Saved "..count.." new prices. Unchanged, missing or full histories skipped.")
  end)
  if rows[1] and rows[1].hit then action(291,362,177,"Search hits",function()
   local hits={};for _,v in ipairs(rows) do if v.hit then v.source="AH";hits[#hits+1]=v end end;search(hits)
  end) end
 end
end
