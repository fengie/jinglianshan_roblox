local Players = game:GetService("Players")
local Trial = require(game.ReplicatedStorage.Trial)
local anchors = workspace:WaitForChild("Stations")
local states, last, bindings = {}, {}, {}

-- Check occupancy only on arrival. Keep the first pair in prompt range.
-- Rows are court-relative because the summit anchor sits six studs forward.
local function arrival(player, checkpoint)
    local part = anchors[checkpoint]
    local occupied = {}
    for other in states do
        local c = other ~= player and other.Character
        local root = c and c:FindFirstChild("HumanoidRootPart")
        if root and (root.Position - part.Position).Magnitude < 32 then
            table.insert(occupied, root.Position)
        end
    end
    local best, clearance = nil, -1
    local summit = checkpoint == "Summit"
    for _, z in {4, 9, -4, -9} do
        for _, x in {-3, 3, -8, 8} do
            -- Keep clear of the return lantern.
            if summit and x == 8 and z == 4 then continue end
            local target = part.CFrame * CFrame.new(x, 4, z - (summit and 6 or 0))
            local nearest = math.huge
            for _, position in occupied do
                local delta = target.Position - position
                nearest = math.min(nearest, delta.X^2 + delta.Z^2)
            end
            if nearest >= 25 then return target end
            if nearest > clearance then best, clearance = target, nearest end
        end
    end
    return best
end

local function move(player, character)
    local state = states[player]
    if not state or character ~= player.Character then return end
    character:PivotTo(arrival(player, Trial.checkpoints[state]))
    local root = character:FindFirstChild("HumanoidRootPart")
    if root then root.AssemblyLinearVelocity = Vector3.zero end
end

local function join(player)
    if states[player] then return end
    states[player] = "shore"
    player:SetAttribute("Trial", "shore")
    local function loaded(character)
        if not character:WaitForChild("HumanoidRootPart", 12) then
            warn("ERROR Character root unavailable. Reset character to retry.")
            return
        end
        -- CharacterAdded can precede engine placement on the spawn pad.
        local deadline = os.clock() + 12
        while not character:IsDescendantOf(workspace) do
            if player.Character ~= character or not states[player] or os.clock() >= deadline then return end
            task.wait()
        end
        task.wait()
        if character:IsDescendantOf(workspace) then move(player, character) end
    end
    bindings[player] = player.CharacterAdded:Connect(loaded)
    if player.Character then task.spawn(loaded, player.Character) end
end
Players.PlayerAdded:Connect(join)
for _, player in Players:GetPlayers() do join(player) end
Players.PlayerRemoving:Connect(function(player)
    if bindings[player] then bindings[player]:Disconnect() end
    states[player], last[player], bindings[player] = nil, nil, nil
end)

for name, info in Trial.prompts do
    local station = anchors[name]
    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText, prompt.ObjectText = info[2], info[3]
    prompt.RequiresLineOfSight = false
    prompt.MaxActivationDistance = (name == "Spend" or name == "Carry") and 6 or 10
    prompt.HoldDuration = 0.35
    prompt.Enabled = true
    prompt.Triggered:Connect(function(player)
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local human = character and character:FindFirstChildOfClass("Humanoid")
        local state = states[player]
        if not state or not root or not human or human.Health <= 0 then return end
        if (root.Position - station.Position).Magnitude > prompt.MaxActivationDistance + 1 then return end
        local nextState = Trial.accepts(state, name)
        if not nextState or os.clock() - (last[player] or -1) < 0.25 then return end
        states[player], last[player] = nextState, os.clock()
        player:SetAttribute("Trial", nextState)
        if nextState == "alone" or nextState == "shore" then move(player, character) end
    end)
    prompt.Parent = station
end

-- Recover a fall without losing the choice or touching another player.
while task.wait(0.25) do
    for player in states do
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if root and root.Position.Y < -10 then move(player, character) end
    end
end
