local Players = game:GetService("Players")
local Trial = require(game.ReplicatedStorage.Trial)
local anchors = workspace:WaitForChild("Stations")
local states, last, bindings = {}, {}, {}

local function move(player, character)
    local state = states[player]
    if not state or character ~= player.Character then return end
    local part = anchors[Trial.checkpoints[state]]
    character:PivotTo(part.CFrame * CFrame.new(0, 4, 3))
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
        move(player, character)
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
