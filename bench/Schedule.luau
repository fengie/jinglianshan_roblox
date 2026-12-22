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
local yieldBow = {name="Yield",pose="Bow"}
local brace = {name="Defend",pose="Brace"}
local reply = {name="Return greeting",pose="Bow"}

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

-- Map the three-second courtesy study onto the existing short greeting.
-- Clock time keeps the head lead independent of camera distance and pose cadence.
function Schedule.courtesy(actor,now)
    if actor.reaction~=reply or now>=actor.rejoin then return 0,0,0 end
    local frame = 91-75*(actor.rejoin-now)
    local function ease(a,b)
        local t = math.clamp((frame-a)/(b-a),0,1)
        return t*t*t*(10+t*(-15+6*t))
    end
    -- The sash-side sleeve leads. The free sleeve settles last.
    return ease(4,32)-ease(39,70),ease(9,37)-ease(44,75),ease(12,37)-ease(48,83)
end

-- Two damped impulses follow the downstroke and the rise. Sample by age
-- so a missed frame or returning to the portrait cannot accumulate drift.
function Schedule.hair(actor,now)
    if actor.reaction~=reply or now>=actor.rejoin then return 0 end
    local age=now-actor.rejoin+1.2
    local function impulse(t)
        if t<=0 then return 0 end
        return math.exp(-5*t)*math.sin(13*t)
    end
    local endWeight=math.clamp((1.2-age)/.23,0,1)
    return (impulse(age-.10)-.82*impulse(age-.57))*endWeight*endWeight
end

-- Keep the eyes shut through the nod, then release the smile before patrol.
function Schedule.expression(actor,now)
    if actor.reaction~=reply or now>=actor.rejoin then return 0,0,0 end
    local age = now-actor.rejoin+1.2
    local function smooth(a,b)
        local t = math.clamp((age-a)/(b-a),0,1)
        return t*t*(3-2*t)
    end
    -- Recognition leads the nod. The smile arrives as the eyes reopen.
    local notice=smooth(0,.14)-smooth(.22,.52)
    return smooth(.19,.29)-smooth(.56,.70),smooth(.64,.92)-smooth(1.02,1.2),notice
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
-- Provisional personality weights for practice. An explicit trait wins.
local resolveChance={Keeper=10,Disciple=30,Guard=65,Elder=50,Master=75}
function Schedule.standsFirm(a)
    if a.steadfast~=nil then return a.steadfast end
    return draw(a.seed,0,131)%100<resolveChance[a.role]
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

local function wind(actor,f,now,range)
    f.turn+=1
    local moves=f.moves
    local pick=1+draw(f.seed,f.turn,97)%#moves
    local move=if range>moves[pick].reach then moves[#moves] else moves[pick]
    actor.counter={move=move,at=now+move.wind}
    return move
end

function Schedule.challenge(actor,school,now,face,range)
    if actor.dead or actor.advance or now<actor.rejoin or range>8 then return end
    local f=actor.fighter or Schedule.fighter(actor.seed,school,ranks[actor.role] or 0)
    actor.fighter=f
    if not Schedule.interrupt(actor,"Hit",now,face) then return end
    return wind(actor,f,now,range)
end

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

-- One local practice opponent. The shared rules own target loss and surrender.
-- No rewards, server calls, Humanoid damage or autonomous roster scan.
function Schedule.beginDrill(rules,a,school,now,face,range)
    local move=Schedule.challenge(a,school,now,face,range)
    if not move then return end
    local defender=rules.new("resident",ranks[a.role] or 0,a.seed,school,Schedule)
    defender.steadfast=Schedule.standsFirm(a)
    local visitor=rules.new("visitor",0,1,nil,Schedule)
    rules.hit(defender,visitor,10)
    return {rules=rules,actor=a,duty=a.duty,defender=defender,visitor=visitor,
        fighter=a.fighter,nextAt=a.counter.at,ready=now+1.6},move
end

-- Commit one short straight step per practice bout. The host must certify
-- the whole outbound and return corridor before any resources are spent.
local function pursue(d,now,range,face,clear)
    local a=d.actor
    if not clear or not face or a.counter or a.advance or range<=5 or range>24
        or d.visitor.dead or (d.defender.untilTime and now>=d.defender.untilTime) then return end
    local direction=face*(range-4)
    if not clear(d,direction) then return end
    local action,technique=d.rules.turn(d.defender,d.visitor,now,range,true)
    if action~="Pursue" then return end
    local _,speed=d.rules.run(d.defender,0,true,technique~=nil)
    if not speed then return end
    local duration=(range-4)/speed
    local distance,_,trail=d.rules.run(d.defender,duration,true,technique~=nil)
    if distance<=0 then return end
    a.advance={origin=a.point or Schedule.sample(a,now),face=face,distance=distance,
        start=now,speed=speed,trail=trail}
    return duration
end

function Schedule.endDrill(d,now,yielded)
    local a=d.actor
    if d.done then return end
    d.done=true
    d.rules.update(d.defender,d.visitor,now,false,"Departed")
    if a.duty~=d.duty and a.fighter~=d.fighter then return end
    a.counter=nil
    -- Return unused hold time without skipping forward along the route.
    if now<a.rejoin then
        a.lag=math.max(0,a.lag-(a.rejoin-now))
        a.rejoin=now
    end
    -- Finish the gesture at the actual contact point before retracing the step.
    a.recover=nil
    if yielded then
        a.reaction=yieldBow
        a.rejoin=now+1
        a.lag+=1
    end
    local leg=a.advance
    if leg then
        leg.distance=math.clamp((now-leg.start)*leg.speed,0,leg.distance)
        leg.back=a.rejoin
        leg.trail=nil
        local duration=leg.distance/12
        a.lag+=duration
        a.rejoin+=duration
    end
    a.nextUpdate=0
end

function Schedule.drillPalm(d,now)
    if d.done or d.actor.dead or d.actor.duty~=d.duty then return end
    if not d.rules.update(d.defender,d.visitor,now,true) then
        Schedule.endDrill(d,now)
        return "Finished"
    end
    local mode=d.rules.hit(d.defender,d.visitor,15)
    if mode=="Dead" or mode=="Plead" then Schedule.endDrill(d,now,mode=="Plead") end
    return mode
end

function Schedule.drillStep(d,now,range,face,visible,clear)
    local a=d.actor
    if d.done then return end
    if a.dead or a.duty~=d.duty then
        Schedule.endDrill(d,now)
        return "Finished"
    end
    if now<d.nextAt then return end
    local travel=pursue(d,now,range,face,clear)
    local mode=d.rules.update(d.defender,d.visitor,now,visible or travel~=nil)
    if not mode then
        Schedule.endDrill(d,now)
        return "Finished"
    end
    local hold=now+1.6-a.rejoin
    a.lag+=hold
    a.rejoin=now+1.6
    if visible and face and not a.counter then a.face=face end
    if travel then
        a.face=face
        d.nextAt=now+travel
        return "Pursue",a.advance.trail
    end
    d.nextAt=now+(if visible then .2 else .5)
    if a.counter then
        local move=Schedule.counter(a,now,function(reach)
            return visible and face~=nil and face:Dot(a.face)>0 and range<=reach
        end)
        if move then
            d.rules.hit(d.visitor,d.defender,20)
            return "Contact",move
        end
        return "Evaded"
    end
    if visible and range<=8 and face and now>=d.ready then
        local move=wind(a,a.fighter,now,range)
        d.ready=now+1.6
        d.nextAt=a.counter.at
        return "Guard",move
    end
    return mode
end

-- A district receives a leg only when the server changes a duty.
function Schedule.assign(actor,view,origin)
    local path=view.path
    for i,p in path do path[i]=origin+Vector3.new(p[1],p[2],p[3]) end
    view.index=1
    view.startDistance=0
    actor.advance=nil
    actor.pathTime=nil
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

function Schedule.sample(actor,now,present)
    if actor.recover and now>=actor.recover then actor.reaction,actor.recover=brace,nil end
    local reacting = now<actor.rejoin
    local t = math.max(now,actor.rejoin)-delay(actor,now)+actor.offset
    -- Limit short visible stalls along the leg, never interpolate through walls.
    -- Keep event times real. Long suspensions and camera cuts resync immediately.
    if present then
        local prev=actor.pathTime
        if prev and actor.tickAt and not actor.hidden and t-prev<=.35 then
            local gap=now-actor.tickAt
            t=if reacting then prev else math.min(t,prev+math.min(.05,gap*1.25))
        end
        actor.pathTime=t
    end
    local leg=actor.advance
    if leg then
        if leg.back and now>=actor.rejoin then
            actor.advance=nil
        else
            if leg.back and now<leg.back then
                return leg.origin+leg.face*leg.distance,actor.face,actor.reaction,false
            end
            local dist=if leg.back then math.max(0,leg.distance-(now-leg.back)*12)
                else math.clamp((now-leg.start)*leg.speed,0,leg.distance)
            return leg.origin+leg.face*dist,if leg.back then leg.face*(-1) else actor.face,
                actor.reaction,leg.back~=nil or dist<leg.distance
        end
    end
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

-- Call at venue boundaries or when an incident resolves, never once per frame.
-- All participants use the same absolute simulation clock and event instance.
function Schedule.activity(a,event,now)
    if a.dead then return "Dead" end
    if a.departed then return "Departed" end
    if a.untilTime or a.targetLife then a:expireSearch(now) end
    if a.target then return a.mode end
    if not event or now<event.opens or now>=event.closes then return "Routine" end
    if event.sect and event.sect~=a.sect then return "Routine" end
    if event.kind=="Preaching" then return if a.leader then "Preach" else "Listen" end
    if event.kind=="Academy" then return if a.teacher then "Teach" else "Study" end
    if event.kind=="Training" then return "Train" end
    if event.kind=="Auction" then return "Bid" end
    if event.kind=="Inn" then return "Eat" end
    if event.kind=="Shop" then return "Buy" end
    return "Routine"
end

-- One shared day plan per venue. Windows are sorted and non-overlapping.
-- The caller supplies fresh event objects on each new day to reset stock.
function Schedule.calendar(windows)
    local last=-math.huge
    for _,event in ipairs(windows) do
        assert(event.opens>=last and event.closes>event.opens,"overlapping venue events")
        last=event.closes
    end
    return function(now)
        local low,high=1,#windows
        while low<=high do
            local mid=math.floor((low+high)/2)
            local event=windows[mid]
            if now<event.opens then high=mid-1
            elseif now>=event.closes then low=mid+1
            else return event,event.closes end
        end
        return nil,if windows[low] then windows[low].opens else nil
    end
end

-- One wallet per actor, with at most one live reservation. A session event
-- represents one lot or one serving per customer. Caller owns proximity.
function Schedule.visit(a,event,now)
    local action=Schedule.activity(a,event,now)
    if action~="Buy" and action~="Eat" then return false end
    local price=event.price
    if not (price>0 and price%1==0) or a.coins-(a.held or 0)<price then return false end
    event.served=event.served or {}
    if event.served[a.id] or event.stock<=0 then return false end
    event.served[a.id]=true
    event.stock-=1
    a.coins-=price
    if action=="Eat" then a.stamina=math.min(100,a.stamina+25)
    else a.goods=(a.goods or 0)+1 end
    return true
end

-- One standing offer, no automatic reinstatement of outbid buyers.
function Schedule.withdraw(a)
    local lot=a.lot
    if not lot or lot.buyer~=a then return false end
    lot.buyer,lot.high,a.lot,a.held=nil,nil,nil,nil
    return true
end

function Schedule.bid(a,lot,now)
    if Schedule.activity(a,lot,now)~="Bid" or lot.closed or a.held then return end
    -- Stable private valuation per lot. Repeated calls cannot reroll a budget.
    local value=math.floor(lot.price*(90+draw(a.seed,lot.seed,419)%21)/100)
    local opening=math.floor(lot.price*(80+draw(a.seed,lot.seed,420)%6)/100)
    local offer=math.max(lot.reserve,(lot.high or 0)+1,opening)
    if offer<1 or offer>math.min(value,a.coins) then return end
    if lot.buyer then Schedule.withdraw(lot.buyer) end
    lot.high,lot.buyer,a.held,a.lot=offer,a,offer,lot
    return offer
end

function Schedule.closeLot(lot,now,cancel)
    if lot.closed or (not cancel and now<lot.closes) then return end
    lot.closed=true
    local buyer,price=lot.buyer,lot.high
    if not buyer then return end
    Schedule.withdraw(buyer)
    if cancel or buyer.dead or buyer.target or buyer.coins<price then return end
    buyer.coins-=price
    buyer.goods=(buyer.goods or 0)+1
    return buyer.id,price
end

-- One clock per trusted simulation, shared by all venues and combatants.
-- Sort once. Each lot is consumed once, even after a long offscreen gap.
local Session={}
Session.__index=Session

function Schedule.session(lots)
    local pending,owned={},{}
    for _,lot in ipairs(lots) do
        assert(lot.kind=="Auction" and not lot.closed and not lot.buyer and not lot.high
            and not lot.session and not owned[lot] and lot.opens<lot.closes
            and lot.opens > -math.huge and lot.closes<math.huge,"invalid or reused lot")
        owned[lot]=true
        table.insert(pending,lot)
    end
    table.sort(pending,function(a,b) return a.closes>b.closes end)
    local clock=setmetatable({pending=pending,now=-math.huge},Session)
    for _,lot in pending do lot.session=clock end
    return clock
end

function Session:advance(now)
    assert(not self.stopped and now>=self.now and now > -math.huge and now<math.huge,"invalid event time")
    self.now=now
    local queue=self.pending
    while #queue>0 and queue[#queue].closes<=now do
        local lot=table.remove(queue)
        lot.session=nil
        lot.winner,lot.paid=Schedule.closeLot(lot,now)
    end
    return if #queue>0 then queue[#queue].closes else nil
end

function Session:bid(now,a,lot)
    assert(lot.session==self or lot.closed,"unregistered lot")
    self:advance(now)
    -- Even a missed window must release an elapsed search. Schedule.bid checks closure.
    return Schedule.bid(a,lot,now)
end

-- Preserve all return values, including alarm and death evidence.
function Session:at(now,action,...)
    self:advance(now)
    return action(...)
end

function Session:stop(now)
    if self.stopped then return end
    self:advance(now)
    self.stopped=true
    for _,lot in self.pending do
        lot.session=nil
        Schedule.closeLot(lot,now,true)
    end
    table.clear(self.pending)
end

return Schedule
