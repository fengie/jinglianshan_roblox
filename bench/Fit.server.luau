-- Session-only sprint. Charge elapsed time at the previously granted speed.
local function advanceSprint(s,dt,moving,cultivator)
    s.stamina=math.clamp(s.stamina+dt*(if s.mode>0 then -10 else 10),0,100)
    s.qi=math.clamp(s.qi+dt*(if s.mode==2 then -20 else 10),0,100)
    s.tired=s.stamina==0 or (s.tired and s.stamina<25)
    s.spent=s.qi==0 or (s.spent and s.qi<25)
    s.mode=if not moving or not s.want or s.tired then 0
        elseif cultivator and not s.save and not s.spent then 2 else 1
end

-- Shared assembly court. The main gallery also keeps its source racks on display.
local snap = require(game.ServerStorage.Snap)
local kit = workspace.Kit
local exhibits = workspace:FindFirstChild("Exhibits")
if not exhibits then kit.Parent = game.ServerStorage end
local cases = {
    {"Portal","Lattice","Hip","Tea0"},
    {"Gallery","Balcony","Ridge","Orchard1"},
    {"Gate","Corner","Spire","Highland2"},
}
local current, stage = nil, 0
local prompt = Instance.new("ProximityPrompt")
prompt.ActionText = "Swap assembly"
prompt.MaxActivationDistance = 14
prompt.RequiresLineOfSight = false
prompt.HoldDuration = 0
prompt.Parent = workspace.Start

local function show(index)
    local recipe = cases[index]
    local trial = snap.new(nil,CFrame.new(0,0,96))
    assert(trial.reserve(0,0,1))
    local rejected, reason = trial.put(kit[recipe[4]],0,0)
    assert(not rejected and reason == "reserved")
    for x=-1,1 do
        for z=-1,1 do
            assert(trial.put(kit.Court,x,z))
        end
    end
    for x=-1,1 do
        local source = kit[if x==0 then recipe[1] else recipe[2]]
        local base = assert(trial.put(source,x,-2))
        assert(base:GetPivot().Position == Vector3.new(x*32,0,32))
        for y=1,index-1 do assert(trial.put(kit.Gallery,x,-2,y)) end
        assert(trial.put(kit[recipe[3]],x,-2,index))
    end
    for _,side in {-1,1} do
        assert(trial.put(kit[recipe[4]],side*2,-1,0,side))
    end
    local duplicate, why = trial.put(kit.Court,0,0)
    assert(not duplicate and why=="occupied")
    local floating, problem = trial.put(kit.Hip,2,1,1)
    assert(not floating and problem=="unsupported")
    if index == 1 then game.ServerStorage.Festival:Clone().Parent = trial.model end
    trial.model.Parent = workspace
    if current then current:Destroy() end
    current, stage = trial.model, index
    prompt.ObjectText = recipe[1] .. "  ·  " .. index .. "/3"
end
show(1)
local last = -math.huge
prompt.Triggered:Connect(function()
    local now = os.clock()
    if now - last < 0.4 then return end
    last = now
    show(stage%#cases+1)
end)

if not exhibits then game.ServerStorage.CloudPass.Parent = workspace end

-- The workshop is a fresh play session. Keep terrain writes inside its empty basin.
local water = workspace.Terrain
water.WaterColor = Color3.fromRGB(26,95,131)
water.WaterTransparency = .42
water.WaterReflectance = .86
water.WaterWaveSize = .09
water.WaterWaveSpeed = 5
water:FillBlock(CFrame.new(3072,254,-108),Vector3.new(248,4,112),Enum.Material.Water)

-- Workshop arrivals. Use floor distance so a player on another's head counts as occupied.
local players = game:GetService("Players")
local start = CFrame.new(0,4,96)
local function land(player, avatar, center, aisle)
    local occupied = {}
    for _, other in players:GetPlayers() do
        local c = other ~= player and other.Character
        local root = c and c:FindFirstChild("HumanoidRootPart")
        if root then table.insert(occupied,root.Position) end
    end
    local best, clearance = center, -1
    for _, z in if aisle then {0,4} else {0,6,-6} do
        for _, x in {-3,3,-9,9} do
            local target = center * CFrame.new(x,0,z)
            local nearest = math.huge
            for _, pos in occupied do
                local delta = target.Position - pos
                nearest = math.min(nearest,delta.X^2 + delta.Z^2)
            end
            if nearest > clearance then best, clearance = target, nearest end
            if clearance >= 25 then break end
        end
        if clearance >= 25 then break end
    end
    avatar:PivotTo(best)
    avatar.HumanoidRootPart.AssemblyLinearVelocity = Vector3.zero
    avatar.HumanoidRootPart.AssemblyAngularVelocity = Vector3.zero
end

local bindings = {}
local function join(player)
    if bindings[player] then return end
    local function spawnAtGate(avatar)
        if not avatar:WaitForChild("HumanoidRootPart",12) then return end
        local deadline = os.clock()+12
        while not avatar:IsDescendantOf(workspace) do
            if not bindings[player] or player.Character ~= avatar or os.clock() >= deadline then return end
            task.wait()
        end
        task.wait() -- The engine can place both characters on Start after CharacterAdded.
        if bindings[player] and player.Character == avatar and avatar:IsDescendantOf(workspace)
            and avatar:FindFirstChild("HumanoidRootPart") and not avatar:GetAttribute("AtLake")
            and not avatar:GetAttribute("InCourt") and not avatar:GetAttribute("Travelled") then
            land(player,avatar,start)
        end
    end
    bindings[player] = player.CharacterAdded:Connect(spawnAtGate)
    if player.Character then task.spawn(spawnAtGate,player.Character) end
end
players.PlayerAdded:Connect(join)
for _, player in players:GetPlayers() do join(player) end

-- A client can only move itself to a fixed workshop landing.
local visit = game.ReplicatedStorage.VisitCourt
local moved = setmetatable({}, {__mode="k"})
players.PlayerRemoving:Connect(function(player)
    if bindings[player] then bindings[player]:Disconnect() end
    bindings[player], moved[player] = nil, nil
end)
visit.OnServerEvent:Connect(function(player, destination)
    if not bindings[player] then return end
    local target,stop
    if destination ~= nil and destination ~= "Lake" then
        if not exhibits or type(destination) ~= "string" or #destination > 48 then return end
        if destination:sub(1,1) == "@" then
            local routes = game.ReplicatedStorage:FindFirstChild("Travel")
            stop = routes and routes:FindFirstChild(destination:sub(2))
            if not stop or not stop:IsA("Vector3Value") then return end
            local pos = stop.Value
            target = CFrame.new(pos.X,pos.Y,pos.Z)
        elseif destination ~= "Home" then
            local item = exhibits:FindFirstChild(destination) or kit:FindFirstChild(destination)
            if not item or not item:IsA("Model") or not item.PrimaryPart then return end
            local pos = item.PrimaryPart.Position
            target = CFrame.new(pos.X,4,pos.Z + (if item.Parent == kit then 21 else 10))
        end
    end
    local avatar = player.Character
    local body = avatar and avatar:FindFirstChildOfClass("Humanoid")
    local root = avatar and avatar:FindFirstChild("HumanoidRootPart")
    local now = os.clock()
    if not body or not root or body.Health <= 0 or body.SeatPart
        or now - (moved[player] or -math.huge) < .75 then return end
    moved[player] = now
    local lake = destination == "Lake" and not avatar:GetAttribute("AtLake")
    local visiting = destination == nil and not avatar:GetAttribute("InCourt")
    if stop then
        lake = math.abs(stop.Value.X-3072) < 200
        visiting = math.abs(stop.Value.X+640) < 180
    end
    avatar:SetAttribute("Travelled",true)
    land(player,avatar,target or (if lake then CFrame.new(3072,262,138) elseif visiting then CFrame.new(-640,4,183) else start),target ~= nil)
    avatar:SetAttribute("InCourt",visiting)
    avatar:SetAttribute("AtLake",lake)
end)

-- Sprint sessions
if game.ReplicatedStorage:FindFirstChild("Travel") then
    local run=game:GetService("RunService")
    local sprint=Instance.new("RemoteEvent")
    sprint.Name="Sprint"
    local sessions={}
    local function setup(p)
        if p:GetAttribute("Realm")==nil then p:SetAttribute("Realm","Mortal") end
        sessions[p]={stamina=100,qi=100,mode=0,switch=-math.huge}
    end
    players.PlayerAdded:Connect(setup)
    players.PlayerRemoving:Connect(function(p) sessions[p]=nil end)
    for _,p in players:GetPlayers() do setup(p) end
    local function update(p,s)
        while sessions[p]==s do
            local avatar=p.Character
            local root=avatar and avatar:FindFirstChild("HumanoidRootPart")
            local human=avatar and avatar:FindFirstChildOfClass("Humanoid")
            if not root or not human or human.Health<=0 or s.avatar~=avatar then s.want=false end
            local moving=false
            if s.want and not human.Sit and not root.Anchored then
                local v=root.AssemblyLinearVelocity
                moving=v.X*v.X+v.Z*v.Z>1
            end
            local now=os.clock()
            local previous=s.mode
            advanceSprint(s,now-s.time,moving,p:GetAttribute("Realm")=="Qi Condensation")
            s.time=now
            if previous~=s.mode then
                if previous==0 then s.base=human.WalkSpeed end
                if human and avatar==s.avatar then
                    human.WalkSpeed=if s.mode==2 then 36 elseif s.mode==1 then 24 else s.base
                end
            end
            local stamina,qi=math.round(s.stamina),math.round(s.qi)
            if previous~=s.mode or stamina~=s.lastStamina or qi~=s.lastQi then
                sprint:FireClient(p,stamina,qi,s.mode)
                s.lastStamina,s.lastQi=stamina,qi
            end
            if not s.want and s.stamina==100 and s.qi==100 then break end
            task.wait(.2)
        end
        s.time=nil
    end
    sprint.OnServerEvent:Connect(function(p,request)
        local s=sessions[p]
        if not s then return end
        if request=="realm" and run:IsStudio() and os.clock()-s.switch>=1 then
            s.switch=os.clock()
            p:SetAttribute("Realm",if p:GetAttribute("Realm")=="Mortal" then "Qi Condensation" else "Mortal")
        elseif request=="spar" and run:IsStudio() and os.clock()-(s.lastHit or -math.huge)>=1 then
            -- Gallery defenders are local. Only the requesting tester can take damage.
            s.lastHit=os.clock()
            local body=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
            if body and body.Health>0 then body:TakeDamage(8) end
        elseif request=="stop" then
            s.want=false
        elseif request=="run" or request=="save" then
            if s.avatar~=p.Character then s.mode=0 end
            s.avatar,s.want,s.save=p.Character,true,request=="save"
            if not s.time then
                s.time=os.clock()
                task.spawn(update,p,s)
            end
        end
    end)
    sprint.Parent=game.ReplicatedStorage
end
-- Studio sample
local run = game:GetService("RunService")
if run:IsStudio() then
    local stats = game:GetService("Stats")
    local roster = game:GetService("Players")
    local changed = false
    local function markChanged() changed = true end
    roster.PlayerAdded:Connect(markChanged)
    roster.PlayerRemoving:Connect(markChanged)
    local elapsed, samples, slow, peak = 0, 0, 0, 0
    run.Heartbeat:Connect(function(dt)
        elapsed += dt
        samples += 1
        peak = math.max(peak,dt)
        if dt > .05 then slow += 1 end
        if elapsed < 30 then return end
        if changed then
            print("Kit server excluded. Players changed during window.")
            changed = false
        else
            print(string.format("Kit server %.1fs players=%d steps=%d over50ms=%d maxMs=%.1f instances=%d heapKB=%.0f processMB=%.1f sendKbps=%.1f",
                elapsed,#roster:GetPlayers(),samples,slow,peak*1000,stats.InstanceCount,
                gcinfo(),stats:GetTotalMemoryUsageMb(),stats.DataSendKbps))
        end
        elapsed, samples, slow, peak = 0, 0, 0, 0
    end)
end
