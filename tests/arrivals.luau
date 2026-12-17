local function signal()
    return {Connect=function(self,fn)
        self.fire=fn
        return {Disconnect=function() self.fire=nil end}
    end}
end
local roster = {}
local service = {PlayerAdded=signal(),PlayerRemoving=signal(),GetPlayers=function() return roster end}
local remote = signal()
local game = {GetService=function() return service end,ReplicatedStorage={VisitCourt={OnServerEvent=remote}}}
local Vector3 = {zero=vector.zero}
local CFrame = {new=function(x,y,z)
    return setmetatable({Position=vector.create(x,y,z)},{
        __mul=function(a,b) return {Position=a.Position+b.Position} end})
end}
local now = 0
local os = {clock=function() return now end}
local task = {wait=coroutine.yield,spawn=function(f,c) coroutine.wrap(f)(c) end}
local workspace = {}
-- ARRIVALS

local function arrive()
    local root = {Position=vector.create(0,4,96)}
    local c = {HumanoidRootPart=root}
    function c:IsDescendantOf(parent) return parent==workspace end
    function c:FindFirstChild() return root end
    c.WaitForChild=c.FindFirstChild
    function c:FindFirstChildOfClass() return {Health=100} end
    function c:PivotTo(target) root.Position=target.Position end
    function c:GetAttribute(key) return self[key] end
    function c:SetAttribute(key,value) self[key]=value end
    local p = {CharacterAdded=signal()}
    table.insert(roster,p)
    service.PlayerAdded.fire(p)
    p.Character=c
    local finish=coroutine.wrap(p.CharacterAdded.fire)
    finish(c)
    root.Position=vector.create(0,4,96)
    return p,root,finish
end
local a,r,first=arrive()
local b,s,second=arrive()
first()
second()
assert(r.Position.X==-9 and s.Position.X==-3)
local idle=r.Position
for _,destination in {"Lake",false} do
    local goal=destination or nil
    for _,p in {b,a,b,a} do
        now+=1
        remote.fire(p,goal)
        assert(math.abs(r.Position.X-s.Position.X)>=5)
        if p==b and s.Position.Z~=96 then assert(r.Position==idle) end
    end
    assert(r.Position.Z==96 and s.Position.Z==96)
    idle=r.Position
end
local function leave(p)
    service.PlayerRemoving.fire(p)
    table.remove(roster,table.find(roster,p))
    assert(not p.CharacterAdded.fire and not bindings[p] and not moved[p])
end
leave(b)
local late,root,finish=arrive()
leave(late)
finish()
assert(root.Position.X==0)
-- Keep one visitor connected while other characters turn over. Hold references
-- after departure so garbage collection cannot hide an uncleared cooldown.
local function count(entries)
    local total=0
    for _ in entries do total+=1 end
    return total
end
for _,size in {2,4,8,16,32,64} do
    local guests={}
    for i=2,size do
        local p,body,ready=arrive()
        ready()
        remote.fire(p,"Lake")
        assert(p.Character.AtLake and moved[p])
        table.insert(guests,{p,body,body.Position})
    end
    assert(count(bindings)==size and count(moved)==size)
    now+=1
    for _,guest in guests do
        local p,body,position=table.unpack(guest)
        leave(p)
        remote.fire(p,"Lake")
        assert(not moved[p], "Late travel restored a departed player's cooldown")
        assert(body.Position==position and p.Character.AtLake)
    end
    assert(count(bindings)==1 and count(moved)==1 and r.Position==idle)
    remote.fire(a,"Lake")
    assert(a.Character.AtLake)
    now+=1
    remote.fire(a,"Lake")
    assert(not a.Character.AtLake and r.Position.Z==96)
    idle=r.Position
end
leave(a)
assert(not next(bindings) and not next(moved))
print("Workshop churn at 2 to 64 simulated players, late requests and survivor travel passed")
local slots={}
for i=1,13 do
    local _,body,done=arrive()
    done()
    local pos=body.Position
    assert(math.abs(pos.X)<=9 and math.abs(pos.Z-96)<=6)
    if i<=12 then assert(not slots[pos]) end
    slots[pos]=true
end
print("Workshop spawn, late placement, returns, disconnect and full landing passed")
