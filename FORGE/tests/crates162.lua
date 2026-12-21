event("PLAYER_LOGIN")
local cmd=SlashCmdList.FORGE
local ore=F.crates[2]
local ids={248682,248683,248684,248685,248702,248703,248704,248686,248687,248688,248689,248705,248706,248707,248690,248691,248692,248693,248694,248708,248709,248710,248695,248696,248697,248698,248699,248711,248712,248713}
C_Container={
 GetContainerNumSlots=function(bag) return bag==4 and #ids or 0 end,
 GetContainerItemInfo=function(bag,i) return {itemID=ids[i],itemName="Nom local",stackCount=2} end
}
C_Item.GetItemCount=function() return 0 end
local inventory,bags=F.crateInventory()
for i,r in ipairs(F.crates) do assert(inventory[r].id==ids[i] and inventory[r].n==2,r[1]) end
assert(bags.total==60)
print("PASS: 30 labelled Forever crate IDs, uncached or non-English names and stacked inventory")
local rows={
 [0]={{itemID=248683,stackCount=1},{itemID=2770,stackCount=8},{itemID=248765}},
 [1]={{hyperlink="|Hitem:248683:0|h[Localized]|h",stackCount=2},{itemID=2770,stackCount=10}},
 [2]={{itemID=248549},{itemID=248549},{itemName="Waylaid Crate: Artisan Parts"}},
 [4]={{itemID=2771,stackCount=1}},
 [5]={{itemID=248703}},[6]={{itemID=248683,stackCount=22}}}
C_Container.GetContainerNumSlots=function(bag) return #(rows[bag] or {}) end
C_Container.GetContainerItemInfo=function(bag,i) return rows[bag][i] end
C_TooltipInfo={GetBagItem=function(bag,i) if i==1 then return {lines={{leftText="Waylaid Crate: Expert Ore"}}} end end}
C_Item.GetItemCount=function(id,bank)
 assert(not bank)
 return ({[248683]=3,[2770]=18,[2771]=1})[id] or 0
end
inventory,bags=F.crateInventory()
assert(inventory[ore].n==3 and inventory[F.crates[30]].n==1 and inventory[F.crates[6]].n==1)
assert(inventory[F.crates[17]].n==1 and bags.unidentified==1 and bags.total==6)
assert(bags.counts[2770]==18 and bags.counts[2771]==1)
print("PASS: no bank, sealed or duplicate counts, link and generic tooltip fallback, unidentified crate and fifth bag")
local prices={[2770]=100,[2771]=50}
local search
Auctionator={API={v1={GetAuctionPriceByItemID=function(_,id) return prices[id] end,
 MultiSearch=function(_,t) search=t end}}}
AuctionHouseFrame={IsShown=function() return true end}
local t=F.fillPlan(ore,3,{},"cash",bags)
assert(t.cash==2150 and t.list[1].spend==200 and t.list[2].spend==950 and t.list[1].n==1 and t.list[2].n==2)
assert(t.list[1].need==2 and t.list[2].need==19)
assert(F.fillPlan(ore,1,{[2770]=10},"cash",bags).pick.id==2771)
assert(F.fillPlan(ore,1,{},"value",bags).pick.id==2771)
cmd("prof");assert(find("6 in bags"));click("Waylaid crates")
assert(find("Apprentice Ore") and not find("Apprentice Textiles"))
click("Apprentice Ore")
assert(find("2s 0c") and find("9s 50c") and find("Owned: 3"))
click("Search missing");assert(#search==2)
prices[2771]=nil;F.refreshDesk();assert(find("Check prices"));click("Check prices");assert(#search==1 and search[1]=="Tin Ore")
prices[2770]=nil;F.refreshDesk();assert(find("No price"));click("Check prices");assert(#search==2)
rows[0][2].stackCount=10;rows[1][1].stackCount=1
C_Item.GetItemCount=function() return 0 end
event("BAG_UPDATE_DELAYED");assert(find("Ready") and find("Owned: 2"))
click("-");assert(find("Ready to fill   /   20 x Copper Ore"))
click("All crates");click("All types");assert(find("Apprentice Textiles"))
print("PASS: each bundle shortfall, mixed batch, reserves, cheapest cash vs full value, live bag refresh and unpriced Auctionator search")
local prev=C_Container
C_Container=nil
C_Item.GetItemCount=function(id) return ({[248683]=2,[2770]=19})[id] or 0 end
inventory,bags=F.crateInventory();assert(inventory[ore].n==2 and bags.total==2)
prices[2770]=100;prices[2771]=200
Auctionator.API.v1.GetAuctionAgeByItemID=function() return 2 end
t=F.fillPlan(ore,1,{},"cash",bags);assert(t.cash==100 and t.old)
local tip
GameTooltip.GetItem=function() return "Other","|Hitem:248683:0|h[Ore]|h" end
GameTooltip.AddLine=function(_,line) tip=line end
F.crateTip(GameTooltip);assert(tip:find("Copper Ore") and tip:find("1s 0c") and tip:find("saved"))
C_Item.GetItemCount=nil
C_Container={GetContainerNumSlots=function(b) return b==0 and 1 or 0 end,GetContainerItemID=function() return 248683 end}
inventory,bags=F.crateInventory();assert(inventory[ore].n==1)
print("PASS: direct bag count, stand-alone slot ID, marked older prices and item tooltip")
