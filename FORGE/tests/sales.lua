local stacks={{11,4},{11,3},{11,8,true},{12,10},{13,1},{14,1},{15,2},{16,2},{17,1}}
NUM_BAG_SLOTS=0
function InCombatLockdown() return false end
ItemLocation={CreateFromBagAndSlot=function(self,b,i) return {slot=i} end}
C_AuctionHouse={IsSellItemValid=function(loc,msg) assert(msg==false);return loc.slot~=4 end}
C_Container={GetContainerNumSlots=function() return #stacks end,GetContainerItemInfo=function(b,i)
 local s=stacks[i];return {itemID=s[1],stackCount=s[2],isBound=s[3]} end}
C_Item={GetItemInfo=function(id)
 return tostring(id),nil,1,1,1,"","",20,"",1,10,id==13 and 0 or 7,id==14 and 8 or 5,0
end}
F.db.plan={hold={[11]=2,[16]=2}}
F.db.options.fee=5
F.quote=function(id) if id==17 then return end;return id==15 and 50 or 1000 end
local list=F.marketItems(1)
assert(#list==5 and list[1].id==11 and list[1].n==5 and list[1].gain==4700 and list[1].show)
for i=2,5 do assert(not list[i].show) end
C_AuctionHouse=nil
local none,why=F.marketItems(1)
assert(#none==0 and why)
print("PASS: auction checks, mixed stacks, reservations, food, fees, no prices and missing API")
local t={{id=1,name="A",price=20,n=2},{id=2,name="B",price=10,n=10},{id=3,name="C",n=1}}
F.sortMarket(t,"stack",false,true);assert(t[1].id==2 and t[3].id==3)
F.sortMarket(t,"stack",true,true);assert(t[1].id==1 and t[3].id==3)
F.sortMarket(t,"price",false,true);assert(t[1].id==1 and t[3].id==3)
print("PASS: market sort, stack vs unit, missing last")
