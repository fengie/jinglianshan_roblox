local Instance = {new=function() return {} end}
local mt = {__mul=function(a,b)
    return setmetatable({x=a.x+b.x,y=a.y+b.y,z=a.z+b.z,r=a.r+b.r},getmetatable(a))
end}
local CFrame = {
    new=function(x,y,z) return setmetatable({x=x,y=y,z=z,r=0},mt) end,
    Angles=function(_,yaw) return setmetatable({x=0,y=0,z=0,r=yaw},mt) end,
}
local api = (function()
-- SNAP
end)()
local function piece(kind)
    return {PrimaryPart=true,Kind={Value=kind},Clone=function()
        return {PivotTo=function(self,p) self.pose=p end}
    end}
end
local origin = CFrame.new(16,0,-16)
local layout = api.new({},origin)
local floor, bay, roof, patch = piece("Clear"),piece("Bay"),piece("Roof"),piece("Patch")
assert(layout.reserve(0,0,1))
for x=-1,1 do
    for z=-1,1 do
        assert(not layout.put(patch,x,z))
        assert(layout.put(floor,x,z))
        assert(not layout.put(bay,x,z,1))
    end
end
assert(not layout.reserve(-2,0,1))
assert(layout.put(patch,-2,0))
assert(not layout.put(roof,2,0))
assert(not layout.put(bay,2,0,1))
for n=0,3 do
    local p = assert(layout.put(bay,2,0,n,n)).pose
    assert(p.x==80 and p.y==16*n and p.z==-16 and p.r==n*math.pi/2)
end
assert(layout.put(roof,2,0,4))
assert(not layout.put(roof,2,0,4))
assert(not layout.put(bay,2,0,5))
assert(not pcall(layout.put,bay,.5,1))
assert(not pcall(layout.put,bay,2,0,-1))
assert(not bay.pose)
print("Snap passed reservations, rollback, transforms, stack support and duplicate checks.")
