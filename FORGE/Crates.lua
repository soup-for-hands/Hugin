local _,F=...
-- Bundle facts cross-referenced to local material IDs. See docs/SOURCES.md.
F.materials[11138]="Small Glowing Shard"
F.crates={
 {"Apprentice Herbs",10,{{2447,20},{765,20},{2449,10},{785,10},{2450,10}},248682},
 {"Apprentice Ore",10,{{2770,20},{2771,20}},248683},
 {"Apprentice Textiles",10,{{2589,40},{2318,20}},248684},
 {"Apprentice Curiosities",10,{{10940,20},{10939,4},{10978,6},{11084,2}},248685},
 {"Apprentice Fabrics",10,{{4231,2},{2996,20}},248702},
 {"Apprentice Ingots",10,{{2840,20},{3576,20},{2841,10}},248703},
 {"Apprentice Parts",10,{{4359,16},{4361,16},{4363,4}},248704},
 {"Journeyman Herbs",10,{{3820,10},{2453,10},{3355,10},{3369,10},{3356,10}},248686},
 {"Journeyman Ore",10,{{2775,10},{2772,20}},248687},
 {"Journeyman Textiles",10,{{2592,20},{4306,40},{2319,20}},248688},
 {"Journeyman Curiosities",10,{{11083,20},{11082,4},{11138,6},{11139,2}},248689},
 {"Journeyman Fabrics",10,{{2997,6},{4305,10},{4233,2}},248705},
 {"Journeyman Ingots",10,{{2842,10},{3575,20}},248706},
 {"Journeyman Parts",10,{{4371,8},{4375,7},{4382,4},{10558,45}},248707},
 {"Earthly Expert Herbs",20,{{3357,20},{3818,10},{3821,10},{3358,10}},248690},
 {"Flowering Expert Herbs",20,{{3819,10},{4625,10},{8831,20},{8836,10}},248691},
 {"Expert Ore",20,{{2776,10},{3858,20}},248692},
 {"Expert Textiles",20,{{4338,40},{4234,20}},248693},
 {"Expert Curiosities",20,{{11137,20},{11135,4},{11177,6},{11178,2}},248694},
 {"Expert Fabrics",20,{{4339,8},{4236,2}},248708},
 {"Expert Ingots",20,{{3860,20},{3859,15},{3577,10}},248709},
 {"Expert Parts",20,{{4387,8},{10559,5},{10560,12},{10561,5}},248710},
 {"Earthly Artisan Herbs",35,{{13464,10},{8838,20},{8839,10},{8845,10},{8846,10}},248695},
 {"Flowering Artisan Herbs",35,{{13463,20},{13465,20},{13466,20},{13467,20}},248696},
 {"Artisan Ore",35,{{7911,10},{10620,20},{11370,20}},248697},
 {"Artisan Textiles",35,{{14047,40},{4304,20},{8170,20}},248698},
 {"Artisan Curiosities",35,{{11176,20},{11175,4},{14343,6},{14344,2}},248699},
 {"Artisan Fabrics",35,{{14048,8},{8172,2}},248711},
 {"Artisan Ingots",35,{{11371,2},{6037,10},{12359,20}},248712},
 {"Artisan Parts",35,{{15994,5},{18631,5},{16000,2}},248713},
}
local byID,byName,inputs={},{},{}
local function clean(s)
 if type(s)~="string" then return "" end
 return (s:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r",""):lower():gsub("[^%a]",""))
end
for _,r in ipairs(F.crates) do
 byID[r[4]]=r;byName[clean("Waylaid Crate: "..r[1])]=r
 for _,v in ipairs(r[3]) do inputs[v[1]]=true end
end
local function linkID(link)
 if type(link)=="string" then return tonumber(link:match("item:(%d+)")) end
end
local function fromName(name,link)
 if not name and not link then return end
 return byName[clean(name)] or byName[clean(type(link)=="string" and link:match("%[(.-)%]"))]
end
-- Some unlabelled crate links expose their exact title only in the tooltip.
-- Never guess the tier from quality or from the player's profession.
local function tooltipRow(bag,slot)
 local data=F.safe(C_TooltipInfo and C_TooltipInfo.GetBagItem,bag,slot)
 for _,line in ipairs(data and data.lines or {}) do
  local r=fromName(line.leftText)
  if r then return r end
 end
end
local function amount(id)
 local n=F.count(id)
 if type(n)=="number" and n>=0 then return n end
end
function F.crateInventory()
 local c=C_Container or {}
 local slots=c.GetContainerNumSlots or GetContainerNumSlots
 local info=c.GetContainerItemInfo or GetContainerItemInfo
 local itemID=c.GetContainerItemID or GetContainerItemID
 local itemLink=c.GetContainerItemLink or GetContainerItemLink
 local items,counts={},{}
 local bags={total=0,unidentified=0,slots=0,counts=counts}
 local last=math.min(5,math.max(4,NUM_BAG_SLOTS or 4,Enum and Enum.BagIndex and Enum.BagIndex.ReagentBag or 5))
 for bag=0,last do
  local n=F.safe(slots,bag)
  if type(n)=="number" and n>0 then
   bags.slots=bags.slots+n
   for slot=1,n do
    local it,legacyN=F.safe(info,bag,slot)
    local obj=type(it)=="table" and it or nil
    local id=obj and obj.itemID or F.safe(itemID,bag,slot)
    local link=obj and obj.hyperlink
    if not id and not link then link=F.safe(itemLink,bag,slot) end
    id=id or linkID(link)
    local name=obj and obj.itemName
    local stack=obj and obj.stackCount or legacyN
    if type(stack)~="number" or stack<1 then stack=1 end
    if id and inputs[id] then counts[id]=(counts[id] or 0)+stack end
    local row=byID[id] or fromName(name,link)
    if not row and (id==248549 or clean(name):find("^waylaidcrate")) then
     row=tooltipRow(bag,slot)
     if not row then bags.unidentified=bags.unidentified+stack end
    end
    if row then
     local z=items[row] or {n=0,id=id or row[4]}
     z.n=z.n+stack;items[row]=z
    end
   end
  end
 end
 -- Reconcile the independent totals, never add the same inventory twice.
 for _,row in ipairs(F.crates) do
  local z=items[row]
  local n=amount(row[4])
  if n and n>0 and (not z or z.n<n) then z={id=row[4],n=n};items[row]=z end
  if z then bags.total=bags.total+z.n end
 end
 return items,bags
end
local function countIn(bags,id)
 local n=amount(id)
 local slots=bags and bags.counts[id]
 if slots then return math.max(n or 0,slots) end
 if n~=nil then return n end
 if bags and bags.slots>0 then return 0 end
end
local function queueInfo()
 if next(F.tradeDB().queue) then return F.tradeQueue(F.tradeContext()) end
 return {cash=0,hold=F.db.plan and F.db.plan.hold or {}}
end
-- A shortcut is safe only when a whole labelled crate and an entire
-- unreserved bundle can both be confirmed. No AH query is needed.
function F.readyCrate()
 local q
 for _,row in ipairs(F.crates) do
  if (amount(row[4]) or 0)>0 then
   q=q or queueInfo()
   if q.unverified or q.unknownBags or not q.hold then return end
   for _,bundle in ipairs(row[3]) do
    local id,n=bundle[1],bundle[2]
    local have=amount(id)
    if have and have-(q.hold[id] or 0)>=n then return row end
   end
  end
 end
end
-- A saved quote is an estimate only. A complete live book has priority.
local function ask(id)
 local price,live=F.deskAsk(id)
 if price then return price,live and "AH" or "cache" end
 local api=Auctionator and Auctionator.API and Auctionator.API.v1
 local age=F.safe(api and api.GetAuctionAgeByItemID,"FORGE",id)
 if type(age)=="number" and age>0 then return F.quote(id),"old" end
end
-- Each additional full bundle consumes available unreserved units first.
-- Marginal spend never decreases, so the cheapest next bundle is optimal
-- for fixed unit quotes and independent, distinct alternative materials.
function F.fillPlan(crate,n,hold,mode,bags)
 hold=hold or {};mode=mode or "cash"
 local t={list={},cash=0,value=0,missing=0,buy={},allocated=0}
 for _,r in ipairs(crate[3]) do
  local id,k=r[1],r[2]
  local have=countIn(bags,id)
  local price,source=ask(id)
  local a={id=id,k=k,name=F.materials[id] or ("Item "..id),have=have,free=have and math.max(0,have-(hold[id] or 0)),p=price,source=source,n=0,buy=0}
  a.need=a.free and math.max(0,k-a.free)
  a.spend=a.need and (a.need==0 and 0 or price and a.need*price)
  a.full=price and k*price
  if source=="old" and price then t.old=true end
  if a.free and a.free<have then t.reserved=true end
  if not a.p or not a.free then t.missing=t.missing+1 end
  t.list[#t.list+1]=a
 end
 for j=1,n do
  local best,score,buy
  for _,a in ipairs(t.list) do
   if a.free then
    local miss=math.max(0,(a.n+1)*a.k-a.free)-a.buy
    local cost=mode=="value" and a.p and a.k*a.p or mode~="value" and (miss==0 and 0 or a.p and miss*a.p)
    if cost and (not best or cost<score or cost==score and (a.p or math.huge)*a.k<(best.p or math.huge)*best.k) then
     best,score,buy=a,cost,miss
    end
   end
  end
  if not best then break end
  best.n=best.n+1;best.buy=best.buy+buy;t.allocated=j
  t.cash=t.cash+(best.p or 0)*buy
  t.value=t.value and best.p and t.value+best.k*best.p
 end
 if t.allocated<n then t.cash=nil;t.value=nil end
 t.forgone=t.value and 0
 if t.forgone then
  for _,a in ipairs(t.list) do
   if a.n>0 then t.forgone=t.forgone+math.floor((a.k*a.n-a.buy)*a.p*(100-F.db.options.fee)/100) end
  end
 end
 for _,a in ipairs(t.list) do
  if a.n>0 then t.chosen=(t.chosen or 0)+1;t.pick=t.pick or a end
  if a.buy>0 then t.buy[#t.buy+1]={id=a.id,name=a.name,n=a.buy,source="AH"} end
 end
 return t
end
local function cost(v)
 if v==nil then return "No price" end
 if v==0 then return "Ready" end
 return F.money(v)
end
local function summary(t)
 if not t.cash then return "Check prices" end
 if t.chosen==1 then return (t.pick.k*t.pick.n).." x "..t.pick.name end
 return "Mix "..t.chosen.." bundles"
end
local function compare(a,b)
 local x,y=a.spend or math.huge,b.spend or math.huge
 if x~=y then return x<y end
 x,y=a.full or math.huge,b.full or math.huge
 if x~=y then return x<y end
 return a.name<b.name
end
-- One unobtrusive line on the standard item tooltip, for one crate.
function F.crateTip(tip,data)
 if not F.db or tip~=GameTooltip or not tip.AddLine then return end
 local name,link=F.safe(tip.GetItem,tip)
 local row=byID[linkID(link)] or byID[data and data.id] or fromName(name,link)
 if not row then return end
 local q=queueInfo()
 local _,bags=F.crateInventory()
 local t=F.fillPlan(row,1,q.hold,"cash",bags)
 if t.cash then
  tip:AddLine("Hugin   "..summary(t).."   ·   "..cost(t.cash)..(t.old and "  (saved)" or t.missing>0 and "  (partial prices)" or ""),1,.80,.41,true)
 end
end
function F.crateUI(ui)
 local act,txt,go,refresh=ui.action,ui.tiny,ui.go,ui.refresh
 local current,qty,note,mode,track=nil,1,nil,"cash",false
 local catalogue=false
 F.openCrate=function(row,n,follow)
  current=row;qty=math.max(1,math.min(99,n or 1));note=nil;mode="cash";track=follow;go("Fill")
 end
 F.resetCrates=function() catalogue=false end
 ui.draw.Crates=function()
  local owned,bags=F.crateInventory()
  local q=queueInfo()
  local rows={}
  local all=catalogue or bags.total==0
  for _,r in ipairs(F.crates) do
   local n=owned[r] and owned[r].n or 0
   if n>0 or all then rows[#rows+1]={r=r,n=n} end
  end
  table.sort(rows,function(a,b) if a.n~=b.n then return a.n>b.n end;return a.r[4]<b.r[4] end)
  txt(7,8,390,bags.total.." in bags    ·    "..(all and "All crate types" or "Your crates"),ui.gold)
  if bags.total>0 then
   act(425,6,169,all and "In bags" or "All types",function() catalogue=not catalogue;ui.first();refresh() end)
  end
  local info=bags.unidentified>0 and (bags.unidentified.." unlabelled. Check the crate tooltip for its type.") or
   bags.total==0 and "No labelled crates detected. Showing estimates for one of each." or
   "Click a crate for all options. Cost covers missing materials only."
  txt(7,39,585,info,ui.gray,nil,32)
  txt(7,75,199,"Crate",ui.gold);txt(210,75,56,"Qty",ui.gold);txt(267,75,208,"Best known fill",ui.gold);txt(476,75,120,"Buy cost",ui.gold)
  if ui.offset()>#rows then ui.first() end
  for i=0,5 do
   local a=rows[ui.offset()+i]
   if a then
    local y=102+i*40
    local t=F.fillPlan(a.r,math.max(1,a.n),q.hold,"cash",bags)
    local b=act(7,y,199,a.r[1],function() F.openCrate(a.r,a.n,a.n>0) end,a.n>0)
    b.t:SetJustifyH("LEFT")
    txt(210,y,56,a.n>0 and a.n or "—",ui.paper,nil,33)
    txt(267,y,208,summary(t),a.n>0 and ui.paper or ui.gray,nil,33)
    txt(476,y,123,cost(t.cash)..(t.cash and t.cash>0 and (t.missing>0 or t.old) and "*" or ""),t.cash==0 and ui.green or t.cash and ui.gold or ui.gray,nil,33)
   end
  end
  ui.pager(#rows,6,358)
  txt(95,356,398,"* Incomplete or older prices. Check listings.",ui.gray,nil,37)
 end
 ui.draw.Fill=function()
  local r=current
  local stock,bags=F.crateInventory()
  local owned=stock[r] and stock[r].n or 0
  if track then qty=math.max(1,math.min(99,owned)) end
  local q=queueInfo()
  local t=F.fillPlan(r,qty,q.hold,mode,bags)
  table.sort(t.list,compare)
  local function change(n) track=false;qty=math.max(1,math.min(99,qty+n));note=nil;refresh() end
  txt(7,8,316,r[1].."    x "..qty,ui.gold,nil,32)
  act(329,6,47,"-",function() change(-1) end)
  act(380,6,47,"+",function() change(1) end)
  act(432,6,162,mode=="cash" and "Spend less" or "Lowest value",function() mode=mode=="cash" and "value" or "cash";note=nil;refresh() end,true)
  local total=t.cash and (t.cash==0 and "Ready to fill" or "Buy for "..F.money(t.cash)) or "Prices missing"
  txt(7,43,589,(owned<qty and "Preview   ·   " or "")..total..(t.cash and "   /   "..summary(t) or ""),t.cash==0 and ui.green or ui.gold,nil,35)
  for _,c in ipairs({{7,225,"Bundle for one"},{233,72,"Free"},{306,74,"Need"},{381,117,"Cost for one"},{500,99,"Plan"}}) do txt(c[1],81,c[2],c[3],ui.gray) end
  local search={}
  for i,a in ipairs(t.list) do
   local y=107+(i-1)*34
   local b=act(7,y,224,a.k.." x "..a.name,function() ui.price(a.id,a.name) end,a.n>0)
   b.t:SetJustifyH("LEFT");ui.tooltip(b,a.id)
   txt(233,y+4,72,a.free or "?",ui.paper)
   txt(306,y+4,74,a.need or "?",ui.paper)
   txt(381,y,117,cost(a.spend),a.spend==0 and ui.green or a.spend and ui.paper or ui.gray,nil,32)
   txt(500,y,99,a.n>0 and (a.n.." x fill") or "—",a.n>0 and ui.green or ui.gray,nil,32)
   if not a.p or a.source=="old" then search[#search+1]={id=a.id,name=a.name,source="AH"} end
  end
  if note and #search==0 and #t.buy==0 then note=nil end
  local left=q.cash and t.cash and F.spendable()-q.cash-t.cash
  local buy={}
  for _,a in ipairs(t.buy) do buy[#buy+1]=a.n.." x "..a.name end
  local line=t.allocated<qty and "Check prices to compare the remaining options." or #buy>0 and "Buy   "..table.concat(buy,"  ·  ") or t.cash and "Everything needed is in your bags." or "Check prices to compare the remaining options."
  local why=UnitLevel("player")<r[2] and "Requires level "..r[2] or
   (q.unverified or q.unknownBags) and "Check your crafting queue first." or
   left and left<0 and "Over budget by "..F.money(-left) or
   t.missing>0 and "Some prices missing. Only known costs are compared." or
   t.old and "Includes older Auctionator quotes. Check current prices." or
   "Full material value   "..F.money(t.value)..(t.reserved and "   ·   Reserved stock excluded" or "   ·   AH estimates")
  txt(7,279,588,line,ui.paper,nil,35)
  txt(7,315,588,note or why,ui.gray,nil,34)
  act(7,356,175,"All crates",function() ui.first();go("Crates") end)
  act(185,356,189,"Owned: "..owned,function() track=true;note=nil;refresh() end)
  if #search>0 or #t.buy>0 then
   act(379,356,214,#search>0 and "Check prices" or "Search missing",function()
    note=F.searchAuction(#search>0 and search or t.buy);refresh()
   end,true)
  end
 end
end
