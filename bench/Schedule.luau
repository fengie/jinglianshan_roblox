-- Stateless destinations, one cached leg per visible actor. No per-day timeline.
local Schedule = {}

-- Packs share animation primitives. Only public activities belong here.
-- Rank permissions, combat and rewards must never be drawn from these decks.
local patrol = {name="Walk the grounds",pose="Look",pace=10}
local drill = {name="Practice forms",pose="Form",pace=12}
local bow = {name="Pay respects",pose="Bow",pace=9}
local watch = {name="Stand watch",pose="Look",pace=11}
local teach = {name="Demonstrate a stance",pose="Form",pace=8}
local ponder = {name="Contemplate",pose="Still",pace=7}
local greet = {name="Welcome visitors",pose="Wave",pace=10}
local trade = {name="Tend the shop",pose="Offer",pace=9}
local play = {name="Balance on one foot",pose="Balance",pace=12}

-- Repeated entries are weights. No filtering or temporary bags at decision time.
local decks = {
    Disciple={{patrol,drill,drill,bow,greet},{watch,patrol,bow,ponder}},
    Master={{teach,teach,ponder,watch},{ponder,ponder,watch}},
    Elder={{teach,watch,bow,ponder},{watch,ponder,bow}},
    Keeper={{trade,trade,greet,bow},{trade,watch,ponder}},
    Guard={{watch,patrol,watch,drill},{watch,patrol,watch}},
}
local visitors = {greet,play,drill,patrol}
local brace = {name="Defend",pose="Brace"}
local reply = {name="Return greeting",pose="Bow"}
local plead = {name="Plead for peace",pose="Bow"}
local callHelp = {name="Call for reinforcements",pose="Wave"}
local delayAttack = {name="Hold the attacker",pose="Brace"}
local approach = {name="Answer the alert",pose="Brace"}

-- Exact integer products under 2^53. Separate streams for space and activity.
local function draw(seed,k,salt)
    local n = (seed*7919+k*104729+salt*15485863)%2147483647
    n = (n*48271)%2147483647
    return bit32.bxor(n,bit32.rshift(n,13),bit32.lshift(n,7))
end

function Schedule.box(center,width,depth)
    return {center=center,width=width,depth=depth}
end

-- Visit all three areas in shuffled groups. A door or apron is a mandatory
-- crossing between areas, never a fixed destination within an area.
local orders = {{1,2,3},{1,3,2},{2,1,3},{2,3,1},{3,1,2},{3,2,1}}
local function location(actor,k)
    local order = orders[1+draw(actor.seed,math.floor(k/3),1)%6]
    local index = order[k%3+1]
    local zone = actor.zones[index]
    local x = (draw(actor.seed,k,2)%1001/1000-.5)*zone.width
    local z = (draw(actor.seed,k,3)%1001/1000-.5)*zone.depth
    return zone.center+Vector3.new(x,0,z),index
end

function Schedule.new(role,seed,seconds,zones,gateZ,gateWidth)
    assert(decks[role] and #zones==3 and seconds>2)
    return {role=role,seed=seed,seconds=seconds,zones=zones,gateZ=gateZ,gateWidth=gateWidth,
        offset=draw(seed,0,8)%1000*.001*seconds,lag=0,rejoin=0}
end

local function choose(actor,k)
    local hour = ((k*actor.seconds-actor.offset)%1080)/45
    local shift = if hour>=6 and hour<18 then 1 else 2
    local pool = decks[actor.role][shift]
    if draw(actor.seed,k,4)%12==0 then pool=visitors end
    return pool[1+draw(actor.seed,k,5)%#pool]
end

local function plan(actor,k)
    local from,i = location(actor,k)
    local to,j = location(actor,k+1)
    local pack = choose(actor,k)
    local gate = actor.gateZ
    local a,b
    if gate and i~=j then
        local z = gate+(draw(actor.seed,k,6)%100/100-.5)*actor.gateWidth
        a,b = Vector3.new(from.X,from.Y,z),Vector3.new(to.X,to.Y,z)
    else
        -- A different bend on each open crossing within the safe rectangle.
        local u = .2+draw(actor.seed,k,6)%61*.01
        a = Vector3.new(from.X+(to.X-from.X)*u,from.Y,(from.Z+to.Z)*.5)
        b = a
    end
    local d1,d2,d3 = (a-from).Magnitude,(b-a).Magnitude,(to-b).Magnitude
    local length = d1+d2+d3
    actor.k,actor.pack = k,pack
    actor.from,actor.a,actor.b,actor.to = from,a,b,to
    actor.first,actor.second,actor.length = d1,d1+d2,length
    actor.speed = math.max(pack.pace+draw(actor.seed,k,7)%3,length/(actor.seconds-2))
end

-- Local reactions interrupt one actor. Freeze its virtual clock, discard the
-- cached leg, then catch up gradually. Never jump to the other side of a wall.
local function delay(actor,now)
    return math.max(0,actor.lag-math.max(0,now-actor.rejoin)*.25)
end

function Schedule.interrupt(actor,kind,now,face)
    local hit = kind=="Hit"
    if not hit and (kind~="Greet" or now<actor.rejoin) then return false end
    if hit and now<actor.rejoin and actor.reaction==brace then return false end
    local duration = if hit then 1.6 else 1.2
    local lag = delay(actor,now)-math.max(0,actor.rejoin-now)
    if not hit and lag>.6 then return false end
    actor.rejoin,actor.lag = now+duration,lag+duration
    actor.reaction,actor.face = if hit then brace else reply,face
    actor.k,actor.nextUpdate = nil,0
    return true
end


-- Training only. Rank and school are supplied by the caller, never by a daily activity.
local styles={
    TempleGong={"Bell palm","Resonant kick","Thunder seal"},
    BronzeUrn={"Stone fist","Iron sweep","Mountain seal"},
    TeaCounter={"Leaf palm","Willow kick","Spring rain"},
    SpiceBins={"Ember fist","Cinder sweep","Red sun"},
    WaterTrough={"Wave palm","Eddy kick","Rising tide"},
}
local ranks={Keeper=0,Disciple=1,Guard=1,Elder=2,Master=3}
function Schedule.rank(actor)
    return ranks[actor.role] or 0
end

function Schedule.playerRank(realm)
    return if realm=="Qi Condensation" then 1 else 0
end

function Schedule.resources(actor,now)
    local state=actor.resources
    if not state then
        state={stamina=100,qi=if Schedule.rank(actor)>0 then 100 else 0,at=now}
        actor.resources=state
    end
    local dt=math.max(0,now-state.at)
    if now>=actor.rejoin then
        state.stamina=math.min(100,state.stamina+dt*4)
        if Schedule.rank(actor)>0 then state.qi=math.min(100,state.qi+dt*2) end
    end
    state.at=math.max(now,state.at)
    return state
end

function Schedule.fighter(seed,school,realm)
    local style=styles[school]
    local moves={{name="Open palm",pose="Palm",reach=5,wind=.42}}
    if style then
        for i=1,math.min(realm,#style) do
            local kick=draw(seed,i,71)%2==0
            table.insert(moves,{name=style[i],pose=if kick then "Kick" else "Palm",
                reach=5+i,wind=.47-.06*i})
        end
    end
    return {moves=moves,seed=seed,turn=0}
end

function Schedule.challenge(actor,school,now,face,range)
    if actor.dead or now<actor.rejoin or range>8 then return end
    local state=Schedule.resources(actor,now)
    if state.stamina<12 then return end
    state.stamina-=12
    local f=actor.fighter or Schedule.fighter(actor.seed,school,ranks[actor.role] or 0)
    actor.fighter=f
    if not Schedule.interrupt(actor,"Hit",now,face) then return end
    f.turn+=1
    local moves=f.moves
    local pick=1+draw(f.seed,f.turn,97)%#moves
    local move=if range>moves[pick].reach then moves[#moves] else moves[pick]
    if move~=moves[1] then
        if state.qi<10 then move=moves[1] else state.qi-=10 end
    end
    actor.counter={move=move,at=now+move.wind}
    return move
end

-- Each incident gets at most one counter and one reinforcement signal.
function Schedule.alert(target,candidates,school,now,realm)
    local threat=Schedule.playerRank(realm)
    local defender,backup
    for _,candidate in candidates do
        local actor=candidate.actor
        if actor.dead or candidate.range>24 or now<actor.rejoin then continue end
        if Schedule.resources(actor,now).stamina<12 then continue end
        local function stronger(a,b)
            if not b then return true end
            local rank,other=Schedule.rank(a.actor),Schedule.rank(b.actor)
            return rank>other or (rank==other and a.range<b.range)
        end
        if stronger(candidate,defender) then
            backup,defender=defender,candidate
        elseif stronger(candidate,backup) then backup=candidate end
    end
    if not defender or Schedule.rank(defender.actor)<threat and defender.actor==target and not backup then
        if not target.dead and Schedule.interrupt(target,"Hit",now) then
            target.reaction=callHelp
        end
        return nil,nil,target.role.." / Pleads for peace / Calls for reinforcements"
    end
    local actor=defender.actor
    local outclassed=Schedule.rank(actor)<threat
    if target~=actor and not target.dead then
        Schedule.interrupt(target,"Hit",now)
        target.reaction=if Schedule.rank(target)<threat then plead else callHelp
    end
    local travel=math.max(0,defender.range-4)/12
    local move=Schedule.challenge(actor,school,now,defender.face,math.min(defender.range,4))
    if not move then return nil,nil,actor.role.." / Calls for reinforcements" end
    local pause=if outclassed then .7 else 0
    if travel>0 or pause>0 then
        local duration=travel*2+pause+move.wind+.65
        local extension=math.max(0,duration-(actor.rejoin-now))
        actor.rejoin+=extension
        actor.lag+=extension
        actor.counter.at+=travel+pause
        actor.alert={start=now,point=defender.point,face=defender.face,travel=travel,
            hold=now+travel+pause+move.wind+.4}
        actor.reaction=if outclassed then delayAttack else brace
    end
    if outclassed then
        for _,candidate in candidates do
            local helper=candidate.actor
            if helper~=actor and helper~=target and not helper.dead and candidate.range<=24 and now>=helper.rejoin then
                Schedule.interrupt(helper,"Hit",now)
                helper.reaction=callHelp
                break
            end
        end
    end
    local status=if target~=actor and not target.dead then target.role.." / "..(target.reaction or plead).name.."    " else ""
    status..=actor.role.." / "..(if outclassed then "Holds and calls for reinforcements" else "Answers the alert").." / "..move.name
    return actor,move,status
end

-- One decision per incoming attack, one range and visibility check at release.
function Schedule.counter(actor,now,inReach)
    local c=actor.counter
    if not c or now<c.at then return end
    actor.counter=nil
    if not actor.dead and now<c.at+.22 and now<actor.rejoin and inReach(c.move.reach) then
        actor.reaction=c.move
        actor.recover=now+.24
        return c.move
    end
end

-- A district receives a leg only when the server changes a duty.
function Schedule.assign(actor,view,origin)
    local path=view.path
    for i,p in path do path[i]=origin+Vector3.new(p[1],p[2],p[3]) end
    view.index=1
    view.startDistance=0
    actor.duty=view
    actor.nextUpdate=0
end

local function onDuty(actor,now,reacting)
    local duty=actor.duty
    local path=duty.path
    local distance=math.max(0,now-duty.start)*duty.pace
    local i=duty.index
    local delta=path[i+1]-path[i]
    while distance>=duty.startDistance+delta.Magnitude and i+1<#path do
        duty.startDistance+=delta.Magnitude
        i+=1
        delta=path[i+1]-path[i]
    end
    duty.index=i
    local step=distance-duty.startDistance
    local direction=if delta.Magnitude>.001 then delta.Unit else Vector3.new(0,0,-1)
    local walking=step<delta.Magnitude
    local point=if walking then path[i]+direction*step else path[i+1]
    if reacting then return point,actor.face or direction,actor.reaction,false end
    return point,direction,duty,walking
end

function Schedule.sample(actor,now)
    if actor.recover and now>=actor.recover then actor.reaction,actor.recover=brace,nil end
    local reacting = now<actor.rejoin
    local alert=actor.alert
    if alert then
        if now>=actor.rejoin then actor.alert=nil
        else
            local elapsed=now-alert.start
            local amount=math.max(0,math.min(elapsed,alert.travel,alert.travel-math.max(0,now-alert.hold)))
            local returning=now>alert.hold
            local walking=alert.travel>0 and (elapsed<alert.travel or returning and amount>0)
            return alert.point+alert.face*amount*12,if returning then -alert.face else alert.face,
                if walking then approach else actor.reaction,walking
        end
    end
    local t = math.max(now,actor.rejoin)-delay(actor,now)+actor.offset
    if actor.duty then return onDuty(actor,t-actor.offset,reacting) end
    local k = math.floor(t/actor.seconds)
    if k~=actor.k then plan(actor,k) end
    local distance = (t-k*actor.seconds)*actor.speed
    local from,to,start,stop
    if distance<actor.first then
        from,to,start,stop = actor.from,actor.a,0,actor.first
    elseif distance<actor.second then
        from,to,start,stop = actor.a,actor.b,actor.first,actor.second
    else
        from,to,start,stop = actor.b,actor.to,actor.second,actor.length
    end
    local delta = to-from
    local heading = if stop-start>.0001 then delta.Unit else Vector3.new(0,0,-1)
    local pos = if distance>=stop then to else from+delta*((distance-start)/(stop-start))
    if reacting then return pos,actor.face or heading,actor.reaction,false end
    return pos,heading,actor.pack,distance<actor.length
end

return Schedule
