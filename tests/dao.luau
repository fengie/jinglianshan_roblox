local D=require("../src/Dao")
local function power(key,hold)
    local a=D.new()
    assert(D.start(a,key,0))
    assert(not D.start(a,"Leap",.01))
    if hold then D.release(a,hold) end
    local t=a.cast.strike
    assert(not D.resolve(a,t-.001))
    local actual,damage=D.resolve(a,t)
    assert(actual==key and a.cast==nil)
    assert(not D.start(a,key,t+D.moves[key].lag-.001))
    assert(D.start(a,key,t+D.moves[key].lag))
    return damage
end
assert(power("Leap")==0)
assert(power("Tide")<power("Petal") and power("Petal")<power("Lotus",0))
assert(power("Lotus",.84)>25 and power("Lotus")==59)
local a,b,v=D.new(),D.new(),{coins=1200}
assert(not D.start(a,"Bad",1))
a.qi=0
assert(not D.start(a,"Petal",0))
assert(D.inside(118,52,95,29,23) and not D.inside(119,52,95,29,23))
D.breakthrough(a)
assert(a.realm==1)
D.invest(a,v,"Mine")
assert(not a.mine)
for i=1,40 do D.reward(a,v) D.reward(b,v) end
for i=2,5 do D.breakthrough(a) assert(a.realm==i) end
assert(D.breakthrough(a)=="Peak realm")
for _,k in {"Sect","Mine","Keeper"} do D.invest(a,v,k) end
assert(a.sect and a.mine and a.keeper)
D.list(a,11)
local q=a.quote
for _,price in {0/0,math.huge,-1,.1,100,"2",{}} do D.list(a,price) assert(q==a.quote) end
D.invest(a,v,"Mine")
local coins=a.coins
D.produce(a,v)
assert(a.coins==coins and a.stock==2)
D.invest(a,v,"Mine")
assert(D.buy(a,a,v,q)~="Bought one ore")
assert(D.buy(b,a,v,q)=="Ore storage full")
D.breakthrough(b)
assert(D.buy(b,a,v,q)=="Bought one ore" and a.coins==coins+10)
assert(D.buy(b,a,v,q)~="Bought one ore")
for i=1,2000 do
    D.produce(a,v)
    D.reward(a,v)
    if i%7==0 then D.list(a,0) else D.list(a,5) end
    assert(a.ore+a.stock<=30 and a.ore>=0)
    assert(v.coins+a.coins+b.coins==1200 and v.coins>=0)
end
D.list(a,0)
assert(a.ore==30 and a.stock==0)
print("Startup, charge, recovery, bounds, realms, escrow, stale purchases and 2000 treasury cycles passed")
