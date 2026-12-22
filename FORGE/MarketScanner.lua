local _,F=...
-- Single read-only query queue. WoW has shared AH result buffers; yield to
-- player/other addon searches or transactions. Never bypass server readiness.
local floor,min,max=math.floor,math.min,math.max
local function clock() return F.safe(GetServerTime) or time() end
local open,ticker,job,inside=false,nil,nil,false
local hooks,api
local paused,lastExternal,lastCall,lastRound,lastKeys,lastOwned,lastExact=0,-math.huge,-math.huge,0,0,0,0
local sent,seen,checked,known,manual={}, {}, {}, {}, {}
local status,roundCount,roundAt="Open the AH.",0,0
local serial,depths,errors,lastDisplay=0,0,0,0
local function capable()
 local a=C_AuctionHouse
 return a and type(hooksecurefunc)=="function" and type(a.IsThrottledMessageSystemReady)=="function"
  and type(a.SendBrowseQuery)=="function" and type(a.GetBrowseResults)=="function"
  and type(a.HasFullBrowseResults)=="function" and type(a.SendSearchQuery)=="function"
end
F.nativeAvailable=capable
function F.nativeIsOpen() return open end
local function enabled() return open and F.db and (F.desk().auto or #manual>0 or job and job.manual) end
local function changed(done) if F.refreshDesk then F.refreshDesk(done) end end
local function abandon(message,delay)
 job=nil;status=message;paused=max(paused,GetTime()+(delay or 12));errors=errors+1
end
local function external(k)
 if not open or inside then return end
 -- Other queries invalidate our association with result events, even for the same key.
 job=nil;manual={};lastExternal=GetTime();paused=max(paused,GetTime()+30)
 status="Paused for your AH activity (30s)."
 if k=="PlaceBid" or k=="StartCommoditiesPurchase" or k=="ConfirmCommoditiesPurchase" or
    k=="PostItem" or k=="PostCommodity" or k=="CancelAuction" then
  paused=max(paused,GetTime()+45)
  if F.invalidateBooks then F.invalidateBooks() end
  if F.scoutForgetLive then F.scoutForgetLive() end
 end
end
local function install()
 if api~=C_AuctionHouse then api=C_AuctionHouse;hooks={} end
 local all=true
 for _,k in ipairs({"SendBrowseQuery","SearchForItemKeys","SendSearchQuery","SendSellSearchQuery",
  "RequestMoreBrowseResults","RequestMoreCommoditySearchResults","RequestMoreItemSearchResults",
  "ReplicateItems","QueryOwnedAuctions","QueryBids","SearchForFavorites","RefreshSearchResults",
  "PlaceBid","StartCommoditiesPurchase","ConfirmCommoditiesPurchase","CancelCommoditiesPurchase",
  "PostItem","PostCommodity","CancelAuction","ConfirmPostItem","ConfirmPostCommodity"}) do
  if type(api[k])=="function" and not hooks[k] then
   local key=k
   hooks[k]=pcall(hooksecurefunc,api,k,function() external(key) end)
  end
  if type(api[k])=="function" and not hooks[k] then all=false end
 end
 return all
end
local function keyCopy(k)
 if type(k)~="table" or type(k.itemID)~="number" or k.itemID<=0 then return end
 return {itemID=k.itemID,itemLevel=k.itemLevel or 0,itemSuffix=k.itemSuffix or 0,battlePetSpeciesID=k.battlePetSpeciesID or 0}
end
local function plain(k)
 return k and k.itemLevel==0 and k.itemSuffix==0 and k.battlePetSpeciesID==0
end
local function equal(a,b)
 local k=keyCopy(b)
 return k and a.itemID==k.itemID and a.itemLevel==k.itemLevel and a.itemSuffix==k.itemSuffix and a.battlePetSpeciesID==k.battlePetSpeciesID
end
local function sortPrice() return {{sortOrder=Enum and Enum.AuctionHouseSortOrder and Enum.AuctionHouseSortOrder.Price or 0,reverseSort=false}} end
local function pruneCalls()
 local t=GetTime()
 while sent[1] and t-sent[1]>=60 do table.remove(sent,1) end
end
local function canSend()
 local t=GetTime()
 pruneCalls()
 if t-lastCall<1.25 or #sent>=45 or not F.safe(api.IsThrottledMessageSystemReady) then return false end
 return true
end
local function send(k,...)
 if not canSend() then return false end
 local fn=api[k]
 if type(fn)~="function" then abandon("AH method unavailable: "..k,30);return false end
 lastCall=GetTime();sent[#sent+1]=lastCall
 if job then job.wait=lastCall;job.page=nil end
 inside=true;local ok,result=pcall(fn,...);inside=false
 if not ok then abandon("AH request failed ("..k.."). Retrying later.",30);return false end
 return true,result
end
local bagIDs,bagAt={},nil
local function bagCandidates()
 local now=GetTime()
 if not bagAt or now<bagAt or now-bagAt>=15 then
  bagIDs=F.sellableBagIDs and F.sellableBagIDs() or {};bagAt=now
 end
 return bagIDs
end
-- Session-local personal watch priorities. These are discovery hints, not buys.
local smartRows,smartScores,smartAt={},{},nil
function F.smartWatchCandidates()
 local now=GetTime()
 if smartAt and now>=smartAt and now-smartAt<30 then return smartRows,smartScores end
 local scores,profScores={},{}
 local function add(id,points)
  if type(id)=="number" and id>0 and id==floor(id) then scores[id]=min(30,(scores[id] or 0)+points) end
 end
 local function recipe(r,p)
  if not r then return end
  add(r[5],p)
  for id in pairs(r[8] or {}) do add(id,p) end
 end
 for id in pairs(bagCandidates()) do add(id,25) end
 local db=F.tradeDB()
 for id in pairs(F.db.plan and F.db.plan.hold or {}) do add(id,20) end
 for spell,n in pairs(db.queue or {}) do if n>0 then recipe(F.bySpell[spell],20) end end
 for _,prof in ipairs(F.myBooks()) do
  for _,r in ipairs(F.byProf[prof] or {}) do
   if F.learned(r)==true then
    if r[5] and r[5]>0 then profScores[r[5]]=min(10,(profScores[r[5]] or 0)+3) end
    for id in pairs(r[8] or {}) do profScores[id]=min(10,(profScores[id] or 0)+3) end
   end
  end
 end
 for id,p in pairs(profScores) do add(id,p) end
 local d=F.desk()
 for id,p in pairs(d.positions or {}) do if p.qty>0 then add(id,20) end end
 local t=clock()
 for _,r in ipairs(d.log or {}) do
  if type(r.at)=="number" and t>=r.at and t-r.at<30*86400 then add(r.id,8) end
 end
 local rows={}
 for id,score in pairs(scores) do
  -- Bag candidates already have their own quota; do not crowd out other signals.
  if not bagCandidates()[id] then rows[#rows+1]={id=id,score=score} end
 end
 table.sort(rows,function(a,b) return a.score==b.score and a.id<b.id or a.score>b.score end)
 smartRows,smartScores={},{}
 for i=1,min(#rows,40) do local r=rows[i];smartRows[i]=r;smartScores[r.id]=r.score end
 smartAt=now
 return smartRows,smartScores
end
local function worth(id,r)
 local p=r.p
 local ref,n,days=F.scoutReference(id)
 if not ref then ref=F.pastAsk(id) end
 local target=F.tradeDB().targets[id]
 local watch=(F.db.watch or {})[id]
 local budget=F.spendable()*F.tradeDB().budget/100
 local bag=bagCandidates()[id]
 local _,smart=F.smartWatchCandidates()
 local personal=smart[id]
 if r.own or r.ambiguous then return 0,nil,ref end
 if p>budget then return bag and 25 or 0,nil,ref end
 local gain=ref and floor(ref*(100-F.db.options.fee)/100)-p
 local demand,adequate=F.scoutDemand(id)
 if not adequate then demand=nil end
 local score=(bag and 25 or 0)+(watch and 20 or 0)+(personal and min(15,personal) or 0)+(F.scoutSeeds[id] and 5 or 0)+min(15,(demand or 0)/2)
 if gain and gain>=F.minFlip() and gain>=p*.10 then
  score=score+35+min(35,100*gain/p)+min(15,gain/1000)
 elseif target and p<=target then score=score+50
 else gain=nil end
 if not bag and not gain and not watch and not personal and not F.scoutSeeds[id] and not demand and not (target and p<=target) then score=0 end
 return score,gain,ref
end
local function candidateRows()
 local list={}
 for id,r in pairs(known) do
  if r.score and r.score>0 and not r.own and not r.ambiguous and
     clock()-r.at<=300 then list[#list+1]=r end
 end
 table.sort(list,function(a,b)
  if a.score~=b.score then return a.score>b.score end
  return a.key.itemID<b.key.itemID
 end)
 return list
end
function F.nativeHotlist()
 local result={}
 for i,r in ipairs(candidateRows()) do if i<=100 then result[r.key.itemID]=r.score end end
 return result
end
local function publish(rows,complete,isKeys,token)
 local now=clock()
 local hints={}
 local candidates={}
 local ids={};for id in pairs(rows) do ids[#ids+1]=id end
 local index=1
 local function step()
 if job~=token or not open or (not F.desk().auto and not token.manual) or InCombatLockdown() then
  if job==token then job=nil end
  return
 end
 local stop=min(index+249,#ids)
 for i=index,stop do
  local id=ids[i];local r=rows[id]
  r.at=now
  if r.ambiguous or r.own then F.recheckQuote(id,nil,now)
  else
   local score,gain,ref=worth(id,r);r.score=score;r.gain=gain;r.ref=ref
   if gain and gain>0 then candidates[#candidates+1]=r end
   F.recheckQuote(id,r.p,now)
  end
 end
 index=stop+1
 if index<=#ids then
  status="Comparing market prices · "..stop.." / "..#ids
  C_Timer.After(.015,step);return
 end
 job=nil
 table.sort(candidates,function(a,b)
  if a.score~=b.score then return a.score>b.score end
  return a.key.itemID<b.key.itemID
 end)
 for i=1,min(#candidates,100) do
  local r=candidates[i]
  hints[r.key.itemID]={p=r.p,base=r.ref,browse=true,untilTime=now+120}
 end
 F.scoutObserve(rows,complete and not isKeys)
 if complete and not isKeys then
  known=rows;roundCount=0;for _,r in pairs(rows) do if not r.ambiguous and not r.own then roundCount=roundCount+1 end end
  roundAt=now;lastRound=GetTime()
  local d=F.desk();d.last=now;d.count=roundCount
  F.publishScreen(hints,roundCount,false)
  local prices={}
  for id in pairs(F.tradeDB().targets) do
   local r=rows[id];if r and not r.own and not r.ambiguous then prices[id]=r.p end
  end
  if F.nativeTargetAlerts then F.nativeTargetAlerts(prices) end
  if F.scanNotices then F.scanNotices(prices) end
  status="Browse complete · "..roundCount.." prices";changed(true)
 else
  for id,r in pairs(rows) do known[id]=r end
  -- Refresh individual prices and invalidate any old hint for a changed key.
  if F.mergeNativeScreen then F.mergeNativeScreen(hints,rows,roundCount) end
  status="Watchlist updated";changed()
 end
 end
 step()
end
local function collect(rows)
 if type(rows)~="table" then return false end
 for i=1,#rows do
  local v=rows[i]
  local k=type(v)=="table" and keyCopy(v.itemKey)
  if k and (job.kind~="keys" or job.requested[k.itemID] and equal(job.requested[k.itemID],k)) then
   local id=k.itemID
   -- Avoid merging gear/variants; discovery prioritizes fungible base keys.
   if not plain(k) then job.variants[id]=true end
   if plain(k) and not job.variants[id] and type(v.minPrice)=="number" and v.minPrice>0 and v.containsOwnerItem==false then
    local old=job.rows[id]
    if not old then
     if job.count>=12000 then return false end
     job.count=job.count+1
     local info=F.safe(api.GetItemKeyInfo,k)
     job.rows[id]={key=k,p=v.minPrice,qty=v.totalQuantity,commodity=info and info.isCommodity==true,
      ambiguous=info and (info.isEquipment or info.isPet) or false}
    elseif not old.ambiguous then
     old.p=min(old.p,v.minPrice)
    end
   elseif plain(k) and v.containsOwnerItem~=false then
    job.rows[id]={key=k,p=type(v.minPrice)=="number" and v.minPrice or 0,own=true,ambiguous=true}
   elseif job.rows[id] then job.rows[id].ambiguous=true
   end
  elseif k and job.kind=="keys" then
   -- A response containing a different requested key cannot be attributed.
   return false
  end
 end
 return true
end
local function finishBrowse()
 local t=job
 if t.count==0 then abandon("No usable browse prices. Retrying later.",30);changed();return end
 local isKeys=t.kind=="keys";t.kind="evaluate";t.wait=nil;t.page=nil
 publish(t.rows,true,isKeys,t)
end
local function finishExact(key,commodity)
 local t=job;job=nil
 local b=F.captureBook(key,commodity)
 checked[t.key.itemID]=clock()
 local complete=b and not b.partial and not b.unknown
 if complete then depths=depths+1 else errors=errors+1 end
 lastExact=GetTime()
 if t.manual then paused=max(paused,GetTime()+25) end
 status=complete and ("Checked "..(F.materials[t.key.itemID] or "item "..t.key.itemID).." · verify in AH before buying") or "Exact check incomplete or ambiguous. No trade confirmed."
 changed()
end
function F.nativeEvent(e,key)
 if not open then return false end
 if e=="AUCTION_HOUSE_BROWSE_FAILURE" or e=="AUCTION_HOUSE_SHOW_ERROR" or e=="AUCTION_HOUSE_DISABLED" or e=="AUCTION_HOUSE_THROTTLED_MESSAGE_DROPPED" then
  abandon("AH rejected a query. Cooling down.",30);changed();return true
 end
 if not job or job.kind=="evaluate" then return false end
 if job.kind=="browse" or job.kind=="keys" then
  if e~="AUCTION_HOUSE_BROWSE_RESULTS_UPDATED" and e~="AUCTION_HOUSE_BROWSE_RESULTS_ADDED" then return false end
  if not job.wait then return true end
  local rows=e=="AUCTION_HOUSE_BROWSE_RESULTS_ADDED" and key or F.safe(api.GetBrowseResults)
  if not collect(rows) then abandon("Incomplete or displaced browse. Retrying later.",30);changed();return true end
  job.wait=nil
  if F.safe(api.HasFullBrowseResults)==true then finishBrowse()
  else job.page="RequestMoreBrowseResults";status="Reading market · "..job.count.." prices";job.pages=job.pages+1 end
  return true
 elseif job.kind=="owned" and e=="OWNED_AUCTIONS_UPDATED" then
  job=nil;F.captureOwned();lastOwned=GetTime();changed();return true
 elseif job.kind=="exact" then
  local c=e=="COMMODITY_SEARCH_RESULTS_UPDATED" or e=="COMMODITY_SEARCH_RESULTS_ADDED"
  if not c and e~="ITEM_SEARCH_RESULTS_UPDATED" and e~="ITEM_SEARCH_RESULTS_ADDED" then return false end
  if (c and key~=job.key.itemID) or (not c and not equal(job.key,key)) then return false end
  if not job.wait then return true end
  local kind=c and "Commodity" or "Item"
  job.wait=nil
  if F.safe(api["HasFull"..kind.."SearchResults"],key)==true then finishExact(key,c)
  else job.page="RequestMore"..kind.."SearchResults";job.pageKey=key;job.pages=job.pages+1 end
  return true
 end
 return false
end
local function start(kind,k,requested,isManual)
 job={kind=kind,key=k,requested=requested,rows={},variants={},count=0,pages=0,at=GetTime(),manual=isManual}
 if kind=="browse" then status="Scanning market…";send("SendBrowseQuery",{searchString="",sorts=sortPrice(),filters={}})
 elseif kind=="keys" then
  local keys={};for _,v in pairs(requested) do keys[#keys+1]=v end
  status="Scanning watchlist…";send("SearchForItemKeys",keys,sortPrice());lastKeys=GetTime()
 elseif kind=="owned" then status="Checking own auctions…";send("QueryOwnedAuctions",{})
 else status="Checking item "..k.itemID.."…";send("SendSearchQuery",k,sortPrice(),true) end
end
local function pickExact()
 local list=candidateRows()
 local now=clock()
 local best
 serial=serial+1
 -- Every third check explores the least recently checked affordable seed.
 -- Other checks prefer discounts, personal watch and demand.
 for _,r in ipairs(list) do
  local id=r.key.itemID
  local dt=now-(checked[id] or 0)
  if dt>=120 then
   local weight=(serial%3==0 and min(dt,864000) or r.score*1000+min(dt,3600))
   if not best or weight>best.weight then best={r=r,weight=weight} end
  end
 end
 return best and best.r.key
end
local function pickKeys()
 local requested={}
 local n=0
 local list=candidateRows()
 -- Use existing key batches, reserving at most 15 slots for bag candidates.
 for id in pairs(bagCandidates()) do
  if n<15 and clock()-(seen[id] or 0)>=25 then
   requested[id]=known[id] and not known[id].ambiguous and known[id].key or keyCopy({itemID=id})
   seen[id]=clock();n=n+1
  end
 end
 for id in pairs(F.db.watch or {}) do
  if n<50 and not requested[id] and clock()-(seen[id] or 0)>=25 then
   requested[id]=known[id] and not known[id].ambiguous and known[id].key or keyCopy({itemID=id})
   seen[id]=clock();n=n+1
  end
 end
 local smartCount=0
 for _,r in ipairs(F.smartWatchCandidates()) do
  local id=r.id
  if n<50 and smartCount<10 and not requested[id] and clock()-(seen[id] or 0)>=25 then
   requested[id]=known[id] and not known[id].ambiguous and known[id].key or keyCopy({itemID=id})
   seen[id]=clock();n=n+1;smartCount=smartCount+1
  end
 end
 for _,r in ipairs(list) do
  local id=r.key.itemID
  if n<50 and not requested[id] and clock()-(seen[id] or 0)>=25 then
   requested[id]=r.key;seen[id]=clock();n=n+1
  end
 end
 -- Explicit watchlist and seeds work before any broad scan is available.
 for _,set in ipairs({F.db.watch or {},F.scoutSeeds}) do
  for id in pairs(set) do
   if n<50 and not requested[id] and clock()-(seen[id] or 0)>=25 then
    requested[id]=known[id] and not known[id].ambiguous and known[id].key or keyCopy({itemID=id})
    seen[id]=clock();n=n+1
   end
  end
 end
 if n>0 then return requested end
end
function F.nativeTick()
 if not open or not F.db then return end
 -- Redraw expiry even when auto scan is off; this sends no AH request.
 if GetTime()-lastDisplay>=10 and not InCombatLockdown() then lastDisplay=GetTime();changed() end
 if not enabled() then job=nil;status="Auto scan off.";return end
 if InCombatLockdown() then job=nil;status="Paused in combat.";return end
 if not capable() or not install() then status="Native scan unavailable; use manual AH.";return end
 if F.scannerExternalBusy and F.scannerExternalBusy() then status="Waiting for Auctionator.";return end
 local t=GetTime()
 if t-lastExternal<3 or t<paused and #manual==0 then return end
 local ah=AuctionHouseFrame
 local function visible(f) return f and F.safe(f.IsVisible or f.IsShown,f) end
 -- Avoid altering the native result view while the player is posting or
 -- has a text field focused. AFK at the main Buy list remains supported.
 if ah and (visible(ah.SellFrame) or visible(ah.AuctionsFrame)) or F.safe(GetCurrentKeyBoardFocus) then
  status="Paused for AH interaction.";return
 end
 local quote=F.safe(api.GetQuoteDurationRemaining)
 if type(quote)=="number" and quote>0 then status="Waiting for your purchase quote.";return end
 if job then
  if (job.wait and t-job.wait>10) or t-job.at>90 or job.pages>40 then abandon("AH query timed out or truncated. No result assumed.",30);changed();return end
  if job.page and canSend() then
   if job.pageKey then send(job.page,job.pageKey) else send(job.page) end
  end
  return
 end
 if not canSend() then return end
 if #manual>0 then local k=table.remove(manual,1);start("exact",k,nil,true);return end
 if not F.desk().auto then return end
 if lastOwned==0 or t-lastOwned>=180 then
  if type(api.QueryOwnedAuctions)=="function" and type(api.HasFullOwnedAuctionResults)=="function" then lastOwned=t;start("owned");return end
 end
 if lastRound==0 or t-lastRound>=60 then
  -- Avoid starving watchlist if first broad request fails repeatedly.
  lastRound=t;start("browse");return
 end
 if type(api.SearchForItemKeys)=="function" and (lastKeys==0 or t-lastKeys>=15) then
  local keys=pickKeys()
  if keys then start("keys",nil,keys);return end
 end
 if t-lastExact>=5 then
  local k=pickExact()
  if k then checked[k.itemID]=clock();lastExact=t;start("exact",k);return end
 end
 status="Monitoring · "..roundCount.." market prices · "..depths.." exact checks"
end
function F.nativeSession(on)
 if ticker then ticker:Cancel();ticker=nil end
 bagIDs={};bagAt=nil;smartAt=nil;smartRows={};smartScores={}
 open=on;job=nil;manual={};known={};seen={};checked={};lastRound=0;lastKeys=0;lastOwned=0;lastExact=0
 roundCount=0;roundAt=0;depths=0;errors=0;lastDisplay=GetTime();paused=GetTime()+4
 if not on then
  F.scoutForgetLive();if F.invalidateBooks then F.invalidateBooks() end
  status="AH closed.";return
 end
 if not capable() or not install() then status="Native scanner unavailable.";return end
 status="Ready · turn on Auto scan to monitor"
 if C_Timer.NewTicker then ticker=C_Timer.NewTicker(.5,F.nativeTick) end
end
function F.nativeCheck(rows)
 if not open or not capable() then return end
 if InCombatLockdown() then return "Wait until combat ends." end
 if not install() then return "Native scanner unavailable. Search in the AH." end
 manual={}
 for _,v in ipairs(rows) do
  local id=v.id
  local k=id and (known[id] and known[id].key or keyCopy({itemID=id}))
  if plain(k) and #manual<20 then manual[#manual+1]=k end
 end
 if #manual==0 then return "No supported item key. Search manually in the AH." end
 local n=#manual
 F.nativeTick()
 return "Queued "..n.." exact checks. Review manually in the AH."
end
function F.nativeStatus()
 if not open then return "AH closed." end
 if not F.desk().auto and #manual==0 and not (job and job.manual) then return "Auto scan off. Turn on to monitor." end
 if GetTime()<paused and #manual==0 and not job then return status.." · "..math.ceil(paused-GetTime()).."s" end
 if job and GetTime()-lastCall>1.5 and not F.safe(api.IsThrottledMessageSystemReady) then return "Waiting for AH throttle…" end
 return status
end
function F.nativeStats()
 pruneCalls()
 return {prices=roundCount,checked=depths,at=roundAt,requests=#sent,errors=errors}
end
