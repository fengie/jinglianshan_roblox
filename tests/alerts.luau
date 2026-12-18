local mt={}
local function point(x,y,z) return setmetatable({X=x,Y=y,Z=z},mt) end
mt.__add=function(a,b) return point(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
mt.__sub=function(a,b) return point(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
mt.__mul=function(a,b) return point(a.X*b,a.Y*b,a.Z*b) end
mt.__unm=function(a) return a*-1 end
mt.__index=function(v,k)
    assert(k=="Magnitude")
    return math.sqrt(v.X*v.X+v.Y*v.Y+v.Z*v.Z)
end
local Vector3={new=point}
local Schedule=(function()
-- SAMPLER
end)()
local zone=Schedule.box(point(0,0,0),0,0)
local function make(role,seed)
    return Schedule.new(role,seed,10,{zone,zone,zone})
end
local function candidate(actor,range)
    return {actor=actor,range=range,face=point(1,0,0),point=point(0,0,0)}
end
local weak,guard,master=make("Keeper",1),make("Guard",2),make("Master",3)
local who,move,status=Schedule.alert(weak,{candidate(weak,4),candidate(guard,3),
    candidate(master,16)},"TempleGong",100,"Qi Condensation")
assert(who==master and move and status:find("Master"))
assert(weak.reaction.name=="Plead for peace")
assert(master.counter.at>101 and master.resources.stamina==88)
local mid,_,pack,walking=Schedule.sample(master,100.5)
assert(mid.X==6 and walking and pack.name=="Answer the alert")
assert(not Schedule.counter(master,100.5,error))
assert(Schedule.counter(master,master.counter.at,function(reach) return reach>=4 end)==move)
local back=Schedule.sample(master,master.rejoin-.01)
assert(back.X==0)
assert(not Schedule.counter(master,110,error))
local isolated=make("Keeper",4)
local alone,none,help=Schedule.alert(isolated,{candidate(isolated,4)},"TempleGong",100,"Qi Condensation")
assert(not alone and not none and help:find("reinforcements") and isolated.reaction.name=="Call for reinforcements")
local target,second,third=make("Keeper",5),make("Keeper",6),make("Keeper",7)
local response,_,call=Schedule.alert(target,{candidate(target,4),candidate(second,3),
    candidate(third,5)},nil,100,"Qi Condensation")
assert(response==second and call:find("reinforcements") and third.reaction.name=="Call for reinforcements")
local exhausted=make("Master",8)
Schedule.resources(exhausted,100).stamina=1
local backup=make("Guard",9)
assert(Schedule.alert(backup,{candidate(exhausted,8),candidate(backup,4)},nil,100,"Mortal")==backup)
local budget=Schedule.resources(backup,100)
assert(budget.stamina==88 and budget.qi==100)
print("NPC alert: strongest response, approach and return, pleading, backup call, stamina and counter bounds")
