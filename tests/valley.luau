local D=require("../src/Dao")
local function signal()
    return {Connect=function(self,fn) self.fire=fn end}
end
local players={PlayerAdded=signal(),PlayerRemoving=signal(),GetPlayers=function() return {} end}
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
local now=0
local os={clock=function() return now end}
local task={wait=coroutine.yield}
local require=function(m) return m end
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
    p.Character={FindFirstChild=function() return root end,FindFirstChildOfClass=function() return h end}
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
