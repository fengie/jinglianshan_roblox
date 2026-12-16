local function event()
    return {Connect = function(self, callback) self.fire = callback end}
end
local function avatar()
    local body = {IsA = function(_, kind) return kind == "BasePart" end}
    local joint = {IsA = function() return false end}
    return {DescendantAdded = event(), body = body, joint = joint,
        GetDescendants = function() return {body, joint} end}
end
local existing = {CharacterAdded = event(), Character = avatar()}
local roster = {PlayerAdded = event(), GetPlayers = function() return {existing} end}
local registered, isolated
local services = {Players = roster, PhysicsService = {
    IsCollisionGroupRegistered = function(_, name) return registered == name end,
    RegisterCollisionGroup = function(_, name) registered = name end,
    CollisionGroupSetCollidable = function(_, a, b, enabled)
        isolated = a == registered and b == registered and enabled == false
    end,
}}
local game = {GetService = function(_, name) return services[name] end}
-- SERVER_SOURCE
assert(isolated and registered == "BenchPlayers")
local function verify(model)
    assert(model.body.CollisionGroup == registered and model.joint.CollisionGroup == nil)
    local handle = avatar().body
    model.DescendantAdded.fire(handle)
    assert(handle.CollisionGroup == registered)
end
verify(existing.Character)
local arrival = {CharacterAdded = event()}
roster.PlayerAdded.fire(arrival)
for _, participant in {arrival, existing, arrival} do
    local fresh = avatar()
    participant.CharacterAdded.fire(fresh)
    verify(fresh)
end
print("Bench contact policy passed join, accessory and respawn checks")
