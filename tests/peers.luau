local function event()
    return {Connect = function(self, callback) self.fire = callback end}
end
local function avatar()
    local body = {IsA = function(_, kind) return kind == "BasePart" end}
    local joint = {IsA = function() return false end}
    body.Position = vector.zero
    return {DescendantAdded = event(), body = body, joint = joint,
        WaitForChild = function() return body end, FindFirstChild = function() return body end,
        IsDescendantOf = function() return true end,
        PivotTo = function(self, cf) body.Position = cf.Position end,
        SetAttribute = function(self,k,v) self[k] = v end,
        GetDescendants = function() return {body, joint} end}
end
local existing = {CharacterAdded = event(), Character = avatar()}
local roster = {PlayerAdded = event(), PlayerRemoving = event(), GetPlayers = function() return {existing} end}
local Vector3 = {zero = vector.zero}
local CFrame = {new = function(x,y,z) return {Position=vector.create(x,y,z)} end}
local workspace = {Start={CFrame=setmetatable({Position=vector.zero},{__mul=function(_,cf) return cf end})}}
local task = {spawn=function(f,c) f(c) end, wait=function() end}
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
assert(existing.Character.body.Position.X == 0)
local arrival = {CharacterAdded = event()}
roster.PlayerAdded.fire(arrival)
for _, participant in {arrival, existing, arrival} do
    local fresh = avatar()
    participant.Character = fresh
    participant.CharacterAdded.fire(fresh)
    verify(fresh)
    local a,b=existing.Character,arrival.Character
    assert(math.abs(a.body.Position.X-b.body.Position.X)>=5 and a.BenchLane == -b.BenchLane)
    assert(math.abs(fresh.body.Position.X)<=7 and fresh.body.AssemblyLinearVelocity==vector.zero)
end
local idle = arrival.Character.body.Position
roster.PlayerRemoving.fire(existing)
local replacement = {CharacterAdded=event(),Character=avatar()}
roster.PlayerAdded.fire(replacement)
assert(arrival.Character.body.Position == idle and replacement.Character.BenchLane == -arrival.Character.BenchLane)
assert(math.abs(replacement.Character.body.Position.X-idle.X)>=5)
local stale = avatar()
replacement.CharacterAdded.fire(stale)
assert(stale.BenchLane == nil)
print("Bench contact policy passed join, accessory and respawn checks")
