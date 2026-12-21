local _,F=...
local specs={
 {164,"Blacksmithing","Trade_BlackSmithing","bs smith"},
 {186,"Mining","Trade_Mining","ore mine"},
 {129,"First Aid","Spell_Holy_SealOfSacrifice","bandages fa"},
 {185,"Cooking","INV_Misc_Food_15","cook food"},
 {356,"Fishing","Trade_Fishing","fish"},
 {171,"Alchemy","Trade_Alchemy"},{333,"Enchanting","Trade_Engraving"},
 {202,"Engineering","Trade_Engineering"},{182,"Herbalism","Trade_Herbalism"},
 {165,"Leatherworking","Trade_LeatherWorking"},{393,"Skinning","INV_Misc_Pelt_Wolf_01"},
 {197,"Tailoring","Trade_Tailoring"}
}
F.specs=specs
function F.ranks()
 local ranks={}
 if GetProfessions and GetProfessionInfo then
  for _,idx in pairs({GetProfessions()}) do
   local name,_,rank,cap,_,_,id=GetProfessionInfo(idx)
   if rank and rank>0 then ranks[id or name]={rank,cap} end
  end
 end
 local results={}
 for _,s in ipairs(specs) do
  local p=ranks[s[1]] or ranks[s[2]]
  if not p then
   local t=F.safe(C_TradeSkillUI and C_TradeSkillUI.GetProfessionInfoBySkillLineID,s[1])
   if t and t.skillLevel and t.skillLevel>0 then p={t.skillLevel,t.maxSkillLevel} end
  end
  if p then results[s[2]]=p end
 end
 return results
end
-- First value is inclusive. See docs/GUIDES.md for references.
F.guides={
 Mining={
 {1,"Mine Copper","Work a circuit in a starting zone. Keep copper for bronze."},
 {65,"Mine Tin and Silver","Train Journeyman. Mix copper and tin for bronze while it still improves your skill."},
 {125,"Mine Iron","Train Expert. Mine through 140 to 155 when smelting cannot advance your skill."},
 {175,"Mine Mithril","Look for Truesilver along the same route. Train Artisan from 200 before the 225 cap."},
 {245,"Small Thorium Veins","Keep gathering Mithril and Truesilver between veins."},
 {275,"Rich Thorium Veins","Include small veins as well while you finish the route."}},
 ["First Aid"]={
 {1,"Linen Bandage","1 Linen Cloth per bandage."},{40,"Heavy Linen Bandage","2 Linen Cloth each. Train Journeyman before passing 75."},
 {80,"Wool Bandage","1 Wool Cloth per bandage."},{115,"Heavy Wool Bandage","2 Wool Cloth each. At 125, Expert First Aid - Under Wraps raises your cap. Horde: Balai Lok'Wein, Dustwallow. Alliance: Deneb Walker, Arathi."},
 {150,"Silk Bandage","1 Silk Cloth per bandage."},{180,"Heavy Silk Bandage","2 Silk Cloth each."},
 {210,"Mageweave Bandage","1 Mageweave Cloth each. Save extra cloth for the next stage."},
 {225,"Mageweave Bandage","To pass 225 complete Triage at level 35 or higher. Each bandage costs 1 Mageweave Cloth."},
 {240,"Heavy Mageweave Bandage","2 Mageweave Cloth each."},{260,"Runecloth Bandage","1 Runecloth each."},{290,"Heavy Runecloth Bandage","2 Runecloth each."}},
 Fishing={
 {1,"Fish in a starting zone","Start outside the capital. Bind Fishing to an action button."},
 {75,"Fish in a capital","Journeyman requires level 10 and Fishing 50."},
 {150,"Fish in Dustwallow Marsh","Get The Bass and You from Old Man Heming in Booty Bay. Use Bright Baubles on your pole."},
 {225,"Fish in Feralas or Tanaris","To pass 225, complete Nat Pagle, Angler Extreme in Dustwallow Marsh at level 35 or higher."}},
 Cooking={
 {1,"Brilliant Smallfish","Cook Raw Brilliant Smallfish. Slitherskin Mackerel is an alternative."},
 {50,"Longjaw Mud Snapper","Use the raw fish. Rainbow Fin Albacore also works."},
 {100,"Bristle Whisker Catfish","Use Raw Bristle Whisker Catfish."},
 {150,"Goblin Deviled Clams","Each craft takes Tangy Clam Meat and Hot Spices."},
 {175,"Mithril Headed Trout","Cook Raw Mithril Head Trout, or use Raptor Flesh and Hot Spices for Roast Raptor."},
 {225,"Spotted Yellowtail","Check Artisan training first. Gikkix in Tanaris sells the recipe. Filet of Redgill is another option."},
 {285,"Nightfin Soup","Combine Raw Nightfin Snapper and Refreshing Spring Water."}}
}
function F.step(name,rank)
 local list=F.guides[name] or {}
 for i=#list,1,-1 do if rank>=list[i][1] then return i end end
 return 1
end
function F.match(list,q)
 q=q:lower():match("^%s*(.-)%s*$")
 local prefix=q:match("^([@#>+])")
 if prefix then q=q:sub(2):match("^%s*(.-)%s*$") end
 local buckets={{},{},{},{},{}}
 local words={}
 for word in q:gmatch("%S+") do words[#words+1]=word end
 for _,row in ipairs(list) do
  if not prefix or row.group==prefix then
   if not row.lower then
    row.lower=row.title:lower();row.keys=row.key:lower()
    row.hay=row.lower.." "..row.keys
   end
   local ok=true
   for _,word in ipairs(words) do if not row.hay:find(word,1,true) then ok=false;break end end
   if ok then
    local pos=row.lower:find(q,1,true)
    local score=row.keys:find(q.." training ",1,true)==1 and 1 or q=="" and 1 or row.lower==q and 1 or (row.keys==q or row.keys:match("^%S+")==q and row.title=="Blacksmithing") and 2 or pos==1 and 3 or pos and 4 or 5
    local bucket=buckets[score];bucket[#bucket+1]=row
   end
  end
 end
 local found={}
 for _,bucket in ipairs(buckets) do for _,row in ipairs(bucket) do found[#found+1]=row end end
 return found
end
