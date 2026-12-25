local _,F=...
-- Skill checkpoints, not guaranteed gains. Names resolve to the packaged
-- profession catalog, never to an unrelated item with the same name.
local function path(id,rows)
 local lookup={}
 for _,r in ipairs(F.byProf[id]) do lookup[r[7]:lower()]=r end
 for _,s in ipairs(rows) do
  s.recipe=lookup[s[2]:lower()]
  if not s[3] then
   local r=s.recipe
   local items={}
   if r then
    for m,n in pairs(r[8]) do items[#items+1]=n.." "..(F.materials[m] or m) end
    table.sort(items)
   end
   s[3]=#items>0 and ("Per craft: "..table.concat(items,", ")) or "Check your enchanting window for the formula, required rod and materials. Recheck after each skill gain."
  end
 end
 F.guides[F.prof[id]]=rows
end
path(171,{
 {1,"Elixir of Minor Force"},{11,"Elixir of Minor Defense"},{56,"Minor Mana Potion"},
 {70,"Elixir of Minor Fortitude"},{90,"Elixir of Wisdom"},{120,"Lesser Mana Potion"},
 {130,"Fire Oil","Keep the oil for the next stage. Fire Oil uses Firefin Snapper."},
 {150,"Elixir of Fire Power"},{166,"Mana Potion"},
 {195,"Nature Protection Potion","Check Alchemist Pestlezugg in Tanaris for the recipe. Train Artisan before going past 225."},
 {235,"Elixir of Greater Intellect"},{240,"Elixir of Greater Agility"},
 {250,"Stonescale Oil","Keep the oil for later. Check its sale value before committing to a large batch."},
 {260,"Elixir of Greater Agility"},{265,"Elixir of Greater Defense","Compare Sungrass costs with Greater Stoneshield Potion from 280 if you know it."}})
path(202,{
 {1,"Rough Blasting Powder","Keep the powder and copper bolts for Rough Copper Bombs."},
 {35,"Handful of Copper Bolts"},{55,"Arclight Spanner"},{56,"Rough Copper Bomb"},
 {75,"Coarse Blasting Powder"},{93,"Coarse Dynamite"},{97,"Silver Contact"},
 {105,"Bronze Tube"},{125,"Heavy Blasting Powder","Save powder for Big Bronze Bombs. Recheck remaining stock at 145."},
 {145,"Big Bronze Bomb"},{170,"Gold Power Core","Make cores first. Switch to Gyrochronatom if needed."},
 {175,"Solid Blasting Powder"},{193,"Gyromatic Micro-Adjustor","Make the tool once. Use a Gyrochronatom for any remaining point."},
 {195,"Mithril Tube"},{200,"Unstable Trigger"},{215,"Mithril Casing"},
 {238,"Hi-Explosive Bomb"},{250,"Dense Blasting Powder","Use Mithril Gyro-Shot to finish this stage if needed."},
 {260,"Thorium Widget"},{285,"Thorium Shells"}})
path(165,{
 {1,"Light Leather","Convert scraps if you have them. Compare Light Armor Kit if buying scraps is expensive."},
 {30,"Cured Light Hide"},{40,"Embossed Leather Gloves"},{70,"Embossed Leather Pants"},
 {80,"Cured Medium Hide","Keep the cured hides and the belts from the next step for Dark Leather Belts."},
 {95,"Fine Leather Belt"},{105,"Dark Leather Belt"},{125,"Heavy Leather"},
 {130,"Cured Heavy Hide"},{143,"Hillman's Leather Gloves"},{150,"Barbaric Shoulders"},
 {165,"Guardian Gloves"},{175,"Barbaric Harness"},{185,"Nightscape Headband"},
 {205,"Nightscape Pants","Compare vendor recovery with other Nightscape crafts before buying leather."},
 {235,"Wicked Leather Gauntlets","Check your patterns. Compare Wicked Leather crafts with available trainer recipes."},
 {265,"Tooled Leather Crown"},{270,"Tooled Leather Bracers","Look for patterns from Jase Farlane in Eastern Plaguelands. Check alternatives before committing."}})
path(197,{
 {1,"Bolt of Linen Cloth","Keep bolts for Linen Belts. Buy thread from a supplier if cheaper."},
 {30,"Linen Belt"},{55,"Bolt of Woolen Cloth"},{80,"Woolen Cape"},
 {95,"Double-stitched Woolen Shoulders"},{100,"Bolt of Silk Cloth"},{120,"Azure Silk Hood"},
 {125,"Small Silk Pack"},{140,"Bolt of Mageweave"},{150,"Crimson Silk Vest"},
 {171,"Crimson Silk Pantaloons"},{185,"Black Mageweave Leggings"},{200,"Black Mageweave Shoulders"},
 {205,"Bolt of Runecloth"},{215,"Red Mageweave Bag"},{225,"Runecloth Belt"},
 {240,"Runecloth Gloves"},{250,"Runecloth Headband","Check pattern availability. Compare Runecloth Cuffs if you already know the pattern."},
 {270,"Runecloth Shoulders","Expect slower skill gains near 300. Check Wizardweave Turban as an alternative."}})
path(333,{
 {1,"Runed Copper Rod"},{2,"Enchant Bracer - Inferior Stamina","Reapply to a spare item. Check the enchant being replaced."},
 {21,"Enchant Chest - Inferior Stamina"},{70,"Enchant Chest - Minor Absorption"},
 {109,"Runed Silver Rod"},{110,"Greater Magic Wand"},{125,"Enchant 2H Weapon - Lesser Intellect"},
 {150,"Runed Golden Rod"},{151,"Minor Mana Oil"},{165,"Enchant Boots - Lesser Agility"},
 {200,"Runed Truesilver Rod"},{201,"Lesser Wizard Oil"},{220,"Enchant Cloak - Greater Defense"},
 {225,"Enchant Gloves - Agility","Plan your visit to Annora in Uldaman before spending on supplies."},
 {250,"Lesser Mana Oil"},{270,"Enchant Shield - Greater Stamina"},{275,"Wizard Oil"},
 {295,"Enchant Shield - Greater Stamina"},{299,"Runed Arcanite Rod"}})
path(182,{
 {1,"Starting areas","Enable Find Herbs. Circle the edge of your starting area and gather low-level herbs."},
 {70,"Silverpine or Darkshore","Train Journeyman. Try Silverpine Forest for Horde or Darkshore and Loch Modan for Alliance."},
 {115,"Hillsbrad or Stonetalon","Loop Hillsbrad Foothills. Switch to Stonetalon Mountains if the route is busy. Train Expert before 150."},
 {170,"Stranglethorn or Arathi","Use Stranglethorn Vale or Arathi Highlands. Check node requirements before committing to a circuit."},
 {205,"Tanaris or Searing Gorge","Train Artisan before the 225 cap. Choose the safer zone for your level."},
 {230,"The Hinterlands","Run a broad circuit through the Hinterlands. Skip camps you cannot clear safely."},
 {270,"Felwood","Gather in Felwood to 300. Keep herbs needed by your current crafting plans."}})
path(393,{
 {1,"Starting beasts","Carry a skinning knife. Start in Durotar or Elwynn Forest. Loot beasts before skinning."},
 {75,"The Barrens or Loch Modan","Horde: hunt in the Barrens. Alliance: move from Loch Modan to Wetlands around 130. Train Expert before 150."},
 {150,"Hillsbrad Foothills","Start outside Foothill Caverns, then move inside for yetis around 160."},
 {225,"Feralas","Train Artisan. Compare the yeti cave with hippogryphs to its south."},
 {250,"Un'Goro Crater","Start on raptors. Add dinosaurs around 280 if your character can handle them."}})

-- Direct enchants have reagents but no item output in the crafting catalog.
-- Unit costs checked against wow-professions.com/forever/enchanting-leveling-guide.
local reagents={
 ["Enchant Bracer - Inferior Stamina"]={[247786]=1},
 ["Enchant Chest - Inferior Stamina"]={[10940]=1},
 ["Enchant Chest - Minor Absorption"]={[10938]=1},
 ["Enchant 2H Weapon - Lesser Intellect"]={[10938]=4},
 ["Enchant Boots - Lesser Agility"]={[11083]=1},
 ["Enchant Cloak - Greater Defense"]={[11137]=1},
 ["Enchant Gloves - Agility"]={[11137]=1},
 ["Enchant Shield - Greater Stamina"]={[11176]=6}
}
for _,row in ipairs(F.guides.Enchanting) do
 local mats=reagents[row[2]]
 if mats and not row.recipe then
  row.reagents=mats
  if row[3]:find("Check your enchanting window",1,true) then
   local id,n=next(mats)
   row[3]="Each enchant takes "..n.." "..F.materials[id]..". Check your rod and formula before buying."
  end
 end
end
