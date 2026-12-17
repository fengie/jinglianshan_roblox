-- Offline double for the server's Roblox callbacks. The runner inserts the actual script.
local TrialModule = require("../src/Trial")
local function signal()
    return {Connect=function(self, fn) self.fire=fn return {Disconnect=function() self.fire=nil end} end}
end
local players = {PlayerAdded=signal(), PlayerRemoving=signal(), GetPlayers=function() return {} end}
local game = {GetService=function() return players end, ReplicatedStorage={Trial=TrialModule}}
local anchors = {}
local workspace = {WaitForChild=function(_, key) assert(key=="Stations") return anchors end}
local vector = {}
local mt = {}
function vector.create(x,y,z)
    return setmetatable({X=x,Y=y,Z=z,Magnitude=math.sqrt(x*x+y*y+z*z)}, mt)
end
mt.__sub=function(a,b) return vector.create(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
mt.__add=function(a,b) return vector.create(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
mt.__eq=function(a,b) return a.X==b.X and a.Y==b.Y and a.Z==b.Z end
vector.zero = vector.create(0,0,0)
local Vector3 = {zero=vector.zero}
local CFrame = {new=vector.create}
for i, name in {"Take","Fork","Spend","Carry","Pines","Falls","Summit","Bell","Return"} do
    local p = vector.create(i*30,0,0)
    anchors[name] = {Position=p, CFrame=setmetatable({}, {__mul=function(_, offset) return {Position=p+offset} end})}
end
local prompts = {}
local Instance = {new=function(kind)
    assert(kind=="ProximityPrompt")
    local prompt = {Triggered=signal()}
    table.insert(prompts, prompt)
    return prompt
end}
local now = 0
local os = {clock=function() return now end}
local pending={}
local task = {spawn=function(fn, ...) fn(...) end, wait=function(delay)
    if delay then return coroutine.yield(delay) end
    table.insert(pending,coroutine.running())
    return coroutine.yield()
end}
local function step()
    local jobs=pending
    pending={}
    for _,thread in jobs do assert(coroutine.resume(thread)) end
end
local require = function(module) return module end
local loop = coroutine.create(function()
-- SERVER_SOURCE
end)
local function tick()
    local ok, delay = coroutine.resume(loop, 0.25)
    assert(ok, delay)
    assert(delay==0.25)
end
tick()
local function join()
    local root = {Position=vector.zero}
    local character = {
        IsDescendantOf=function(self,parent) return self.Parent==parent end,
        FindFirstChild=function() return root end, WaitForChild=function() return root end,
        FindFirstChildOfClass=function() return {Health=100} end,
        PivotTo=function(_, position) root.Position=position.Position end,
    }
    local player = {CharacterAdded=signal(), Character=character, root=root,
        SetAttribute=function(self,key,value) self[key]=value end}
    -- Roblox may place the character on the default pad after CharacterAdded.
    coroutine.wrap(players.PlayerAdded.fire)(player)
    step()
    character.Parent=workspace
    root.Position=anchors.Take.Position+vector.create(0,0,7)
    step()
    step()
    return player
end
local function act(player, name, expected, remote, rapid)
    if not rapid then now+=1 end
    if not remote then player.root.Position=anchors[name].Position end
    for _, prompt in prompts do
        if prompt.Parent==anchors[name] then
            prompt.Triggered.fire(player)
            assert(player.Trial==expected, name .. " got " .. player.Trial)
            return
        end
    end
    error("No prompt " .. name)
end
local function at(player, name)
    local delta=player.root.Position-anchors[name].Position
    assert(delta.Y==4 and delta.Magnitude<10, name)
    assert(player.root.AssemblyLinearVelocity==vector.zero)
end
local function apart(a,b)
    local d=a.root.Position-b.root.Position
    assert(d.X*d.X+d.Z*d.Z>=25,"stacked arrivals")
end
local a,b = join(),join()
at(a,"Take")
at(b,"Take")
apart(a,b)
local first=a.root.Position
a.root.Position=first-vector.create(0,4,0)
coroutine.wrap(b.CharacterAdded.fire)(b.Character)
step()
apart(a,b)
assert(a.root.Position==first-vector.create(0,4,0))
act(a,"Take","fork")
act(a,"Carry","fork",false,true)
a.root.Position=anchors.Take.Position
act(a,"Carry","fork",true)
act(a,"Carry","pines")
act(b,"Take","fork")
act(b,"Spend","alone")
at(b,"Summit")
act(a,"Falls","pines")
a.root.Position=vector.create(0,-15,0)
tick()
at(a,"Fork")
act(a,"Pines","falls")
act(b,"Bell","ash")
act(b,"Return","shore")
at(b,"Take")
a.root.Position=vector.create(0,-15,0)
tick()
at(a,"Pines")
assert(a.Trial=="falls" and b.Trial=="shore")
act(a,"Falls","together")
coroutine.wrap(a.CharacterAdded.fire)(a.Character)
step()
at(a,"Falls")
act(a,"Bell","bloom")
act(a,"Return","shore")
at(a,"Take")
apart(a,b)
a.root.Position=vector.create(0,-20,0)
tick()
apart(a,b)
players.PlayerRemoving.fire(b)
assert(not b.CharacterAdded.fire)
act(b,"Take","shore")
print("Offline server callbacks passed: two players, range, rate, fall, reset, endings and exit")

local old=a.root.Position
coroutine.wrap(a.CharacterAdded.fire)(a.Character)
players.PlayerRemoving.fire(a)
step()
assert(a.root.Position==old and #pending==0)
local group={}
for i=1,16 do
    local guest=join()
    if i==1 then assert(guest.root.Position==first) end
    for _,other in group do apart(guest,other) end
    table.insert(group,guest)
end
for _,guest in group do players.PlayerRemoving.fire(guest) end
print("Shared court arrival, settled reset, fall, return and vacancy reuse passed")

do
    local changed=signal()
    local gui={AbsoluteSize={X=624,Y=740},GetPropertyChangedSignal=function(_,name)
        assert(name=="AbsoluteSize")
        return changed
    end}
    local Vector2={new=function(x,y) return {X=x,Y=y} end}
    local UDim2={new=function(x,dx,y,dy) return {scale=y,offset=dy} end}
    local panel={}
    -- OBJECTIVE_LAYOUT
    local function edges()
        local bottom=panel.Position.scale*gui.AbsoluteSize.Y+panel.Position.offset+(1-panel.AnchorPoint.Y)*78
        return bottom-78,bottom
    end
    for _,size in {{624,740},{1440,800},{740,360},{390,740}} do
        gui.AbsoluteSize={X=size[1],Y=size[2]}
        changed.fire()
        local top,bottom=edges()
        if size[2]==740 then
            assert(top>size[2]/2 and bottom<=size[2]-108)
        else
            assert(top==8 and bottom<size[2]/2)
        end
    end
    print("Objective cleared upper overlays and action bar, restored after resize")
end
