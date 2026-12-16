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

local function characterAdded(character)
    character.DescendantAdded:Connect(assign)
    for _, part in character:GetDescendants() do assign(part) end
end

local function playerAdded(player)
    player.CharacterAdded:Connect(characterAdded)
    if player.Character then characterAdded(player.Character) end
end

players.PlayerAdded:Connect(playerAdded)
for _, player in players:GetPlayers() do playerAdded(player) end
