local learned,quote,count,ranks=F.learned,F.quote,F.count,F.ranks
local oldPlan=F.db.plan
local oldFee=F.db.options.fee
F.db.options.fee=5
F.learned=function(r) return r[1]~=4 end
local q={[10]=100,[11]=20,[20]=100,[21]=90}
F.quote=function(id) return q[id] end
F.count=function(id) return id==10 and 6 or 0 end
F.byProf[999]={
 {1,999,100,120,20,1,"A",{[10]=1}},
 {2,999,110,120,21,2,"B",{[11]=1}},
 {3,999,80,94,20,1,"Grey",{[11]=1}},
 {4,999,95,115,21,5,"Unknown",{[11]=1}}}
local p=F.levelPlan(999,94,125,150)
assert(p.stop==100 and p.n==6 and p.cash.r[1]==1 and p.cash.buy==0 and p.cash.cost==600)
assert(p.value.r[1]==2 and p.sale.net==906)
assert(F.levelPlan(999,94,110,95).n==1)
assert(F.levelPlan(999,95,110,95).capped)
assert(F.levelPlan(999,110,115,150).uncertain)
assert(not F.levelPlan(999,120,125,150).first)
q[11]=nil
p=F.levelPlan(999,94,100,150)
assert(p.value.r[1]==1 and p.unpriced==1)
F.byProf[999]=nil
F.learned=function(r) return r[1]==2668 end
F.ranks=function() return {Blacksmithing={94,150}} end
SlashCmdList.FORGE("prof");click("Tools");click("Plan skill");assert(find("Reserve this batch") or find("Replace reservation"))
click("+5");click("Best resale margin");click("Spend less now")
click(F.db.plan and "Replace reservation" or "Reserve this batch")
assert(F.db.plan.spell==2668 and F.db.plan.hold[2841]==66)
F.db.plan=oldPlan;F.db.options.fee=oldFee
F.learned,F.quote,F.count,F.ranks=learned,quote,count,ranks
print("PASS: target, bags, margins, unpriced, grey, skill cap, plan and reserve")
