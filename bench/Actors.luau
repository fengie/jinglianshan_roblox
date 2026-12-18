-- Session rules for players and residents. Call from trusted simulation code.
-- No inputs, remote traffic, tasks, world scans or persistent player data.
local Actors = {Mortal=0,QiCondensation=1}
local techniques = {
    TempleGong = {name="Bell step", start="fff4cc", finish="bc8641"},
    BronzeUrn = {name="Stone step", start="ded7c6", finish="768282"},
    TeaCounter = {name="Leaf step", start="def6d9", finish="569681"},
    SpiceBins = {name="Ember step", start="ffe4c4", finish="b44438"},
    WaterTrough = {name="Wave step", start="e0f6ff", finish="5189ac"},
}
local basic = table.freeze({name="Cloud step", start="f6f5dc", finish="89baba"})
for _,style in techniques do table.freeze(style) end

-- The rank ordinal also compares distant threats. No higher-realm travel unlocked here.
function Actors.new(id,rank,seed,school,schedule)
    assert(id and rank>=0 and rank%1==0 and seed%1==0)
    local cap = if rank>0 then 100 else 0
    return {id=id,rank=rank,seed=seed,hp=100,maxHp=100,stamina=100,qi=cap,maxQi=cap,coins=0,
        technique=if rank>0 then techniques[school] or basic else nil,
        fighter=schedule.fighter(seed,school,rank),withdraw=schedule.withdraw,
        expireSearch=Actors.expireSearch,ready=0,strikeAt=0}
end

-- Repeated fractional ticks leave tiny residuals even at exact costs.
-- Compare in resource units and keep the integrated travel time unrounded.
local tolerance=1e-9
local strikeCost,techniqueCost=12,10
local function spend(balance,cost)
    local left=balance-cost
    return if left<=tolerance then 0 else left
end

-- Distance integrates across resource boundaries even on a long simulation step.
-- A nil speed releases the override to the caller's ordinary walk controller.
function Actors.run(a,dt,wantsRun,wantsQi)
    assert(dt>=0 and dt<math.huge)
    if a.departed or a.hp<=0 then return 0,nil,nil,0 end
    if not wantsRun then
        a.stamina=math.min(100,a.stamina+10*dt)
        a.qi=math.min(a.maxQi,a.qi+10*dt)
        return 0,nil,nil,0
    end
    local running=math.min(dt,a.stamina/10)
    local enhanced=if wantsQi and a.technique then math.min(running,a.qi/20) else 0
    a.stamina=spend(a.stamina,10*running)
    a.qi=spend(a.qi,20*enhanced)
    local boost=a.stamina>0 and wantsQi and a.qi>0
    local speed=if a.stamina<=0 then nil elseif boost then 36 else 24
    return 24*running+12*enhanced,speed,if boost then a.technique else nil,running
end

-- The same displacement curve drives the existing camera-relative dash.
Actors.duration=.30
function Actors.distance(t)
    t=math.clamp(t,0,Actors.duration)
    if t<.12 then return 400*t end
    return 48+24*(1-((Actors.duration-t)/.18)^3)
end

function Actors.dash(a,now,air)
    if a.departed or a.hp<=0 or now<a.ready or (air and a.airUsed) then return false end
    if air then a.airUsed=true end
    a.ready=now+.55
    return true
end

function Actors.land(a,supported)
    if supported and not a.departed then a.airUsed=false end
end

-- One current commitment. Caller owns spatial evidence, actor lookup and event delivery.
-- A single response can cover several callers. No actor or roster references
-- survive in the shared notice. Invalidate once without visiting the callers.
local function standDown(a)
    if a.cover then a.cover.ended=true a.cover=nil end
end

local function lifetime(target)
    if not target.rank then return nil end
    if not target.life then target.life={} end
    return target.life
end

local function engage(a,target,mode)
    if a.lot then a.withdraw(a) end
    if a.target~=target.id then
        standDown(a)
        a.called,a.ward,a.flank,a.resting=nil,nil,nil,nil
        a.help,a.flankHelp,a.alerted=nil,nil,nil
    elseif mode=="Plead" then
        standDown(a)
    elseif a.cover then
        a.cover.untilTime=nil
    end
    a.untilTime=nil
    -- Only the small lifetime flag survives on observers. Never retain a rig,
    -- roster or actor. Tracking by ID alone still needs a host observation.
    a.targetLife=lifetime(target)
    a.target,a.mode,a.targetRank=target.id,mode,target.rank
    return mode
end

local function resolve(a)
    standDown(a)
    a.help,a.flankHelp=nil,nil
    a.resting,a.targetLife=nil,nil
    a.target,a.mode,a.targetRank,a.flank=nil,nil,nil,nil
    a.untilTime,a.alerted,a.called,a.ward=nil,nil,nil,nil
end

-- Notify all confirmed observers without retaining or scanning a roster.
local function endLife(a)
    if a.lot then a.withdraw(a) end
    resolve(a)
    if a.life then a.life.ended=true end
end

-- Permanently retire this session identity. Due sales win ties with departure.
-- Do not turn a disconnect into a death or rely on a final combat tick.
function Actors.depart(clock,now,a)
    if a.departed then return false end
    assert(not a.lot or a.lot.session==clock,"departure requires the auction clock")
    clock:advance(now)
    endLife(a)
    a.departed=true
    return true
end

-- Shared with the schedule so a delayed combat tick cannot suppress a current duty.
function Actors.expireSearch(a,now)
    if (a.targetLife and a.targetLife.ended) or (a.untilTime and now>=a.untilTime) then resolve(a) end
end

local function response(a,enemy)
    if a.rank<enemy.rank then
        if a.leader then return "SaluteAndWard" end
        return "Plead"
    end
    if a.hp<=a.maxHp*.2 and not a.steadfast then return "Plead" end
    return "Fight"
end

local function defending(a,enemy)
    return a.target==enemy.id and (a.guard or a.leader)
        and (a.mode=="Fight" or a.mode=="Search" or a.mode=="SaluteAndWard")
end

function Actors.hit(a,enemy,damage,grounds)
    if a.departed or enemy.departed then return end
    if a.hp<=0 or enemy.hp<=0 or enemy.id==a.id or not (damage>0 and damage<math.huge) then return end
    -- A formation absorbs a bounded amount only against its marked threat at home.
    if a.ward and a.target==enemy.id and grounds and grounds==a.sect then
        local absorbed=math.min(a.ward,damage)
        a.ward-=absorbed
        damage-=absorbed
    end
    a.hp=math.max(0,a.hp-damage)
    -- Damage still lands. A diversion cannot cancel a stronger pending defense
    -- or refresh its search timer. Keep only the last secondary alarm.
    if a.hp>0 and a.mode=="SaluteAndWard" and a.target~=enemy.id and enemy.rank<=a.targetRank then
        local flank=grounds and grounds==a.sect and a.flank~=enemy.id
        if flank then a.flank=enemy.id end
        return a.mode,flank
    end
    local mode=if a.hp==0 then "Dead" else response(a,enemy)
    -- A suppressed repeat hit can still leave the post undefended.
    local lost=(mode=="Dead" or mode=="Plead") and defending(a,enemy)
    local alarm=grounds and a.sect==grounds and (a.alerted~=enemy.id or lost==true)
    if a.hp==0 then
        endLife(a)
        a.dead=true
        return "Dead",alarm,{victim=a.id,killer=enemy.id,trace=a.treasure==true}
    end
    engage(a,enemy,mode)
    if alarm then a.alerted=enemy.id end
    return mode,alarm
end

-- Call on perception changes or combat turns. Loss of sight starts a search.
-- Only confirmed resolution or a bounded search releases a schedule.
function Actors.update(a,enemy,now,visible,outcome)
    Actors.expireSearch(a,now)
    if a.dead or not a.target or a.target~=enemy.id then return end
    if enemy.departed or enemy.dead or outcome=="Escaped" or outcome=="Departed"
        or (outcome=="Mercy" and a.mode=="Plead") then
        resolve(a)
    elseif not visible then
        a.untilTime=a.untilTime or now+12
        if a.mode=="Fight" then a.mode="Search" end
    else
        a.untilTime=nil
        -- A kin clue starts with just an ID. Confirm the life on first sight.
        if not a.targetLife then a.targetLife=lifetime(enemy) end
        a.targetRank=enemy.rank
        a.mode=response(a,enemy)
        if a.mode=="Plead" then standDown(a) end
    end
    if a.cover then a.cover.untilTime=a.untilTime end
    return a.mode
end

function Actors.sight(a,other,reputation)
    if a.departed or other.departed or a.dead or a.target or other.dead or a.id==other.id then return end
    if reputation=="Righteous" and a.rank==0 then return "Bow" end
    if reputation=="Evil" then
        if a.rank==0 or a.rank<other.rank then return "Flee" end
        if a.righteous then return engage(a,other,"Fight") end
    end
end

-- Supply only the local duty roster. Prefer the least sufficient defender.
function Actors.alarm(sect,enemy,roster,now)
    if not sect or enemy.departed or enemy.dead then return end
    local defender,leader
    for _,a in roster do
        if a.sect~=sect or a.departed or a.dead or a.id==enemy.id then continue end
        if now then Actors.expireSearch(a,now) end
        if defending(a,enemy) then return a,a.mode end
        if a.target then continue end
        if response(a,enemy)=="Plead" then continue end
        if a.leader then leader=a end
        if a.guard and a.rank>=enemy.rank and (not defender or a.rank<defender.rank) then defender=a end
    end
    defender=defender or leader
    if not defender then return end
    local mode=engage(defender,enemy,response(defender,enemy))
    return defender,mode
end

-- Issue at most one request per confrontation. Arrival requires a real available ally.
function Actors.call(a,grounds)
    if a.targetLife and a.targetLife.ended then resolve(a) return end
    if a.mode~="SaluteAndWard" or a.called or not grounds or grounds~=a.sect then return end
    a.ward=30
    a.called={source=a.id,target=a.target,channel=if a.righteous then "Alliance" else "Sect",sect=a.sect}
    return a.called
end

function Actors.arrive(request,leader,enemy,ally,now)
    if leader.departed or enemy.departed or ally.departed then return false end
    if leader.untilTime then
        if not now or not (now > -math.huge and now < math.huge) then return false end
        Actors.expireSearch(leader,now)
    end
    if request.used or leader.called~=request or enemy.dead or request.target~=enemy.id or ally.dead or ally.target
        or ally.id==enemy.id or ally.rank<enemy.rank then return false end
    if request.channel=="Alliance" then
        if not ally.righteous then return false end
    elseif not request.sect or ally.sect~=request.sect then return false end
    request.used=true
    engage(ally,enemy,"Fight")
    return true
end

function Actors.track(a,death,witness)
    if a.departed or a.dead or a.target or a.rank==0 or not a.tracker or not a.kin or not a.kin[death.victim]
        or a.id==death.killer or not (death.trace or witness) then return false end
    engage(a,{id=death.killer},"Track")
    return true
end

-- Reuse the seeded school deck. Caller checks visibility and supplies authoritative range.
function Actors.strike(a,enemy,now,range,visible,grounds)
    if a.departed or enemy.departed then return end
    if a.mode~="Fight" or a.target~=enemy.id or a.dead or enemy.dead or not visible
        or now<a.strikeAt or a.stamina<strikeCost-tolerance or not (range>=0) then return end
    local f=a.fighter
    local index=1+(f.seed+f.turn)%#f.moves
    if a.qi<techniqueCost-tolerance then index=1 end
    local move=f.moves[index]
    if range>move.reach then return end
    f.turn+=1
    a.strikeAt=now+move.wind+.24
    a.stamina=spend(a.stamina,strikeCost)
    if index>1 then a.qi=spend(a.qi,techniqueCost) end
    return move,Actors.hit(enemy,a,if index>1 then 16 else 10,grounds)
end

-- One decision per scheduled encounter turn. Caller supplies a current observation.
-- Navigation, animation and other actors' turns remain outside this function.
function Actors.turn(a,enemy,now,range,visible,grounds,outcome)
    local mode=Actors.update(a,enemy,now,visible,outcome)
    if mode=="SaluteAndWard" then return mode,Actors.call(a,grounds) end
    if mode~="Fight" then return mode end
    -- Avoid alternating run/rest each tick. Keep enough for one strike after a burst.
    if a.stamina<strikeCost-tolerance then a.resting=true end
    if a.resting then
        local threshold=if range>5 then 2*strikeCost else strikeCost
        if a.stamina<threshold-tolerance then return "Recover" end
        a.resting=nil
    end
    if range>5 then return "Pursue",a.qi>0 and a.technique or nil end
    if now<a.strikeAt then return "Guard" end
    return "Attack",Actors.strike(a,enemy,now,range,visible,grounds)
end

-- Host entry points share the venue clock. Only touch participants and only
-- inspect a duty roster on an alarm. The host still owns validation and travel.
local function assistance(now,roster,victim,enemy,grounds,alarm)
    if not grounds or grounds~=victim.sect then return alarm end
    local slot=if victim.target==enemy.id then "help" else "flankHelp"
    local notice=victim[slot]
    if not alarm then
        if not notice or not (notice.ended or (notice.untilTime and now>=notice.untilTime)) then
            return alarm
        end
    end
    local defender=Actors.alarm(grounds,enemy,roster,now)
    if not victim.dead then
        if defender then
            defender.cover=defender.cover or {untilTime=defender.untilTime}
            victim[slot]=defender.cover
        else
            -- An empty post can be staffed later. Retry only on another hit.
            victim[slot]={untilTime=now+2}
        end
    end
    return true,defender
end

function Actors.dispatchHit(clock,now,roster,victim,enemy,damage,grounds)
    clock:advance(now)
    Actors.expireSearch(victim,now)
    local mode,alarm,death=Actors.hit(victim,enemy,damage,grounds)
    local defender
    if mode then alarm,defender=assistance(now,roster,victim,enemy,grounds,alarm) end
    return mode,alarm,death,defender
end

function Actors.dispatchTurn(clock,now,roster,a,enemy,range,visible,grounds,outcome)
    clock:advance(now)
    Actors.expireSearch(enemy,now)
    local mode,detail,reaction,alarm,death=Actors.turn(a,enemy,now,range,visible,grounds,outcome)
    local defender
    if reaction then alarm,defender=assistance(now,roster,enemy,a,grounds,alarm) end
    return mode,detail,reaction,alarm,death,defender
end

function Actors.dispatchArrival(clock,now,request,leader,enemy,ally)
    clock:advance(now)
    Actors.expireSearch(ally,now)
    return Actors.arrive(request,leader,enemy,ally,now)
end

return table.freeze(Actors)
