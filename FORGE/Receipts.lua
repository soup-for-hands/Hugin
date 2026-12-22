local _,F=...
local day=86400
local function clock() return F.safe(GetServerTime) or time() end
local function ledger()
 local t=F.tradeDB()
 t.receipts=t.receipts or {}
 return t.receipts
end
local function invoice(i,now)
 local _,_,_,_,cash,_,left,_,_,returned=GetInboxHeaderInfo(i)
 if returned then return end
 if not cash or cash<=0 or not left or left<=0 then return end
 local kind,name,_,bid,_,deposit,cut,_,_,_,qty=GetInboxInvoiceInfo(i)
 if kind~="seller" or type(name)~="string" or name=="" or type(bid)~="number" or bid<=0 then return end
 if type(cut)~="number" or cut<0 or cut>bid then return end
 if type(qty)~="number" or qty<1 or qty~=math.floor(qty) then qty=nil end
 -- No sender, buyer, subject, body or character names enter saved data.
 return {name=name,at=now,expires=math.floor(now+left*day+.5),gross=bid,net=bid-cut,qty=qty}
end
function F.readSales()
 if InCombatLockdown() then return "Wait until combat ends." end
 if not GetInboxInvoiceInfo or not GetInboxHeaderInfo or not GetInboxNumItems then return "Invoice API unavailable." end
 local count,total=F.safe(GetInboxNumItems)
 if not count then return "Open the mailbox and try again." end
 local now=clock()
 local saved=ledger()
 local index,used={},{}
 local function bucket(r)
  local key=r.name.."|"..r.gross.."|"..r.net
  index[key]=index[key] or {}
  return index[key]
 end
 for i=#saved,1,-1 do
  local r=saved[i]
  if now-r.at>60*day then table.remove(saved,i)
  else local b=bucket(r);b[#b+1]=r end
 end
 local added,errors,new=0,0,{}
 -- Consume each match once per scan so parallel identical auctions survive.
 for i=1,count do
  local ok,r=pcall(invoice,i,now)
  if not ok then errors=errors+1
  elseif r then
   local hit,dist=nil,121
   for _,v in ipairs(bucket(r)) do
    local delta=math.abs(v.expires-r.expires)
    if not used[v] and delta<dist and (not r.qty or not v.qty or r.qty==v.qty) then hit=v;dist=delta end
   end
   if hit then used[hit]=true;hit.qty=hit.qty or r.qty
   else
    r.uid=F.ledgerID();table.insert(saved,r);added=added+1;new[#new+1]=r
   end
  end
 end
 if #saved>5000 then
  local keep={}
  for i=#saved-4999,#saved do keep[#keep+1]=saved[i] end
  F.tradeDB().receipts=keep
 end
 F.invalidateTrade()
 for _,r in ipairs(new) do F.matchNewSale(r) end
 local buys=F.importBuys and F.importBuys(count,now) or 0
 return added.." new receipts  ·  "..buys.." buys  ·  "..count.." / "..(total or count).." mails checked"..(errors>0 and "  ·  "..errors.." unreadable" or "")
end
function F.sales(days)
 local now=clock()
 local byName,list={},{}
 for _,r in ipairs(ledger()) do
  if now-r.at<days*day and now>=r.at then
   local a=byName[r.name]
   if not a then
    a={name=r.name,count=0,units=0,net=0,prices={},recent={},week=0}
    byName[r.name]=a;list[#list+1]=a
   end
   a.net=a.net+r.net;a.count=a.count+1;a.recent[#a.recent+1]=r
   if r.qty then
    a.units=a.units+r.qty
    if now-r.at<7*day then a.week=a.week+r.qty end
    a.prices[#a.prices+1]=r.net/r.qty
   end
  end
 end
 for _,a in ipairs(list) do
  table.sort(a.prices)
  local n=#a.prices
  if n>0 then a.median=math.floor((a.prices[math.ceil(n/2)]+a.prices[math.floor(n/2)+1])/2) end
  a.partial=n<a.count
 end
 table.sort(list,function(a,b) if a.net==b.net then return a.name<b.name end;return a.net>b.net end)
 return byName,list
end
local mailbox=false
local pending=false
local frame=CreateFrame("Frame")
for _,e in ipairs({"MAIL_SHOW","MAIL_CLOSED","MAIL_INBOX_UPDATE"}) do F.safe(frame.RegisterEvent,frame,e) end
local last
function F.inspectMail()
 if not mailbox then return "Open your mailbox before collecting auction mail." end
 last=F.readSales()
 return last
end
function F.mailReport() return last end
frame:SetScript("OnEvent",function(_,e)
 if e=="MAIL_CLOSED" then mailbox=false;return end
 if e=="MAIL_SHOW" then mailbox=true end
 if not mailbox or not F.db or F.tradeDB().autoSales==false or pending then return end
 if e=="MAIL_SHOW" then last=F.readSales();if F.refreshSales then F.refreshSales() end end
 pending=true
 C_Timer.After(.2,function()
  pending=false
  if mailbox and F.tradeDB().autoSales~=false then
   last=F.readSales()
   if F.refreshSales then F.refreshSales() end
  end
 end)
end)
