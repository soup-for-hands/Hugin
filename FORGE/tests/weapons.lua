C_TooltipInfo={GetHyperlink=function(link)
 return {lines={{leftText=link=="item:1" and "28 - 52 Damage" or "20 - 40 Damage",rightText="Speed 2.40"},{leftText="(16.7 damage per second)"}}}
end}
local loc="INVTYPE_WEAPON"
C_Item.GetItemInfoInstant=function(link) return 1,nil,nil,link=="item:1" and loc or "INVTYPE_WEAPON",1,2,4 end
local a={ITEM_MOD_STAMINA_SHORT=2}
local pair=F.weaponPair("item:1","item:2",16,a,a)
assert(math.abs(pair.x.dps-40/2.4)<.001 and pair.y.dps==12.5)
assert(F.assess("WARRIOR",a,a,pair))
assert(not F.assess("WARRIOR",a,a,{slot=16,x=pair.y,y=pair.x}))
assert(not F.assess("MAGE",a,a,pair))
loc="INVTYPE_2HWEAPON"
function GetInventoryItemLink() return "item:2" end
assert(not F.weaponPair("item:1","item:2",16,a,a))
C_Item.GetItemInfoInstant=function(link) return 1,nil,nil,link=="item:1" and loc or link=="item:3" and "INVTYPE_WEAPON" or "INVTYPE_SHIELD" end
pair=F.weaponPair("item:1","item:3",16,a,a)
assert(pair.off)
local scores=F.assess("WARRIOR",a,a,pair)
assert(scores and #scores==2)
print("PASS: damage/speed, melee vs caster, shield swap and dual wield guard")
