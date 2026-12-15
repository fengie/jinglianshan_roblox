-- Pure server rules. All time values are in seconds, supplied by the server.
local Dao = {}
Dao.realms = {"Qi Condensation","Foundation Establishment","Core Formation","Golden Core","Nascent Soul"}
Dao.moves = {
    Petal = {wind=.13, lag=.31, radius=4, reach=10, damage=13, cost=8},
    Tide = {wind=.48, lag=.78, radius=15, reach=3, damage=9, cost=19},
    Lotus = {wind=.34, lag=.85, radius=3, reach=14, damage=25, cost=21},
    Leap = {wind=.09, lag=.28, cost=17},
}
function Dao.new()
    return {qi=100, ready=0, realm=1, insight=0, ore=0, coins=0, mine=false,
        keeper=false, sect=false, stock=0, price=0, quote=0}
end
function Dao.start(a,key,t)
    local m = Dao.moves[key]
    if not m or a.cast or t<a.ready then return false,"Recovering" end
    if a.qi<m.cost then return false,"Rest to recover qi" end
    a.qi -= m.cost
    a.cast = {key=key, began=t, strike=t+m.wind+(key=="Lotus" and 1.2 or 0)}
    return true
end
function Dao.release(a,t)
    local c=a.cast
    if c and c.key=="Lotus" then c.strike=math.min(c.strike,math.max(c.began+.34,t)) end
end
function Dao.resolve(a,t)
    local c=a.cast
    if not c or t<c.strike then return end
    local m=Dao.moves[c.key]
    a.ready=t+m.lag
    a.cast=nil
    local bonus=c.key=="Lotus" and math.round(34*math.clamp((c.strike-c.began-m.wind)/1.2,0,1)) or 0
    return c.key,(m.damage or 0)+bonus
end
function Dao.inside(x,z,cx,cz,half)
    return math.abs(x-cx)<=half and math.abs(z-cz)<=half
end
function Dao.reward(a,vault)
    a.insight=math.min(100,a.insight+1)
    a.ore=math.min(30-a.stock,a.ore+1)
    local pay=math.min(6,vault.coins)
    a.coins+=pay
    vault.coins-=pay
    return pay
end
function Dao.breakthrough(a)
    if a.realm>=#Dao.realms then return "Peak realm" end
    if a.insight<a.realm or a.ore<a.realm+1 then
        return "Need "..a.realm.." insight and "..(a.realm+1).." spirit ore"
    end
    a.insight-=a.realm
    a.ore-=a.realm+1
    a.realm+=1
    return "Breakthrough · "..Dao.realms[a.realm]
end
local fees={Sect=4,Mine=6,Keeper=5}
function Dao.invest(a,vault,key)
    local field=string.lower(key)
    if key=="Mine" and a.mine then
        a.paused=not a.paused
        return a.paused and "Mine paused" or "Mine resumed"
    end
    if not fees[key] or a[field] then return "Already established" end
    if not a.sect and key~="Sect" then return "Found a sect first" end
    if a.coins<fees[key] then return "Earn silver from spirits or sales" end
    a.coins-=fees[key]
    vault.coins+=fees[key]
    a[field]=true
    return key.." established"
end
-- Every listed unit is held in escrow. Closing the shop returns the full balance.
function Dao.list(a,price)
    if type(price)~="number" or price%1~=0 or price<0 or price>99 then return "Use 1–99 silver" end
    a.ore+=a.stock
    a.stock=0
    a.quote+=1
    a.price=price
    if price==0 then return "Stock returned" end
    if a.ore>0 then a.ore-=1 a.stock=1 end
    return a.stock==1 and "Listed one ore" or "No ore · waiting for stock"
end
function Dao.buy(a,b,vault,quote)
    if not b or a==b or b.stock<1 or quote~=b.quote or b.price<=0 then return "Offer changed · refresh" end
    if a.coins<b.price then return "Not enough silver" end
    if a.ore+a.stock>=30 then return "Ore storage full" end
    local tax=math.floor(b.price/10)
    a.coins-=b.price
    b.coins+=b.price-tax
    vault.coins+=tax
    b.stock-=1
    b.quote+=1
    a.ore+=1
    return "Bought one ore"
end
function Dao.produce(a,vault)
    if a.mine and not a.paused and a.ore+a.stock<30 and a.coins>=1 then
        a.coins-=1
        vault.coins+=1
        a.ore+=1
    end
    if a.keeper and a.price>0 and a.ore>0 and a.stock<5 then
        a.ore-=1
        a.stock+=1
    end
end
return Dao
