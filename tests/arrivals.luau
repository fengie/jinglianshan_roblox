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
local exhibits, kit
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
    local p = {CharacterAdded=signal(),GetAttribute=c.GetAttribute,SetAttribute=c.SetAttribute}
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
-- The separate workshop above has no Exhibits. Mount the main gallery racks
-- now and send the same two players through every browser destination.
local function rack()
    return {FindFirstChild=function(self,key) return self[key] end}
end
exhibits, kit = rack(), rack()
local catalogue = {
    -- DESTINATIONS
}
for _,entry in catalogue do
    local name,parent,pos = table.unpack(entry)
    parent[name] = {Parent=parent,PrimaryPart={Position=pos},
        IsA=function(_,class) return class=="Model" end}
end
for _,first in {"FruitCart","SpiceBins"} do
    local cook,_,ready=arrive()
    local other,_,join=arrive()
    ready()
    join()
    local function visit(name,expected)
        now+=1
        remote.fire(cook,name)
        assert((cook.Supper or 0)==expected,name)
        assert(not other.Supper)
    end
    local second=if first=="FruitCart" then "SpiceBins" else "FruitCart"
    local state=if first=="FruitCart" then 1 else 2
    visit("SteamTower",0)
    visit(first,state)
    remote.fire(cook,second)
    assert(cook.Supper==state)
    visit(first,state)
    visit("Home",state)
    visit("SteamTower",state)
    visit(second,3)
    visit("Lake",3)
    visit("Lake",3)
    visit("SteamTower",4)
    visit("FruitCart",4)
    visit("Lake",5)
    visit("Lake",5)
    visit("SteamTower",5)
    leave(cook)
    leave(other)
end
local visitor,left,readyLeft=arrive()
local peer,right,readyRight=arrive()
readyLeft()
readyRight()
local key,parent=table.unpack(catalogue[1])
local pivot=parent[key].PrimaryPart
parent[key].PrimaryPart=nil
local gate=left.Position
for _,bad in {key,"Missing",{},string.rep("x",49)} do
    remote.fire(visitor,bad)
    assert(left.Position==gate and not moved[visitor])
end
parent[key].PrimaryPart=pivot
for _,entry in catalogue do
    local name,folder,pos=table.unpack(entry)
    now+=1
    local waiting=right.Position
    remote.fire(visitor,name)
    assert(right.Position==waiting,name)
    local firstVisit=left.Position
    remote.fire(visitor,"Home")
    remote.fire(peer,name)
    assert(left.Position==firstVisit,name)
    for _,body in {left,right} do
        local point=body.Position
        assert(point.Y==4 and math.abs(point.X-pos.X)<=9,name)
        assert(point.Z==pos.Z+(if folder==kit then 21 else 10),name)
        assert(math.abs(point.X)<192 and point.Z>-392 and point.Z<200,name)
    end
    assert(math.abs(left.Position.X-right.Position.X)>=5,name)
    now+=1
    remote.fire(visitor,"Home")
    assert(right.Position.Z~=96,name)
    remote.fire(peer,"Home")
    assert(left.Position.Z==96 and right.Position.Z==96,name)
    assert(math.abs(left.Position.X-right.Position.X)>=5,name)
end
local stops = {
    -- STOPS
}
local routes=rack()
game.ReplicatedStorage.FindFirstChild=function(_,key) return key=="Travel" and routes end
now+=1
local before=left.Position
remote.fire(visitor,"@Unknown")
assert(left.Position==before)
for name,pos in stops do
    routes[name]={Value=pos,IsA=function(_,class) return class=="Vector3Value" end}
    now+=1
    local waiting=right.Position
    remote.fire(visitor,"@"..name)
    assert(right.Position==waiting)
    remote.fire(peer,"@"..name)
    for _,body in {left,right} do
        assert(body.Position.Z==pos.Z and body.Position.Y==pos.Y and math.abs(body.Position.X-pos.X)<=9,name)
    end
    assert(math.abs(left.Position.X-right.Position.X)>=5)
    assert(visitor.Character.AtLake==(name:match("lake")~=nil or name=="09 Lake palace" or name:match("shrine")~=nil))
    assert(visitor.Character.InCourt==(name:match("River")~=nil))
end
local early,body,finishArrival=arrive()
remote.fire(early,"@02 High court")
finishArrival()
assert(body.Position.Y==180)
leave(early)
print(count(stops),"full-size travel stops and early jump passed")
leave(visitor)
leave(peer)
assert(not next(bindings) and not next(moved))
print(#catalogue,"gallery destinations with two visitors, invalid requests, cooldown, return and cleanup passed")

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
