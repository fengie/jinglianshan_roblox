local mt = {}
local function point(x,y,z) return setmetatable({X=x,Y=y,Z=z},mt) end
local Vector3 = {new=point}
mt.__sub = function(a,b) return point(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
mt.__add = function(a,b) return point(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
mt.__mul = function(a,b) return point(a.X*b,a.Y*b,a.Z*b) end
mt.__index = function(v,key)
    if key=="Magnitude" then return math.sqrt(v.X*v.X+v.Y*v.Y+v.Z*v.Z) end
    if key=="Dot" then return function(a,b) return a.X*b.X+a.Y*b.Y+a.Z*b.Z end end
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
do
    local start,rest = Schedule.courtesy(actor,now)
    local head,hands,free = Schedule.courtesy(actor,now+.22)
    local nod,lift,held = Schedule.courtesy(actor,now+.48)
    local _,sash,late = Schedule.courtesy(actor,now+.92)
    local done,lowered,settled = Schedule.courtesy(actor,now+1.2)
    local blink,quiet=Schedule.expression(actor,now+.48)
    local open,smile=Schedule.expression(actor,now+.98)
    local lid,lip,lift=Schedule.expression(actor,now+.16)
    local reset,release,restBrow=Schedule.expression(actor,now+1.2)
    assert(lid==0 and lip==0 and lift==1 and restBrow==0)
    assert(Schedule.hair(actor,now)==0 and Schedule.hair(actor,now+1.2)==0)
    assert(Schedule.hair(actor,now+.22)>.5 and Schedule.hair(actor,now+.68)<-.36)
    assert(blink==1 and quiet==0 and open==0 and smile==1 and reset==0 and release==0)
    assert(start==0 and rest==0 and head>hands and hands>0)
    assert(free<hands and held>.99 and late>sash and settled==0)
    assert(nod>.99 and lift>.99 and done==0 and lowered==0)
end
assert(actor.k==nil)
local p,_,pack = Schedule.sample(actor,now+.2)
assert((p-before).Magnitude<.001 and pack.pose=="Bow")
assert(Schedule.interrupt(actor,"Hit",now+.2))
assert(Schedule.courtesy(actor,now+.21)==0)
assert(Schedule.expression(actor,now+.48)==0)
assert(select(3,Schedule.expression(actor,now+.21))==0)
assert(Schedule.hair(actor,now+.21)==0)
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

-- Drive the shipping presentation loop, including its scheduling decisions.
local prototype = true
local residents = {}
local created, writes,poses = 0,0,0
local cf = {}
cf.__index=cf
local blends=0
function cf:Lerp(other,alpha)
    assert(alpha>0 and alpha<1)
    blends+=1
    return other
end
local turn = {LookVector=point(0,0,-1)}
function turn:Lerp(other) return other end
cf.__mul = function(a,b) return setmetatable({p=a.p,Rotation=b,LookVector=b.LookVector},cf) end
local sampledPitch
local CFrame = {
    lookAt=function(p,q)
        local r=setmetatable({LookVector=(q-p).Unit},{__index=turn})
        return {p=p,Rotation=r,LookVector=r.LookVector}
    end,
    new=function(p) return setmetatable({p=p},cf) end,
    Angles=function(pitch) if sampledPitch then table.insert(sampledPitch,pitch) end return turn end
}
local function create(actor)
    created+=1
    actor.root=setmetatable({},{__newindex=function(_,key,val)
        assert(key=="CFrame")
        writes+=1
        if actor.out then actor.jump=math.max(actor.jump,(val.p-actor.out).Magnitude) end
        actor.out=val.p
    end})
    local joint={}
    actor.joints={{setmetatable({}, {__index=joint,__newindex=function(_,key,val)
        poses+=1
        joint[key]=val
    end}),CFrame.new(),turn}}
end
-- STEP
local view={Position=point(0,0,300),LookVector=point(0,0,-1)}
-- A real court visit stalled for 221 ms. Follow the authored corner once
-- per frame, recover to the unchanged timetable and keep hit timing immediate.
for _,hz in {25,36,60,120} do
    local a=make("Disciple",4)
    a.jump=0
    Schedule.assign(a,{path={{0,0,0},{16,0,0},{16,0,64}},start=0,pace=16,
        pose="Look",name="Hall"},point(0,0,0))
    local list={a}
    residents.profile={far=0,gap=0,burst=0,created=0}
    residents.step(list,view,.95)
    local before=writes
    residents.step(list,view,1.195)
    assert(writes==before+1 and residents.profile.gap>.24)
    assert(a.jump<=1 and a.point.Z<.001,"first corner step "..a.jump)
    for i=1,2*hz do
        local t=1.195+i/hz
        residents.step(list,view,t)
        assert(a.jump<=1 and (a.point.X==16 or a.point.Z==0))
    end
    assert(math.abs(a.point.Z-16*(a.tickAt-1))<.001)
    residents.step(list,view,3.416)
    local held=a.point
    assert(Schedule.interrupt(a,"Hit",3.417))
    residents.step(list,view,3.418)
    residents.step(list,view,4)
    assert(a.pose=="Brace" and a.jump<=1 and (held-a.point).Magnitude<.001)
    Schedule.assign(a,{path={{4,0,0},{24,0,0}},start=5.1,pace=16,
        pose="Look",name="Next"},point(0,0,0))
    residents.step(list,view,5.1)
    assert(a.point.X==4 and a.pose=="Walk")
end
do
    local a=make("Disciple",4)
    a.jump,a.nextUpdate=0,0
    local list={a}
    local face=point(1,0,0)
    residents.step(list,view,10)
    assert(Schedule.interrupt(a,"Hit",10.001,face))
    residents.step(list,view,10.002)
    a.advance={origin=a.point,face=face,distance=18,start=10.002,speed=36}
    local before=poses
    for i=1,24 do residents.step(list,view,10.002+i/36) end
    assert(poses-before==24 and blends==24 and a.pose=="Brace")
    residents.step(list,view,10.75)
    residents.step(list,view,10.78)
    assert(blends==24 and poses-before==25)
end
print("Court stall recovery passed at 25, 36, 60 and 120 Hz")

-- Same patrol at approach distance, across the plaza and behind the camera.
for _,hz in {25,30,36,60,120} do
    for _,distance in {32,220,320,-320} do
        local a=make("Guard",4)
        a.jump,a.nextUpdate=0,0
        local camera={LookVector=view.LookVector}
        local list={a}
        local last,changes,walks,longest=nil,0,0,0
        local start=poses
        for tick=1,12*hz do
            local now=1800000000+tick/hz
            camera.Position=(a.point or zones[1].center)+point(0,0,distance)
            local prior=poses
            residents.step(list,camera,now)
            assert(poses-prior<=1)
            if a.walking then
                walks+=1
                if last then longest=math.max(longest,now-last) end
                if poses>prior then last=now changes+=1 end
            else last=nil end
        end
        assert(walks>hz)
        if distance<0 then assert(poses-start<=12*6)
        elseif distance>232 then assert(poses-start<=12*16)
        else
            assert(longest<=math.ceil(hz/30)/hz+.002,longest)
            assert(changes<=12*31 and changes>10)
        end
    end
end

for _,fps in {25,30,36,60,90,144} do
    local actors={}
    created,writes,poses=0,0,0
    residents.profile={far=0,gap=0,burst=0,created=0}
    for i=1,16 do
        local actor=make("Disciple",i)
        actor.nextUpdate,actor.jump=0,0
        table.insert(actors,actor)
    end
    for tick=1,fps*12 do
        local previous=created
        residents.step(actors,view,1800000000+tick/fps)
        assert(created-previous<=1)
    end
    local profile=residents.profile
    assert(created==16 and profile.created==16 and profile.far>100)
    assert(profile.gap<=math.ceil(fps/60)/fps+.002,profile.gap)
    assert(writes<=16*12*61 and poses<=16*12*16)
    for _,actor in actors do assert(actor.jump<.8,actor.jump) end
    local t=1800000012
    local away={Position=view.Position,LookVector=point(0,0,1)}
    local before=writes
    for i=1,fps do residents.step(actors,away,t+i/fps) end
    assert(writes-before<=16*6)
    residents.step(actors,view,t+1.001)
    for _,actor in actors do assert(not actor.hidden) end
    assert(Schedule.interrupt(actors[1],"Hit",t+1.002))
    residents.step(actors,view,t+1.003)
    assert(actors[1].pose=="Brace")
    before=writes
    residents.step(actors,view,t+4)
    assert(writes-before<=16)
    table.clear(actors)
    before=writes
    residents.step(actors,view,t+5)
    assert(writes==before)
    print("Presentation",fps,"fps, max visible walking gap",profile.gap)
end

do
    local styles={"TempleGong","BronzeUrn","TeaCounter","SpiceBins","WaterTrough"}
    for _,school in styles do
        for rank=0,3 do
            local seen={}
            for seed=1,80 do
                local f=Schedule.fighter(seed,school,rank)
                assert(#f.moves==rank+1)
                local a=make("Disciple",seed)
                a.fighter=f
                local m=assert(Schedule.challenge(a,school,10,point(1,0,0),4))
                assert(not Schedule.challenge(a,school,10.1,nil,4))
                assert(not Schedule.counter(a,10.1,error))
                assert(Schedule.counter(a,10+m.wind,function(r) return r>=4 end)==m)
                assert(not Schedule.counter(a,10.6,error))
                seen[m.name]=true
                local _,_,pack=Schedule.sample(a,12)
                assert(pack~=m)
                assert(Schedule.challenge(a,school,13,nil,6))
                local t=a.counter.at
                assert(not Schedule.counter(a,t,function() return false end) and not a.counter)
            end
            local n=0
            for _ in seen do n+=1 end
            assert(n==rank+1)
        end
    end
    print("sparring: five schools, four ranks, 1600 identities, guard, counter, evade and resume")
end

do
    local rules=(function()
        -- RULES
    end)()
    local forward=point(1,0,0)
    for _,hz in {10,30,60,120} do
        local a=make("Disciple",25)
        local start=Schedule.sample(a,10)
        local d=Schedule.beginDrill(rules,a,"TeaCounter",10,forward,3)
        local landed,decisions=0,0
        for tick=1,12*hz do
            local now=10+tick/hz
            local state=Schedule.drillStep(d,now,3,forward,true)
            if state then decisions+=1 end
            if state=="Contact" then landed+=1 end
            local pos,_,_,walking=Schedule.sample(a,now)
            assert((pos-start).Magnitude<.001)
            if d.done then break end
            assert(not walking and d.defender.target=="visitor")
        end
        assert(landed==5 and d.done and d.visitor.dead and decisions<55 and not a.counter)
        assert(not Schedule.drillStep(d,25,3,forward,true))
    end
    for _,role in {"Keeper","Disciple"} do
        local runner=make(role,4)
        local duel=Schedule.beginDrill(rules,runner,"TeaCounter",10,forward,3)
        assert(Schedule.drillStep(duel,duel.nextAt,16,forward,false)=="Evaded")
        local now=duel.nextAt
        local base=Schedule.sample(runner,now)
        local checked=0
        local function clear(_,delta)
            checked+=1
            return delta.X==12
        end
        assert(Schedule.drillStep(duel,now,16,forward,false,clear)=="Pursue")
        local speed=if role=="Keeper" then 24 else 36
        local mid,_,_,walking=Schedule.sample(runner,now+.1)
        assert(walking and math.abs(mid.X-base.X-speed*.1)<.001)
        assert(math.abs(duel.defender.stamina-(100-120/speed))<.001)
        assert((duel.defender.qi==0)==(role=="Keeper"))
        local stop=now+12/speed
        local at=Schedule.sample(runner,stop)
        assert(math.abs(at.X-base.X-12)<.001)
        assert(checked==1)
        Schedule.endDrill(duel,stop)
        assert((Schedule.sample(runner,stop)-at).Magnitude<.001)
        assert((Schedule.sample(runner,stop+1)-base).Magnitude<.001)
        assert(not runner.advance)
    end
    local cautious=make("Guard",7)
    local check=Schedule.beginDrill(rules,cautious,"TempleGong",10,forward,3)
    Schedule.drillStep(check,check.nextAt,16,forward,false)
    local function blocked() return false end
    assert(Schedule.drillStep(check,11.5,16,forward,false,blocked)=="Search")
    assert(not cautious.advance and check.defender.qi==100 and check.defender.stamina==100)
    local function unexpected() error("range gate skipped") end
    assert(Schedule.drillStep(check,12,25,forward,false,unexpected)=="Search")
    assert(Schedule.drillStep(check,check.defender.untilTime,16,forward,false,unexpected)=="Finished")
    assert(not cautious.advance and not check.defender.target)
    local a=make("Keeper",2)
    local d=Schedule.beginDrill(rules,a,nil,10,forward,3)
    assert(Schedule.drillStep(d,d.nextAt,3,forward*-1,true)=="Evaded")
    assert(d.visitor.hp==100)
    assert(Schedule.drillStep(d,11,15,nil,false)=="Search")
    assert(Schedule.drillStep(d,22.99,3,forward,true)=="Guard")
    assert(Schedule.drillStep(d,d.nextAt,3,forward,false)=="Evaded")
    local deadline=d.defender.untilTime
    assert(Schedule.drillStep(d,deadline,3,forward,true)=="Finished")
    assert(not d.defender.target and not a.counter)
    local b=make("Master",4)
    local old=Schedule.beginDrill(rules,b,nil,10,forward,3)
    b.duty={}
    b.fighter=nil
    b.counter="replacement"
    assert(Schedule.drillStep(old,11,3,forward,true)=="Finished" and b.counter=="replacement")
    local c=make("Guard",8)
    local match=Schedule.beginDrill(rules,c,nil,10,forward,3)
    for i=1,4 do assert(Schedule.drillPalm(match,10+i*.2)=="Fight") end
    assert(Schedule.drillPalm(match,11)=="Plead" and match.done and not c.counter)
    assert(not Schedule.drillPalm(match,12))
    for _,trait in {true,false} do
        local fixed=make("Guard",if trait then 8 else 1)
        fixed.steadfast=trait
        local training=Schedule.beginDrill(rules,fixed,nil,10,forward,3)
        assert(training.defender.steadfast==trait)
    end
    local _,_,gesture,walking=Schedule.sample(c,11.5)
    assert(gesture.name=="Yield" and gesture.pose=="Bow" and not walking and not Schedule.beginDrill(rules,c,nil,11.5,forward,3))
    assert(Schedule.beginDrill(rules,c,nil,12.5,forward,3))
    for _,role in {"Guard","Keeper","Master","Elder","Disciple"} do
        local stood=0
        for seed=1,100 do
            local resident=make(role,seed)
            local bout=Schedule.beginDrill(rules,resident,nil,10,forward,3)
            for i=1,4 do assert(Schedule.drillPalm(bout,10+i*.2)=="Fight") end
            local mode=Schedule.drillPalm(bout,11)
            if mode=="Fight" then
                stood+=1
                assert(not bout.done and Schedule.drillPalm(bout,11.2)=="Dead")
            else
                assert(mode=="Plead")
            end
            assert(bout.done and not resident.dead and not resident.counter)
            local again=Schedule.beginDrill(rules,resident,"TeaCounter",14,forward,3)
            assert(again.defender.steadfast==(mode=="Fight"))
        end
        assert(stood>0 and stood<100)
    end
    local runner=make("Guard",8)
    local duel=Schedule.beginDrill(rules,runner,nil,10,forward,3)
    Schedule.drillStep(duel,duel.nextAt,16,forward,false)
    local base=Schedule.sample(runner,11)
    assert(Schedule.drillStep(duel,11,16,forward,false,function() return true end)=="Pursue")
    for i=1,5 do Schedule.drillPalm(duel,11+i*.2) end
    local at,heading,pose,moving=Schedule.sample(runner,12.5)
    assert(math.abs(at.X-base.X-12)<.001 and pose.pose=="Bow" and not moving and heading.X==1)
    assert(math.abs(Schedule.sample(runner,13.5).X-base.X-6)<.001)
    assert((Schedule.sample(runner,14)-base).Magnitude<.001 and not runner.advance)
    print("Practice duel: repeated hits, recovery, dodge, cover, timeout and replacement passed")
end


-- Compare the real five-joint presentation at identical phase boundaries.
for _,pose in {"Palm","Kick"} do
    for _,wind in {.29,.42} do
        local a=make("Guard",5)
        a.jump,a.nextUpdate=0,0
        local face=point(1,0,0)
        residents.step({a},view,9.9)
        for i=2,5 do a.joints[i]={{},CFrame.new(),turn} end
        assert(Schedule.interrupt(a,"Hit",10,face))
        a.counter={move={pose=pose,name="Probe",wind=wind,reach=5},at=10+wind}
        local function frame(time)
            sampledPitch={}
            residents.step({a},view,time)
            assert(#sampledPitch==5)
            return sampledPitch
        end
        local guard=frame(10)
        local loading=frame(10+.65*wind)
        assert(math.abs(guard[3])<1e-5 and math.abs(guard[1]-guard[2])<1e-5)
        if pose=="Palm" then
            assert(loading[1]<loading[2]-.7 and loading[3]==0,"palm anticipation")
        else
            assert(loading[3]>.5 and loading[1]==loading[2],"kick anticipation")
        end
        assert(Schedule.counter(a,10+wind,function() return true end))
        local strike=frame(10+wind)
        local recover=frame(10+wind+.16)
        local back=frame(10+wind+.26)
        local index=if pose=="Palm" then 1 else 3
        assert(strike[index]>1.4 and strike[index]>recover[index] and recover[index]>back[index])
        assert(back[3]==0 and math.abs(back[1]-guard[1])<1e-5)
        sampledPitch=nil
    end
end
print("Two windups, full extension and return to guard passed")

-- A scheduled demonstration must work without a live opponent or combat state.
do
    local a=make("Disciple",4)
    a.jump=0
    Schedule.assign(a,{path={{0,0,0},{1,0,0}},start=0,pace=10,pose="Form",name="Practice"},point(0,0,0))
    residents.step({a},view,3.9)
    for i=2,5 do a.joints[i]={{},CFrame.new(),turn} end
    local function poseAt(t)
        sampledPitch={}
        residents.step({a},view,t)
        assert(not a.counter and not a.recover and a.pose=="Form")
        return sampledPitch
    end
    local palm=poseAt(4.8)
    local kick=poseAt(6.8)
    local guard=poseAt(7.6)
    assert(palm[1]>1.6 and palm[3]==0 and kick[3]>1.4 and guard[3]==0)
    assert(guard[1]==guard[2])
    sampledPitch=nil
end
