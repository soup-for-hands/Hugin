local now=1800000000
function GetServerTime() return now end
local inbox={}
local function add(kind,name,cash,qty,bid,cut)
 inbox[#inbox+1]={kind,name,cash,qty,bid,cut,now+30*86400}
end
function GetInboxNumItems() return #inbox,#inbox end
function GetInboxHeaderInfo(i)
 local m=inbox[i]
 return nil,nil,"private sender","private subject",m[3],0,(m[7]-now)/86400,nil,nil,nil,nil,nil,false
end
function GetInboxInvoiceInfo(i)
 local m=inbox[i]
 return m[1],m[2],"private buyer",m[5],0,15,m[6],0,0,0,m[4]
end
local cmd=SlashCmdList.FORGE
local db=F.tradeDB()
local name="Bronze Bar"
add("seller",name,205,2,200,10)
add("seller",name,205,2,200,10)
add("seller_temp_invoice",name,0,2,200,10)
add("buyer",name,200,1,200,10)
add(nil,nil,500)
add("seller","Missing count",300,nil,300,15)
db.autoSales=false;cmd("sales");event("MAIL_SHOW");assert(not db.receipts or #db.receipts==0)
F.inspectMail();assert(#db.receipts==3)
now=now+400;F.inspectMail();assert(#db.receipts==3)
local a=F.sales(7)
assert(a[name].units==4 and a[name].count==2 and a[name].net==380 and a[name].median==95)
assert(a["Missing count"].partial and a["Missing count"].median==nil)
for _,r in ipairs(db.receipts) do
 for _,v in pairs(r) do assert(type(v)~="string" or not v:find("private")) end
end
assert(not find("Read receipts"));cmd("settings");click("Market settings")
table.remove(inbox,1);event("MAIL_INBOX_UPDATE");add("seller",name,205,2,200,10)
click("Read auction invoices");assert(#db.receipts==4);event("MAIL_INBOX_UPDATE");assert(#db.receipts==4)
event("MAIL_CLOSED");add("seller",name,205,2,200,10)
event("MAIL_INBOX_UPDATE");assert(#db.receipts==4)
function F.myBooks() return {186} end
function F.learned(r) return r[1]==2659 end
function F.quote(id) if id==2841 then return 10000 end;return 70 end
function F.count() return 0 end
local function board() return F.tradeBoard(F.tradeContext(),186,1,"Proven","net") end
local b=board();assert(#b==1 and b[1].sold==6 and b[1].net==50)
cmd("gold");click("Filters");click("Proven");click("Show crafts");assert(find("6 x  Bronze Bar"))
click("Filters");click("x5");click("Show crafts");click("+5 !");assert(db.queue[2659]==5);db.queue={}
now=now+8*86400;assert(#board()==0 and F.sales(30)[name] and not F.sales(7)[name])
now=now+23*86400;assert(not F.sales(30)[name])
GetInboxInvoiceInfo=nil;assert(F.readSales()=="Invoice API unavailable.")
print("PASS: optional receipt capture, repeated and identical mail, missing quantity, privacy, deposit exclusion, proven margin, 7/30 days")
