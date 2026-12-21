-- Gallery arrivals belong to Fit. A walker must never carry an idle viewer off spawn.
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
        if player.Character == character then
            character:SetAttribute("BenchLane", if slot%2 == 1 then -2.6 else 2.6)
        end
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
