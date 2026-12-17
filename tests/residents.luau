-- Exercise the real route sampler with the small Vector3 subset it uses.
local mt = {}
local function point(x,z)
    return setmetatable({x=x,z=z},mt)
end
mt.__sub = function(a,b) return point(a.x-b.x,a.z-b.z) end
mt.__mul = function(a,b) return point(a.x*b,a.z*b) end
mt.__index = function(v,key)
    if key=="Magnitude" then return math.sqrt(v.x*v.x+v.z*v.z) end
    if key=="Unit" then return v*(1/v.Magnitude) end
    assert(key=="Lerp")
    return function(a,b,t)
        return point(a.x+t*(b.x-a.x),a.z+t*(b.z-a.z))
    end
end

-- SAMPLER

for seed=1,32 do
    local actor = {seed=seed,points={point(0,32),point(0,55),point(13,55)}}
    local last
    local poses = {}
    local entered,exited = false,false
    for tick=1,1800 do
        local clock = 1800000000+tick/20
        local p,heading,pose = sample(actor,clock)
        local again = sample(actor,clock)
        assert(p.x==again.x and p.z==again.z)
        assert(math.abs(heading.Magnitude-1)<.001)
        assert(p.x>=-1e-6 and p.x<=13+1e-6 and p.z>=32-1e-6 and p.z<=55+1e-6)
        assert(p.x==0 or p.z==55, "cut through a door jamb")
        if last then assert((last-p).Magnitude<.601,"jump in route") end
        if p.z==32 then entered=true end
        if math.abs(p.x-13)<1e-6 then exited=true end
        poses[pose] = true
        last = p
    end
    assert(entered and exited and poses[0] and poses[1] and poses[2] and poses[3])
end
print("32 routes replayed with continuous door turns, variable rests and three gestures")
