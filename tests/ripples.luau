local Vector3 = {new=vector.create}
local Enum = {Material={Neon=1,SmoothPlastic=2}}
local lines = {}
local Instance = {new=function()
    local line = {}
    table.insert(lines,line)
    return line
end}
local eye = {Position=vector.create(3072,300,10)}
local workspace = {CurrentCamera={CFrame=eye}}
local tick
local heartbeat = {}
function heartbeat:Connect(callback)
    assert(not tick)
    tick = callback
    return {Disconnect=function() tick = nil end}
end
local game = {GetService=function() return {Heartbeat=heartbeat} end}
local lake = {Horizon={GetChildren=function()
    return table.create(80,{Name="Screen1",Position=vector.create(3072,300,-204),Size=vector.create(30,3,1)})
end}}
-- MIRROR
local sample = {x=3072,z=-204,depth=44,width=30,offset=0,step=3}
local pos,size = project(eye.Position,sample)
assert(pos.Z == -97 and size.X == 15)
assert(not project(vector.create(3072,255,-40),sample))
assert(not project(vector.create(3072,265,140),sample))
assert(not project(vector.create(3400,300,10),sample))
local beacon = {x=3094,z=-156,depth=12,width=4.5,offset=0,step=7/3}
for _,height in {262,265,270} do
    local reflected = project(vector.create(3072,height,-36),beacon)
    assert(reflected and reflected.Z < -55 and reflected.X > 3072)
end
glints({})
tick(1)
assert(#lines == 48 and lines[1].Position.Z == -97)
local initial = lines[1].Position
eye.Position = vector.create(3092,300,10)
tick(.01)
assert(lines[1].Position == initial)
tick(.04)
assert(math.abs(lines[1].Position.X-initial.X-10)<.001)
eye.Position = vector.create(3072,255,-40)
tick(.05)
assert(lines[1].Transparency == 1)
eye.Position = vector.create(3072,300,10)
tick(.05)
assert(lines[1].Position == initial and lines[1].Transparency < 1 and #lines == 48)
stopRipples()
stopRipples()
assert(not tick)
print("Mirror projection, lateral motion, update cap, clipping, reuse and disconnect passed")

for visit=1,256 do
    table.clear(lines)
    glints({})
    for frame=1,60 do
        eye.Position=vector.create(3072+frame,300,10)
        tick(1/60)
    end
    assert(#lines==48)
    stopRipples()
    assert(not tick)
end
print("256 lake visits, 15360 moving frames, no surviving heartbeat callbacks")
