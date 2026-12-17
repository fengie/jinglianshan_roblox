local mt = {}
local function point(x,y,z) return setmetatable({X=x,Y=y,Z=z},mt) end
local Vector3 = {new=point}
mt.__sub = function(a,b) return point(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
mt.__add = function(a,b) return point(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
mt.__mul = function(a,b) return point(a.X*b,a.Y*b,a.Z*b) end
mt.__index = function(v,key)
    if key=="Magnitude" then return math.sqrt(v.X*v.X+v.Z*v.Z) end
    assert(key=="Unit")
    return v*(1/v.Magnitude)
end
local Schedule = (function()
-- SAMPLER
end)()
local box = Schedule.box
local zones = {box(point(0,0,35),4,8),box(point(-7,0,56),6,2),box(point(10,0,56),6,2)}
local function make(role,seed)
    return Schedule.new(role,seed,10,zones,56,2)
end
local total,odd,dayTeach,nightTeach = 0,0,0,0
for _,role in {"Keeper","Guard","Disciple","Master","Elder"} do
    for seed=1,12 do
        local actor = make(role,seed)
        local prev,oldK,oldEnd
        local seen = {}
        for tick=0,10800 do
            local t = 1800000360+tick*.1
            local pos,heading,pack = Schedule.sample(actor,t)
            assert(math.abs(heading.Magnitude-1)<.001)
            assert(pos.Z>=55 or math.abs(pos.X)<=2)
            if prev then assert((pos-prev).Magnitude<=1.401) end
            prev = pos
            if actor.k==oldK then
                assert(rawequal(oldEnd,actor.to))
            else
                local replay,_,again = Schedule.sample(make(role,seed),t)
                assert((pos-replay).Magnitude<.001 and pack==again)
                seen[actor.to.X]=true
                oldK,oldEnd = actor.k,actor.to
                if role=="Master" then
                    total+=1
                    if pack.pose=="Balance" then odd+=1 end
                    if pack.name=="Demonstrate a stance" then
                        local h = (actor.k*10-actor.offset)%1080
                        if h>=270 and h<810 then dayTeach+=1 else nightTeach+=1 end
                    end
                end
            end
        end
        local count=0
        for _ in seen do count+=1 end
        assert(count>90)
    end
end
print("master legs, playful, day lessons, night lessons",total,odd,dayTeach,nightTeach)
assert(odd>5 and odd<total*.06 and dayTeach>200 and nightTeach==0)
local actor = make("Master",281)
local now = 110-actor.offset-.01
local before = Schedule.sample(actor,now)
assert(Schedule.interrupt(actor,"Greet",now))
assert(actor.k==nil)
local p,_,pack = Schedule.sample(actor,now+.2)
assert((p-before).Magnitude<.001 and pack.pose=="Bow")
assert(Schedule.interrupt(actor,"Hit",now+.2))
assert(not Schedule.interrupt(actor,"Greet",now+.3))
assert(not Schedule.interrupt(actor,"Hit",now+.4))
local q,_,brace = Schedule.sample(actor,now+1.78)
assert((q-before).Magnitude<.001 and brace.pose=="Brace")
for tick=18,120 do
    local pos = Schedule.sample(actor,now+tick*.1)
    assert((pos-q).Magnitude<1.76)
    q = pos
end
assert((q-Schedule.sample(make("Master",281),now+12)).Magnitude<.001)
local fixed = box(point(0,0,0),0,0)
local still = Schedule.new("Guard",1,4,{fixed,fixed,fixed})
assert(Schedule.sample(still,50).Magnitude==0)
