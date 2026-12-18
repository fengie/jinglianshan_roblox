-- CheckBench only. A walker must never carry an idle viewer off spawn.
local physics = game:GetService("PhysicsService")
local players = game:GetService("Players")
local group = "BenchPlayers"
if not physics:IsCollisionGroupRegistered(group) then
    physics:RegisterCollisionGroup(group)
end
physics:CollisionGroupSetCollidable(group, group, false)

local function assign(part)
    if part:IsA("BasePart") then
        part.CollisionGroup = group
    end
end

-- Reserve before yielding. A second join must never move the first viewer.
local slots = {}
local function playerAdded(player)
    for _, owner in slots do if owner == player then return end end
    local slot = 1
    while slots[slot] do slot += 1 end
    slots[slot] = player
    local function characterAdded(character)
        character.DescendantAdded:Connect(assign)
        for _, part in character:GetDescendants() do assign(part) end
        if slot > 2 or not character:WaitForChild("HumanoidRootPart", 12) then return end
        local deadline = os.clock() + 12
        repeat
            task.wait() -- Allow engine placement on Start, as in the gallery.
            if slots[slot] ~= player or player.Character ~= character or os.clock() >= deadline then return end
        until character:IsDescendantOf(workspace)
        local root = character:FindFirstChild("HumanoidRootPart")
        if not root then return end
        local peer = slots[3-slot]
        local other = peer and peer.Character and peer.Character:FindFirstChild("HumanoidRootPart")
        local start = workspace.Start.CFrame
        local lane = if slot == 1 then -2.6 else 2.6
        local x = if peer then lane else 0
        if other and math.abs(other.Position.X - start.Position.X - x) < 5 then
            local dx = other.Position.X - start.Position.X
            x = if math.abs(dx) <= .5 then math.sign(lane)*5.5 elseif dx > 0 then -5.5 else 5.5
        end
        character:PivotTo(start * CFrame.new(x, 3, 0))
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        character:SetAttribute("BenchLane", lane)
    end
    player.CharacterAdded:Connect(characterAdded)
    if player.Character then task.spawn(characterAdded,player.Character) end
end

players.PlayerRemoving:Connect(function(player)
    for slot, owner in slots do
        if owner == player then slots[slot] = nil end
    end
end)
players.PlayerAdded:Connect(playerAdded)
for _, player in players:GetPlayers() do playerAdded(player) end
