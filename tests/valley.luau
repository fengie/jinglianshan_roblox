local D=require("../src/Dao")
local function signal()
    return {Connect=function(self,fn) self.fire=fn return {Disconnect=function() self.fire=nil end} end}
end
local players={PlayerAdded=signal(),PlayerRemoving=signal(),GetPlayers=function() return {} end}
local lookups=0
local pulse={OnServerEvent=signal(),FireClient=function(_,p,key,...) p[key]={...} end}
local storage={Dao=D,Pulse=pulse}
local game={GetService=function(_,name) return name=="Players" and players or storage end}
local vector = {}
local mt = {}
function vector.create(x,y,z)
    return setmetatable({X=x,Y=y,Z=z,Magnitude=math.sqrt(x*x+y*y+z*z)}, mt)
end
mt.__sub=function(a,b) return vector.create(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
mt.__add=function(a,b) return vector.create(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
mt.__eq=function(a,b) return a.X==b.X and a.Y==b.Y and a.Z==b.Z end
local V=vector.create
mt.__mul=function(a,n) return V(a.X*n,a.Y*n,a.Z*n) end
local Vector3={new=V}
local Color3={fromRGB=V}
local UDim2={fromOffset=function() end,fromScale=function() end}
local Enum={Font={},Material={Air="Air"}}
local Instance={new=function() return {Triggered=signal()} end}
local zone={}
for _,name in {"Crossing","Arena","Vein","Market","Wisp0","Wisp1","Wisp2","Wisp3"} do
    zone[name]={Position=V(300,3,300)}
end
zone.Wisp0.Position=V(54,3,-39)
zone.Market.Position=V(61,3,-7)
local workspace={Valley=zone}
local clock=os.clock
local now=0
local os={clock=function() return now end}
local task={wait=coroutine.yield}
local require=function(m) return m end
local inspect
local loop=coroutine.create(function()
-- SERVER_SOURCE
end)
local function tick(t)
    now=t
    local ok,result=coroutine.resume(loop,true)
    assert(ok,result)
end
tick(0)
local function join(uid)
    local root={Position=V(40,3,-39),CFrame={LookVector=V(1,0,0)}}
    local h={Health=100,TakeDamage=function(self,n) self.Health-=n end}
    local p={UserId=uid,CharacterAdded=signal(),Name="Test"..uid}
    players.PlayerAdded.fire(p)
    p.Character={FindFirstChild=function() lookups+=1 return root end,FindFirstChildOfClass=function() return h end}
    return p,root,h
end
local p,r=join(1)
local q,s,h=join(2)
local send=pulse.OnServerEvent.fire
send(p,"Lotus")
tick(.45)
assert(zone.Wisp0.Transparency==nil)
tick(1.55)
tick(2.3)
assert(zone.Wisp0.Transparency==1 and p.Stats[3]==1 and p.Stats[5]==6)
send(p,"Sect")
assert(not p.Market)
r.Position=zone.Market.Position
tick(2.5)
send(p,"Sect")
assert(p.Market[2] and p.Stats[5]==2)
r.Position,s.Position=V(90,3,29),V(100,3,29)
tick(3)
send(p,"Duel")
tick(3.1)
send(p,"Petal")
tick(3.3)
assert(h.Health==100)
send(q,"Duel")
tick(4)
send(p,"Petal")
tick(4.2)
assert(h.Health==87)
tick(5)
send(p,"Lotus")
s.Position=V(129,3,29)
tick(5.1)
s.Position=V(104,3,29)
tick(7)
assert(h.Health==87)
players.PlayerRemoving.fire(p)
print("Actual server callbacks under doubles: spirit, reward, exchange distance, consent and court exit passed")

local online,offline,order,bindings,vault,token=inspect()
local leave=players.PlayerRemoving.fire
assert(not p.CharacterAdded.fire and not offline[1].cast and not offline[1].host)
local first=offline[1]
local oldToken=token(first)
local oldVersion=first.quote
local returned=join(1)
assert(online[returned]==first and first.coins==2 and #order==0)
leave(returned)
leave(q)
local function count(t)
    local n=0
    for _ in t do n+=1 end
    return n
end
-- Test the live callbacks at multiple occupancies, then remove every participant.
for _,size in {1,16,64,128} do
    local start=clock()
    for wave=1,32 do
        local batch={}
        for i=1,size do
            local guest=join(size*100000+wave*1000+i)
            table.insert(batch,guest)
            send(guest,"Petal")
            assert(online[guest].cast)
        end
        assert(count(online)==size and count(bindings)==size)
        tick(now+.7)
        tick(now+.4)
        for _,guest in batch do
            local state=online[guest]
            assert(guest.Stats and not state.cast and not state.host)
            send(guest,"Lotus")
            assert(state.cast)
            leave(guest)
            assert(not guest.CharacterAdded.fire and not state.cast and not state.host)
        end
        assert(not next(online) and not next(bindings))
        assert(#order<=256 and count(offline)==#order)
    end
    print("Churn",size,"concurrent doubles x 32 waves",math.round((clock()-start)*1000),"ms")
end
local silver=vault.coins
for _,state in offline do silver+=state.coins end
assert(#order==256 and not offline[1] and silver==1200)
local fresh,shopRoot=join(1)
online[fresh].quote=oldVersion
assert(online[fresh].coins==0 and token(online[fresh])~=oldToken)
shopRoot.Position=zone.Market.Position
local buyer,buyerRoot=join(2)
buyerRoot.Position=zone.Market.Position
local seller=online[fresh]
seller.ore=1
seller.quote=oldVersion-1
online[buyer].coins=5
vault.coins-=5
send(fresh,"List",3)
send(buyer,"Buy",1,oldToken)
assert(seller.stock==1 and online[buyer].coins==5)
tick(now+.1)
send(buyer,"Shop")
local offer=buyer.Market[1][1]
tick(now+.1)
send(buyer,"Buy",offer[2],offer[4])
assert(seller.stock==0 and seller.coins==3 and online[buyer].ore==1)
leave(buyer)
leave(fresh)
print("Bounded reconnect cache, escrow, quote isolation and teardown passed")

-- Replay the actual server messages through the client effects below.
local packets={}
for _,scenario in {{0,2},{0,16},{0,17},{0,32},{0,64},{0,128},{200,128}} do
    local spacing,size=scenario[1],scenario[2]
    local crowd={}
    local expected,seen={},{}
    for i=1,size do
        local guest,root=join(900000+spacing+i)
        root.Position=V(1000+i*spacing,3,1000)
        crowd[i]=guest
        expected[guest.UserId]=root.Position+V(10,0,0)
        seen[guest]={}
    end
    local warnings,deliveries,messages=0,0,0
    local original=pulse.FireClient
    local function receive(guest,pos,move,id)
        assert(move=="Petal" and expected[id]==pos and not seen[guest][id])
        if spacing>0 then assert(id==guest.UserId) end
        seen[guest][id]=true
        deliveries+=1
    end
    pulse.FireClient=function(self,guest,key,...)
        if key=="FX" then
            local pos,move,delay,id=...
            if delay>0 then
                assert(move=="Petal" and pos==expected[id])
                warnings+=1
            else
                receive(guest,pos,move,id)
                messages+=1
            end
        elseif key=="Impacts" then
            local hits=...
            assert(#hits>=6 and #hits<=48 and #hits%3==0)
            for i=1,#hits,3 do receive(guest,hits[i],hits[i+1],hits[i+2]) end
            if size==128 and guest==crowd[1] then table.insert(packets,hits) end
            messages+=1
        end
        original(self,guest,key,...)
    end
    for _,guest in crowd do send(guest,"Petal") end
    assert(warnings==(spacing==0 and size*size or size) and messages==0)
    lookups=0
    tick(now+.2)
    assert(deliveries==warnings)
    assert(messages==size*(spacing==0 and math.ceil(size/16) or 1))
    assert(lookups<=size*6) -- player step, viewers and four spirits
    print("Impact spacing",spacing,"deliveries",deliveries,"messages",messages,"root lookups",lookups)
    tick(now+.4) -- allow recovery before rejoin and reject any replay
    pulse.FireClient=original
    for _,guest in crowd do leave(guest) end
end

do
    local a,ra=join(912340)
    local b,rb=join(912341)
    local watcher,rw,hw=join(912342)
    local edge,re=join(912343)
    local inside,ri=join(912344)
    ra.Position=V(90,3,29)
    rb.Position=ra.Position
    online[a].duel,online[b].duel,online[watcher].duel=true,true,true
    send(a,"Petal")
    send(b,"Petal")
    local center=online[a].cast.center
    rw.Position=center
    hw.Health=1
    re.Position=center+V(85,0,0)
    ri.Position=center+V(84,0,0)
    local original=pulse.FireClient
    local seen=0
    pulse.FireClient=function(self,guest,key,...)
        if key=="FX" or key=="Impacts" then
            assert(guest~=edge)
            if guest==watcher then
                assert(key=="FX")
                seen+=1
            end
        end
        original(self,guest,key,...)
    end
    tick(now+.2)
    pulse.FireClient=original
    assert(seen==1 and hw.Health<=0 and inside.Impacts and #inside.Impacts[1]==6)
    for _,guest in {a,b,watcher,edge,inside} do leave(guest) end
end

do
    local a,ra=join(913000)
    local b,rb=join(913001)
    ra.Position,rb.Position=V(900,3,900),V(910,3,900)
    send(a,"Tide")
    tick(now+.35)
    send(b,"Petal")
    local centers={Tide=online[a].cast.center,Petal=online[b].cast.center}
    local ids={Tide=a.UserId,Petal=b.UserId}
    tick(now+.15)
    local hits=a.Impacts[1]
    assert(#hits==6 and hits[2]~=hits[5])
    for i=1,6,3 do
        assert(hits[i]==centers[hits[i+1]] and hits[i+2]==ids[hits[i+1]])
    end
    leave(a)
    leave(b)
end

do
    local rings,petals,expires=0,0,0
    local Instance={new=function()
        rings+=1
        return {Clone=function() petals+=1 return {} end,Destroy=function() end}
    end}
    local debris={AddItem=function(_,_,duration) assert(duration>0) expires+=1 end}
    local tween={Create=function() return {Play=function() end} end}
    local TweenInfo={new=function() end}
    local CFrame={new=function() return 1 end,Angles=function() return 1 end}
    local Enum={PartType={},Material={}}
    local Color3={fromHex=function() return 1 end}
    local pending={}
    local task={delay=function(_,fn) table.insert(pending,fn) end}
    local workspace={}
    local pulse={OnClientEvent=signal()}
    local flow
    -- EFFECT_SOURCE
    local receive=pulse.OnClientEvent.fire
    for i=1,128 do receive("FX",V(0,0,0),"Petal",.13,900000+i) end
    assert(rings==128 and petals==0)
    for _,hits in packets do receive("Impacts",hits) end
    assert(not next(warnings))
    for _,fn in pending do fn() end
    assert(rings==256 and not next(warnings) and expires==rings+petals)
    assert(petals==48)
    print("Crowd rings",rings,"decorative petals",petals)
    local before=petals
    now+=.11
    for i=1,2 do effect(V(0,0,0),"Petal",0,i) end
    assert(petals==before+6)
    now+=10
    for i=1,12 do effect(V(0,0,0),"Petal",0,i) end
    assert(petals==before+6+48 and rings==270 and expires==rings+petals)
    local accents=0
    flow={contact=function() accents+=1 end}
    now+=10
    for i=1,128 do effect(V(0,0,0),"Petal",.12,i) end
    assert(accents==0)
    for i=1,128 do effect(V(0,0,0),"Petal",0,i) end
    assert(accents==8 and rings==526 and not next(warnings))
    now+=1
    effect(V(0,0,0),"Petal",0,0)
    assert(accents==9)
end
