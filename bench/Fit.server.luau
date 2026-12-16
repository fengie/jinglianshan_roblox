-- A disposable fit test, never installed in the main game.
local snap = require(game.ServerStorage.Snap)
local kit = workspace.Kit
kit.Parent = game.ServerStorage -- Keep the sightline through the gate clear during Play.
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

game.ServerStorage.CloudPass.Parent = workspace
