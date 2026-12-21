-- Curated records only. Change revision when updating this pack.
local _,F=...
F.pack={revision="2026.12.20.16",interface=16001,checked="2026-12-20",
 smith="https://www.wow-professions.com/forever/blacksmithing-leveling-guide",
 sfk="https://www.wowhead.com/forever/guide/shadowfang-keep-dungeon-overview-location-rewards"}
F.materials={
 [2835]="Rough Stone",[2836]="Coarse Stone",[2838]="Heavy Stone",
 [2841]="Bronze Bar",[3478]="Coarse Grinding Stone",[3486]="Heavy Grinding Stone",
 [2842]="Silver Bar",[3575]="Iron Bar",[2605]="Green Dye",
 [7912]="Solid Stone",[3859]="Steel Bar",[3860]="Mithril Bar"
}
-- start, next threshold, planning batch, output item, recipe label, inputs per craft, note
F.route={
 {1,25,30,2862,"Rough Sharpening Stone",{[2835]=1},"Train Blacksmithing first. Stop at 25 even if stone remains."},
 {25,75,84,3470,"Rough Grinding Stone",{[2835]=2},"Check your skill as you go. Train Journeyman before the cap."},
 {75,84,60,3478,"Coarse Grinding Stone",{[2836]=2},"Keep 60 for later steps. Already stocked? Reduce the batch."},
 {84,95,11,2865,"Rough Bronze Leggings",{[2841]=6},"Save bronze for bracers. Recheck your skill before buying more."},
 {95,100,5,2868,"Patterned Bronze Bracers",{[2841]=5,[3478]=2},"A full batch uses 10 stones. Keep another 50 for later."},
 {100,115,30,3486,"Heavy Grinding Stone",{[2838]=3},"Save 30 for Golden Scale Bracers at 185."},
 {115,126,11,2868,"Patterned Bronze Bracers",{[2841]=5,[3478]=2},"Set aside another 28 coarse stones for boots and gloves."},
 {126,136,10,3482,"Silvered Bronze Boots",{[2841]=6,[2842]=1,[3478]=2},"Leave 8 coarse stones for gloves if following the full route."},
 {136,140,4,3483,"Silvered Bronze Gauntlets",{[2841]=8,[2842]=1,[3478]=2},"Check Expert training before going beyond 150."},
 {140,175,40,3835,"Green Iron Bracers",{[3575]=6,[2605]=1},"Compare the auction price of dye with a vendor before buying."},
 {175,180,8,7966,"Solid Grinding Stone",{[7912]=4},"Keep these if you plan to craft axes or spurs."},
 {180,185,28,7964,"Solid Sharpening Stone",{[7912]=1},"Skill gains can be slow. Work in small batches."},
 {185,195,15,6040,"Golden Scale Bracers",{[3859]=5,[3486]=2},"Use your stored heavy stones first."},
 {195,210,17,7920,"Mithril Plate Pants",{[3860]=12},"Check Artisan training in Booty Bay before the 225 cap."}
}
F.gear={
 {6414,"Seal of Sylvanas","Ring",11,"Arugal Must Die","Dalar Dawnweaver  /  The Sepulcher 44, 39","Horde",1014,18},
 {6321,"Silverlaine's Family Seal","Ring",11,"Baron Silverlaine","Compare both ring slots before replacing one."},
 {6320,"Commander's Crest","Shield",17,"Commander Springvale","Shield users only. Check your main hand too."},
 {6340,"Fenrus' Hide","Back",15,"Fenrus the Devourer","Check the other cloak in this run before deciding."},
 {6314,"Wolfmaster Cape","Back",15,"Wolf Master Nandos","Compare against Fenrus' Hide in the same slot."}
}
for _,list in ipairs({F.route,F.gear}) do
 for _,r in ipairs(list) do
  r.revision=F.pack.revision
  r.source=list==F.route and F.pack.smith or F.pack.sfk
 end
end
-- Heavy Mithril -> Imperial route. Unlock costs are separate.
for _,r in ipairs({
 {210,215,6,7941,"Heavy Mithril Axe",{[3860]=12,[3864]=2,[7966]=1,[4234]=4},"Check Brikk Keencraft in Booty Bay for advanced training."},
 {215,225,10,7931,"Mithril Coif",{[3860]=10,[4338]=6},"Artisan requires level 35. Check the cap before buying."},
 {225,235,16,12404,"Dense Sharpening Stone",{[12365]=1},"Use small batches. Stop at 235."},
 {235,240,9,7945,"Big Black Mace",{[3860]=16,[7971]=1,[1210]=4,[7966]=1,[4304]=2},"Check pearl prices first. Mithril Spurs are an alternative if learned."},
 {240,245,5,12424,"Imperial Plate Belt",{[12359]=22,[8170]=6,[7909]=1},"Level 50 quest in Tanaris. Plan costs 20 extra Thorium Bars."},
 {245,270,27,12425,"Imperial Plate Bracers",{[12359]=20,[7910]=1},"Level 50 quest in Tanaris. Budget 20 more bars for the plan."},
 {270,290,20,12426,"Imperial Plate Boots",{[12359]=34,[7910]=1,[7909]=1},"Tanaris quest plan. Unlock costs excluded. Compare Radiant Boots."},
 {290,300,10,12429,"Imperial Plate Leggings",{[12359]=44,[7910]=2},"Check the Tanaris quest plan first. Stop at 300."}
}) do r.source=F.pack.smith;r.revision=F.pack.revision;table.insert(F.route,r) end
for i,r in ipairs(F.gear) do r[10]="SFK";r[9]=({18,21,21,22,22})[i] end
