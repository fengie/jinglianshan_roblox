local function actor(id,rank,school)
    return Actors.new(id,rank,id,school or "TeaCounter",Schedule)
end
local mortal,qi=actor(1,0),actor(2,1)
-- Close the loop using only the decision as input. Forced rest masks stuck pursuit.
for rank=0,1 do
    for _,hz in {10,30,60,120} do
        local a,b=actor(9,rank),actor(10,rank)
        Actors.hit(a,b,1)
        local resting,bursts=false,0
        for i=1,20*hz do
            local intent,trail=Actors.turn(a,b,i/hz,15,true)
            assert(a.mode=="Fight" and a.target==b.id)
            if intent=="Recover" then
                assert(not trail and a.stamina<24 and (resting or a.stamina<12))
                resting=true
            else
                assert(intent=="Pursue")
                if resting then
                    assert(a.stamina>=24-1e-9 and (trail~=nil)==(rank==1))
                    bursts+=1
                    resting=false
                end
            end
            Actors.run(a,1/hz,intent=="Pursue",trail~=nil)
        end
        assert(bursts>=3 and bursts<=5)
        a.stamina=0
        assert(Actors.turn(a,b,21,15,true)=="Recover")
        Actors.run(a,1.2,false,false)
        assert(Actors.turn(a,b,22.2,15,true)=="Recover")
        assert(Actors.turn(a,b,22.2,4,true)=="Attack" and a.stamina==0)
        assert(Actors.turn(a,b,23,15,true)=="Recover")
        Actors.turn(a,b,24,15,true,nil,"Escaped")
        assert(not a.resting and not a.target)
    end
end
assert(not mortal.technique and mortal.qi==0 and #mortal.fighter.moves==1)
local d,s,t=Actors.run(mortal,2,true,true)
assert(d==48 and s==24 and not t and mortal.stamina==80)
Actors.run(mortal,1,false,false)
assert(mortal.qi==0 and mortal.stamina==90)
local dist,speed,style=Actors.run(qi,2,true,true)
assert(dist==72 and speed==36 and qi.stamina==80 and qi.qi==60)
assert(style~=actor(3,1,"TempleGong").technique)
local trail={Clear=function(self) self.cleared=true end}
Color3={fromHex=function(c) return c end}
ColorSequence={new=function(x,y) return {x,y} end}
Flow.runTrail(trail,style,false)
assert(trail.Enabled and trail.Color[2]==style.finish)
Flow.runTrail(trail,style,true)
assert(not trail.Enabled and trail.cleared)
dist,speed,style=Actors.run(qi,4,true,true)
assert(dist==132 and speed==24 and not style and qi.qi==0)
Actors.run(qi,1,false,false)
Actors.run(qi,1,true,false)
assert(qi.qi==10)
for hz=1,240 do
    local runner,foe=actor(9,1),actor(10,1)
    local sum,pace,mark=0,nil,nil
    for i=1,10*hz do
        local step
        step,pace,mark=Actors.run(runner,1/hz,true,true)
        sum+=step
        if i==5*hz then
            assert(math.abs(sum-180)<1e-6 and runner.qi==0 and pace==24 and not mark)
        end
    end
    assert(math.abs(sum-300)<1e-6 and runner.stamina==0 and not pace and not mark)
    assert(Actors.run(runner,2,true,true)==0)
    Actors.hit(runner,foe,1)
    for i=1,hz do Actors.run(runner,1/hz,false,false) end
    assert(Actors.turn(runner,foe,13,4,true)=="Recover")
    Actors.run(runner,.2,false,false)
    local action,move=Actors.turn(runner,foe,13.2,4,true)
    assert(action=="Attack" and move==runner.fighter.moves[2] and runner.stamina==0)
    local _,pursuitTrail=Actors.turn(runner,foe,14,9,true)
    assert(not pursuitTrail)

    local rested=actor(11,1)
    Actors.run(rested,5,true,true)
    for i=1,hz do Actors.run(rested,1/hz,false,false) end
    Actors.hit(rested,foe,1)
    assert(Actors.strike(rested,foe,6,4,true)==rested.fighter.moves[2] and rested.qi==0)
end
do
    local short,foe=actor(9,1),actor(10,1)
    Actors.hit(short,foe,1)
    short.stamina,short.qi=12-1e-6,10-1e-6
    assert(Actors.turn(short,foe,0,4,true)=="Recover" and not Actors.strike(short,foe,0,4,true))
    short.stamina=12
    assert(Actors.strike(short,foe,0,4,true)==short.fighter.moves[1] and short.qi==10-1e-6)
end
for realm=0,1 do
    local runner,foe=actor(9,realm),actor(10,realm)
    local before,pace,mark=Actors.run(runner,4.99999,true,true)
    assert(pace==24+12*realm and (mark~=nil)==(realm==1))
    local rest,stop,trailAfter,seconds=Actors.run(runner,6,true,true)
    assert(math.abs(before+rest-(240+60*realm))<1e-6 and not stop and not trailAfter)
    assert(math.abs(seconds-5.00001)<1e-6)
    Actors.hit(runner,foe,1)
    Actors.run(runner,1.19999,false,false)
    assert(Actors.turn(runner,foe,12,4,true)=="Recover")
    Actors.run(runner,.00001,false,false)
    local action,move=Actors.turn(runner,foe,12.00001,4,true)
    assert(action=="Attack" and move==runner.fighter.moves[realm+1])
end
assert(Actors.dash(qi,0,true) and not Actors.dash(qi,1,true))
Actors.land(qi,false)
assert(not Actors.dash(qi,2,true))
Actors.land(qi,true)
assert(Actors.dash(qi,3,false) and not Actors.dash(qi,3.1,false))
assert(Actors.distance(.12)==48 and Actors.distance(.3)==72)

local lesson={kind="Preaching",sect="A",opens=5,closes=30}
local training={kind="Training",sect="A",opens=30,closes=50}
local academy={kind="Academy",sect="A",opens=60,closes=90}
local window=Schedule.calendar({lesson,training,academy})
assert(not pcall(Schedule.calendar,{lesson,lesson}))
assert(window(5)==lesson and window(30)==training and window(90)==nil)
local gap,wake=window(50)
assert(not gap and wake==60)
mortal.sect="A"
assert(Schedule.activity(mortal,window(30),30)=="Train")
assert(Schedule.activity(mortal,window(60),60)=="Study")
assert(Schedule.activity(qi,window(60),60)=="Routine")
assert(Schedule.activity(mortal,lesson,4)=="Routine")
assert(Schedule.activity(mortal,lesson,5)=="Listen")
local mode,alarm=Actors.hit(mortal,qi,10,"A")
assert(mode=="Plead" and alarm and Schedule.activity(mortal,lesson,20)=="Plead")
assert(Schedule.activity(mortal,window(30),30)=="Plead")
assert(not select(2,Actors.hit(mortal,qi,1,"A")))
local guard,master,invader=actor(3,1),actor(4,2),actor(5,3)
guard.guard,guard.sect=true,"A"
master.leader,master.righteous,master.sect=true,true,"A"
assert(Actors.alarm("A",qi,{master,guard})==guard)
assert(Actors.alarm("A",invader,{master,guard})==master)
assert(master.mode=="SaluteAndWard")
local stance,request=Actors.turn(master,invader,3,4,true,"A")
assert(stance=="SaluteAndWard" and request.channel=="Alliance" and not Actors.call(master,"A"))
Actors.hit(master,invader,40,"A")
assert(master.hp==90 and master.ward==0)
local ally=actor(6,4)
assert(not Actors.arrive(request,master,invader,ally))
ally.righteous=true
assert(Actors.arrive(request,master,invader,ally) and ally.mode=="Fight")
assert(not Actors.arrive(request,master,invader,actor(7,4)))
for _,rank in {0,1,4,5} do
    local chief,threat,other,help=actor(31,2),actor(32,4),actor(33,rank),actor(34,4)
    chief.leader,chief.sect,help.sect=true,"A","A"
    Actors.hit(chief,threat,1,"A")
    local _,aid=Actors.turn(chief,threat,1,4,true,"A")
    Actors.update(chief,threat,2,false)
    assert(select(2,Actors.hit(chief,other,1,"A")))
    assert(not select(2,Actors.hit(chief,other,1,"A")))
    assert(chief.hp==97)
    if rank<=4 then
        assert(chief.target==threat.id and chief.ward==30 and chief.untilTime==14)
        assert(not Actors.arrive(aid,chief,threat,help),"search requires an observation time")
        assert(Actors.arrive(aid,chief,threat,help,3))
        assert(not Actors.update(chief,threat,14,false))
        assert(not chief.ward and not chief.flank and not chief.targetRank)
    else
        assert(chief.target==other.id and not chief.ward and not Actors.arrive(aid,chief,threat,help))
        local _,newAid=Actors.turn(chief,other,3,4,true,"A")
        local state,_,fatal=Actors.hit(chief,threat,100,"A")
        assert(state=="Dead" and fatal.killer==threat.id and not chief.called)
        assert(not Actors.arrive(newAid,chief,other,help))
    end
end
assert(not Actors.update(mortal,qi,21,true,"Mercy"))
assert(Schedule.activity(mortal,lesson,22)=="Listen")
assert(Schedule.activity(mortal,lesson,30)=="Routine")
assert(Actors.sight(mortal,qi,"Righteous")=="Bow")
assert(Actors.sight(mortal,qi,"Evil")=="Flee")
local honest=actor(8,1)
honest.righteous=true
assert(Actors.sight(honest,master,"Evil")=="Flee" and not honest.target)
assert(Actors.sight(honest,qi,"Evil")=="Fight")
assert(Actors.update(honest,qi,11,false)=="Search")
assert(Actors.update(honest,qi,20,true)=="Fight")
assert(Actors.update(honest,qi,21,false)=="Search")
assert(not Actors.update(honest,qi,33,false))
local a,b=actor(9,1),actor(10,1)
a.steadfast=true
Actors.hit(a,b,82)
assert(a.mode=="Fight")
assert(not Actors.strike(a,b,0,100,true) and a.stamina==100)
local move=Actors.strike(a,b,0,4,true)
assert(move and a.qi==90 and a.stamina==88 and b.mode=="Fight")
assert(not Actors.strike(a,b,.1,4,true))
assert(Actors.update(a,b,120,true)=="Fight")
assert(Actors.hit(b,a,66)=="Plead")
assert(not Actors.strike(b,a,121,4,true))
b.treasure=true
local dead,_,record=Actors.hit(b,a,100)
assert(dead=="Dead" and record.trace and not Actors.hit(b,a,100))
assert(not Actors.update(a,b,122,true))
assert(not Actors.dash(b,122,false) and Actors.run(b,1,true,true)==0)
local relative=actor(11,1)
relative.kin={[b.id]=true}
assert(not Actors.track(relative,record,true))
relative.tracker=true
record.trace=false
assert(not Actors.track(relative,record,false))
record.trace=true
assert(Actors.track(relative,record,false) and relative.mode=="Track")
assert(Actors.update(relative,a,123,true)=="Fight")
assert(Actors.turn(relative,a,124,12,true)=="Pursue")
assert(Actors.turn(relative,a,125,3,true)=="Attack")
assert(Actors.turn(relative,a,125.1,3,true)=="Guard")
assert(Actors.turn(relative,a,126,3,true)=="Attack")
assert(a.dead and not Actors.turn(relative,a,127,3,true))

-- A third party ends the threat. No final turn or despawn callback.
do
    local clock=Schedule.session({})
    local victim,foe,leader,ally,kin=actor(201,0),actor(202,2),actor(203,1),actor(204,3),actor(205,2)
    victim.sect,victim.treasure="A",true
    leader.sect,leader.leader,leader.righteous,ally.righteous="A",true,true,true
    local _,_,clue,responder=Actors.dispatchHit(clock,1,{leader},victim,foe,100,"A")
    assert(responder==leader and clue.trace)
    local _,call=Actors.dispatchTurn(clock,2,{},leader,foe,10,true,"A")
    assert(Actors.dispatchArrival(clock,3,call,leader,foe,ally))
    kin.tracker,kin.kin=true,{[victim.id]=true}
    assert(Actors.track(kin,clue,false))
    assert(Actors.dispatchTurn(clock,4,{},kin,foe,30,true)=="Pursue")
    assert(Actors.dispatchTurn(clock,5,{},kin,foe,30,false)=="Search")
    local training={kind="Training",opens=0,closes=20}
    assert(Schedule.activity(leader,training,5)=="SaluteAndWard")
    assert(Schedule.activity(ally,training,5)=="Fight")
    local result,_,death=Actors.dispatchHit(clock,6,{},foe,ally,100)
    assert(result=="Dead" and death.killer==ally.id and not foe.departed)
    for _,observer in {leader,ally,kin} do
        assert(Schedule.activity(observer,training,6)=="Train")
        assert(not observer.target and not observer.targetLife and not observer.untilTime)
    end
    assert(not leader.ward and not leader.called and not leader.cover)
    assert(Schedule.activity(foe,training,6)=="Dead")
    clock:stop(7)
end

-- No final combat tick when a sighted killer disconnects during pursuit.
do
    local clock=Schedule.session({})
    local kin,killer=actor(101,1),actor(102,1)
    kin.tracker,kin.kin=true,{[103]=true}
    assert(Actors.track(kin,{victim=103,killer=102,trace=true},false))
    assert(Actors.dispatchTurn(clock,1,{},kin,killer,30,false)=="Track")
    assert(not kin.targetLife)
    assert(Actors.dispatchTurn(clock,2,{},kin,killer,30,true)=="Pursue")
    assert(Actors.dispatchTurn(clock,3,{},kin,killer,2,true)=="Attack")
    local duty={kind="Training",opens=0,closes=10}
    assert(Schedule.activity(kin,duty,3)=="Fight")
    Actors.depart(clock,4,killer)
    assert(Schedule.activity(kin,duty,5)=="Train" and not kin.target)
    clock:stop(5)
end

local lot={opens=0,closes=10,kind="Auction",price=100,reserve=85,seed=8}
local one,two=actor(12,0),actor(13,1)
one.coins,two.coins=100,100
assert(Schedule.bid(one,lot,0)==85 and not Schedule.bid(one,lot,1))
local inn={opens=0,closes=8,kind="Inn",stock=2,price=20}
one.stamina=40
assert(not Schedule.visit(one,inn,1))
assert(Schedule.bid(two,lot,2)==86 and not one.held)
assert(Schedule.visit(one,inn,3) and one.stamina==65 and one.coins==80)
assert(not Schedule.visit(one,inn,4))
assert(not Schedule.closeLot(lot,9))
assert(Schedule.closeLot(lot,10)==two.id and two.coins==14 and two.goods==1)
assert(not Schedule.closeLot(lot,11) and not two.held and not lot.buyer)
local prices={}
for i=1,128 do
    local sale={opens=0,closes=10,kind="Auction",price=100,reserve=1,seed=i}
    local bidder=actor(i,0)
    bidder.coins=120
    local price=Schedule.bid(bidder,sale,1)
    assert(price>=80 and price<=85)
    prices[price]=true
    if i%2==0 then Actors.hit(bidder,invader,200) end
    assert(not Schedule.closeLot(sale,10,i%2==1))
    assert(not bidder.held and not sale.buyer and bidder.coins==120)
end
assert(next(prices,next(prices))~=nil)
local shop={opens=10,closes=12,kind="Shop",stock=1,price=5}
assert(Schedule.visit(one,shop,11) and one.goods==1 and one.coins==75)
assert(not Schedule.visit(two,shop,11) and not Schedule.visit(one,shop,12))
local sentry,elder=actor(81,1),actor(82,2)
sentry.guard,sentry.sect,elder.leader,elder.sect=true,"A",true,"A"
assert(Actors.hit(sentry,invader,1,"A")=="Plead")
assert(Actors.alarm("A",invader,{sentry,elder})==elder,"pleading guard blocked escalation")
assert(Actors.turn(sentry,invader,29,12,false)=="Plead")
assert(Actors.turn(elder,invader,29,12,false,"A")=="SaluteAndWard")
assert(not Actors.update(sentry,invader,30,false,"Mercy"))
assert(Schedule.activity(sentry,window(30),30)=="Train")
assert(not Actors.update(elder,invader,41,false))
-- A post can fall after its first call was answered by the guard itself.
for _,case in {{78,"Plead"}, {98,"Dead"}, {78,"Fight",true}} do
    local watch,chief,foe=actor(101,1),actor(102,2),actor(103,1)
    watch.guard,watch.sect,watch.steadfast=true,"A",case[3]
    chief.leader,chief.sect=true,"A"
    local roster={watch,chief}
    local _,first=Actors.hit(watch,foe,1,"A")
    assert(first and Actors.alarm("A",foe,roster)==watch)
    assert(not select(2,Actors.hit(watch,foe,1,"A")))
    assert(Actors.update(watch,foe,6,false)=="Search")
    local result,relief,death=Actors.hit(watch,foe,case[1],"A")
    assert(result==case[2] and (death~=nil)==(result=="Dead"))
    if result=="Fight" then
        assert(not relief and Schedule.activity(chief,lesson,7)=="Preach")
    else
        assert(relief and Actors.alarm("A",foe,roster)==chief)
        assert(Schedule.activity(chief,lesson,7)=="Fight")
        assert(not select(2,Actors.hit(watch,foe,1,"A")))
        assert(not Actors.update(chief,foe,8,true,"Escaped"))
        assert(Schedule.activity(chief,training,31)=="Train")
    end
end
for i=1,128 do
    local sale={opens=0,closes=10,kind="Auction",price=100,reserve=1,seed=i}
    local first,last=actor(91,1),actor(92,1)
    first.coins,last.coins=120,120
    assert(Schedule.bid(first,sale,0) and Schedule.bid(last,sale,1))
    Actors.hit(first,invader,5)
    assert(sale.buyer==last and not first.lot)
    if i%4==0 then
        last.tracker,last.kin=true,{[record.victim]=true}
        assert(Actors.track(last,record,false))
    elseif i%4==1 then
        last.guard,last.sect=true,"A"
        assert(Actors.alarm("A",qi,{last})==last)
    else
        Actors.hit(last,invader,if i%4==2 then 1 else 100)
    end
    assert(not sale.buyer and not sale.high and not last.lot and not last.held)
    assert(not Schedule.bid(last,sale,2))
    Actors.update(first,invader,3,true,"Mercy")
    local offer=Schedule.bid(first,sale,4)
    assert(offer and Schedule.closeLot(sale,10)==first.id)
    assert(first.coins==120-offer and not first.lot and first.goods==1)
    assert(last.coins==120 and not last.goods and not Schedule.closeLot(sale,11))
end
local function auction(t)
    return {kind="Auction",opens=0,closes=t,seed=8,price=100,reserve=85}
end
-- A delayed callback must not restore a departed bidder. At the exact close,
-- the old life keeps the settled purchase regardless of timer delivery order.
for _,at in {9.99,10,10.01,1000} do
    for _,timerFirst in {true,false} do
        local sale,buyer,nextBuyer=auction(10),actor(450,1),actor(451,1)
        local c=Schedule.session({sale})
        buyer.coins,nextBuyer.coins=100,100
        assert(c:bid(1,buyer,sale)==85)
        local wrong=Schedule.session({})
        assert(not pcall(Actors.depart,wrong,at,buyer) and buyer.held==85 and not buyer.departed)
        wrong:stop(0)
        if timerFirst then c:advance(at) end
        assert(Actors.depart(c,at,buyer))
        assert(not buyer.dead and not buyer.lot and not buyer.held and not sale.buyer)
        assert(not c:bid(at,buyer,sale))
        local shop={kind="Shop",opens=0,closes=2000,price=1,stock=1}
        assert(not Schedule.visit(buyer,shop,at) and shop.stock==1)
        assert(Schedule.activity(buyer,shop,at)=="Departed")
        if at<10 then assert(c:bid(at,nextBuyer,sale)==85) end
        c:stop(math.max(at,10))
        assert(not Actors.depart(c,at,buyer))
        local winner,other=if at<10 then nextBuyer else buyer,if at<10 then buyer else nextBuyer
        assert(winner.coins==15 and winner.goods==1 and other.coins==100 and not other.goods)
    end
end

for _,who in {"leader","foe","ally"} do
    local c=Schedule.session({})
    local leader,foe,ally,resident=actor(460,2),actor(461,3),actor(462,4),actor(463,0)
    leader.leader,leader.sect,ally.sect,resident.sect=true,"A","A","A"
    local r={leader}
    assert(select(4,Actors.dispatchHit(c,0,r,resident,foe,1,"A"))==leader)
    local _,request=Actors.dispatchTurn(c,1,r,leader,foe,10,true,"A")
    assert(request and leader.ward==30)
    local gone=({leader=leader,foe=foe,ally=ally})[who]
    assert(Actors.depart(c,2,gone) and not gone.target and not gone.cover and not gone.called)
    assert(not Actors.dispatchArrival(c,3,request,leader,foe,ally))
    assert(not Actors.dash(gone,3,false) and Actors.run(gone,1,true,true)==0)
    assert(not Actors.hit(resident,gone,100,"A") and resident.hp==99)
    assert(not Actors.hit(gone,resident,100,"A") and gone.hp==100)
    if who=="leader" then
        ally.guard=true
        assert(select(4,Actors.dispatchHit(c,4,{leader,ally},resident,foe,1,"A"))==ally)
    elseif who=="foe" then
        assert(Schedule.activity(leader,lesson,6)=="Preach")
        assert(Schedule.activity(resident,lesson,6)=="Listen")
        assert(not leader.ward and not leader.called and not leader.targetLife)
    else
        local replacement=actor(464,4)
        replacement.sect="A"
        assert(Actors.dispatchArrival(c,4,request,leader,foe,replacement))
    end
    c:stop(7)
end

for _,at in {9.99,10,10.01,1000} do
    for _,timerFirst in {true,false} do
        local sale,bidder=auction(10),actor(230,0)
        bidder.coins,bidder.sect=100,"A"
        local clock=Schedule.session({sale})
        assert(clock:bid(1,bidder,sale)==85)
        if timerFirst then clock:advance(at) end
        local result,alert=clock:at(at,Actors.hit,bidder,invader,1,"A")
        assert(result=="Plead" and alert)
        clock:advance(at)
        local died,repeated,death=clock:at(at,Actors.hit,bidder,invader,100,"A")
        assert(died=="Dead" and not repeated and death.killer==invader.id)
        clock:stop(math.max(at,10))
        if at<10 then
            assert(bidder.coins==100 and not bidder.goods and not sale.winner)
        else
            assert(bidder.coins==15 and bidder.goods==1 and sale.paid==85 and sale.winner==bidder.id)
        end
        assert(not sale.session and not sale.buyer and not bidder.lot and not bidder.held)
    end
end
local later,early,other=auction(12),auction(9),auction(9)
local x,y,z=actor(231,0),actor(232,0),actor(233,0)
x.coins,y.coins,z.coins=100,100,100
assert(not pcall(Schedule.session,{early,early}) and not early.session)
local clock=Schedule.session({early,later,other})
assert(not pcall(Schedule.session,{early}))
assert(clock:bid(1,x,early) and clock:bid(1,y,other) and clock:bid(1,z,later))
assert(clock:advance(2)==9)
assert(not pcall(clock.at,clock,1,Actors.hit,z,invader,100) and z.hp==100)
assert(not clock:bid(9,z,early) and x.goods==1 and y.goods==1)
assert(clock:advance(9)==12 and z.held==85)
clock:stop(10)
clock:stop(10)
assert(not pcall(clock.advance,clock,12) and #clock.pending==0)
assert(later.closed and not later.session and not z.held and z.coins==100 and not z.goods)
for _,at in {13.99,14,1000} do
    for _,timerFirst in {false,true} do
        local resident,foe,chief,ally=actor(301,0),actor(302,3),actor(303,2),actor(304,4)
        resident.sect,chief.sect,ally.sect,chief.leader="A","A","A",true
        local roster={chief}
        local lot=auction(14)
        local session=Schedule.session({lot})
        ally.coins=100
        assert(session:bid(0,ally,lot)==85)
        local mode,alert,_,defender=Actors.dispatchHit(session,0,roster,resident,foe,1,"A")
        assert(mode=="Plead" and alert and defender==chief)
        local stance,aid=Actors.dispatchTurn(session,1,roster,chief,foe,2,true,"A")
        assert(stance=="SaluteAndWard" and aid.target==foe.id)
        Actors.dispatchTurn(session,2,roster,chief,foe,2,false,"A")
        local function tick()
            Actors.dispatchTurn(session,at,roster,chief,foe,2,false,"A")
        end
        if timerFirst then tick() end
        local accepted=Actors.dispatchArrival(session,at,aid,chief,foe,ally)
        if not timerFirst then tick() end
        assert(accepted==(at<14))
        if accepted then
            assert(ally.target==foe.id and not ally.held and ally.coins==100)
            Actors.dispatchTurn(session,14,roster,chief,foe,2,false,"A")
        else
            assert(not ally.target and ally.goods==1 and ally.coins==15)
        end
        assert(not chief.called and not chief.target and not chief.ward)
        session:stop(math.max(14,at))
        assert(not pcall(Actors.dispatchArrival,session,1001,aid,chief,foe,ally))
    end
end

do
    local thief,watch,chief=actor(311,1),actor(312,1),actor(313,2)
    watch.guard,watch.sect,chief.leader,chief.sect=true,"A",true,"A"
    watch.steadfast=true
    local session,roster=Schedule.session({}),{watch,chief}
    Actors.dispatchHit(session,0,roster,watch,thief,95,"A")
    assert(watch.mode=="Fight" and not chief.target)
    -- A second resident can trigger the same chain through an NPC strike.
    Actors.dispatchHit(session,1,roster,thief,watch,1,"A")
    local mode,move,reaction,alarm,death,backup=Actors.dispatchTurn(session,3,roster,thief,watch,2,true,"A")
    assert(mode=="Attack" and move and reaction=="Dead" and alarm and death.killer==thief.id)
    assert(backup==chief and chief.target==thief.id)
    session:stop(4)
end
for _,tickFirst in {true,false} do
    local guard,old,new,resident=actor(321,1),actor(322,1),actor(323,1),actor(324,0)
    guard.guard,guard.sect,resident.sect=true,"A","A"
    local session,roster=Schedule.session({}),{guard}
    Actors.dispatchHit(session,0,roster,guard,old,1,"A")
    Actors.dispatchTurn(session,2,roster,guard,old,1,false,"A")
    local function tick() Actors.dispatchTurn(session,14,roster,guard,old,1,false,"A") end
    if tickFirst then tick() end
    local _,_,_,chosen=Actors.dispatchHit(session,14,roster,resident,new,1,"A")
    if not tickFirst then tick() end
    assert(chosen==guard and guard.target==new.id and not guard.untilTime)
    session:stop(14)
end
-- Repeated harm must reach a responder even if a previous search ended
-- before its next combat tick. A live search suppresses duplicate calls.
for _,at in {13.99,14,17,30} do
    for _,tickFirst in {false,true} do
        for _,strike in {false,true} do
            local resident,foe,guard=actor(341,0),actor(342,1),actor(343,1)
            resident.sect,guard.sect,guard.guard="A","A",true
            local c,r=Schedule.session({}),{guard}
            Actors.dispatchHit(c,0,r,resident,foe,1,"A")
            Actors.dispatchHit(c,1,r,foe,resident,1,"A")
            assert(Actors.dispatchTurn(c,2,r,guard,foe,18,false)=="Search")
            local function tick() Actors.dispatchTurn(c,at,r,guard,foe,18,false) end
            if tickFirst then tick() end
            local alert,chosen
            if strike then
                local _,_,_,alarm,_,defender=Actors.dispatchTurn(c,at,r,foe,resident,1,true,"A")
                alert,chosen=alarm,defender
            else
                local _,alarm,_,defender=Actors.dispatchHit(c,at,r,resident,foe,1,"A")
                alert,chosen=alarm,defender
            end
            assert((alert==true)==(at>=14) and (chosen==guard)==(at>=14))
            if not tickFirst then tick() end
            assert(guard.target==foe.id)
            if at<14 then
                assert(guard.mode=="Search" and guard.untilTime==14)
            elseif tickFirst then
                assert(guard.mode=="Fight" and not guard.untilTime)
            else
                -- The later perception is a fresh loss of sight for the new call.
                assert(guard.mode=="Search" and guard.untilTime==at+12)
            end
            c:stop(31)
        end
    end
end

do
    local c=Schedule.session({})
    local resident,other,guard,foe=actor(351,0),actor(352,0),actor(353,1),actor(354,1)
    resident.sect,other.sect,guard.sect,guard.guard="A","A","A",true
    local r={guard}
    local noScan=setmetatable({}, {__iter=function() error("duplicate roster scan") end})
    assert(select(2,Actors.dispatchHit(c,0,{},resident,foe,1,"A")))
    assert(not select(2,Actors.dispatchHit(c,1,noScan,resident,foe,1,"A")))
    assert(select(4,Actors.dispatchHit(c,2,r,resident,foe,1,"A"))==guard)
    assert(select(4,Actors.dispatchHit(c,3,r,other,foe,1,"A"))==guard)
    Actors.dispatchTurn(c,4,r,guard,foe,10,false)
    Actors.dispatchTurn(c,5,r,guard,foe,10,true)
    for i=1,60 do
        assert(not select(2,Actors.dispatchHit(c,16+i/60,noScan,resident,foe,1,"A")))
    end
    Actors.dispatchTurn(c,18,r,guard,foe,10,false,"A","Departed")
    assert(not guard.cover)
    assert(select(4,Actors.dispatchHit(c,19,r,other,foe,1,"A"))==guard)
    assert(select(4,Actors.dispatchHit(c,20,r,resident,foe,1,"A"))==guard)
    Actors.dispatchTurn(c,21,r,resident,foe,2,true,"A","Mercy")
    assert(not resident.help and not resident.target)
    c:stop(22)
end

-- A missed combat tick must not decide whether a resident can attend or trade.
for _,now in {13.99,14,17,20,30} do
    for _,tickFirst in {true,false} do
        for _,kind in {"Training","Shop","Auction","Sight"} do
            local resident,enemy=actor(331,1),actor(332,1)
            resident.coins=100
            local event={kind=kind,opens=10,closes=20,price=100,stock=1,reserve=85,seed=3}
            local clock=Schedule.session(if kind=="Auction" then {event} else {})
            Actors.dispatchHit(clock,0,{},resident,enemy,1)
            assert(Actors.dispatchTurn(clock,1,{},resident,enemy,18,true)=="Pursue")
            assert(Actors.dispatchTurn(clock,2,{},resident,enemy,18,false)=="Search")
            local function tick() Actors.dispatchTurn(clock,now,{},resident,enemy,18,false) end
            if tickFirst then tick() end
            local eligible=now>=14 and now<20
            if kind=="Training" then
                local intent=clock:at(now,Schedule.activity,resident,event,now)
                assert(intent==(if now<14 then "Search" elseif eligible then "Train" else "Routine"))
            elseif kind=="Sight" then
                local mode=clock:at(now,Actors.update,resident,enemy,now,true)
                assert(mode==(if now<14 then "Fight" else nil))
            elseif kind=="Shop" then
                assert(clock:at(now,Schedule.visit,resident,event,now)==eligible)
            else
                assert(clock:bid(now,resident,event)==(if eligible then 85 else nil))
            end
            assert((resident.target~=nil)==(now<14))
            if not tickFirst and kind~="Sight" then tick() end
            clock:stop(31)
            local paid=if eligible and kind=="Shop" then 100 elseif eligible and kind=="Auction" then 85 else 0
            assert(resident.coins==100-paid and (resident.goods or 0)==(if paid>0 then 1 else 0))
            assert(not resident.held and not resident.lot and not event.buyer)
        end
    end
end
-- Drive the actual profile callbacks, including a yielding write. No live store.
local function profileRemoval(at,shutdown,sessionOnly)
    local now,close,writeStarted=0,nil,false
    local function signal()
        return {Connect=function(self,f)
            self.fire=f
            return {Disconnect=function() self.fire=nil end}
        end}
    end
    local players={PlayerRemoving=signal(),PlayerAdded=signal(),GetPlayers=function() return {} end}
    local function visitor()
        return {UserId=1,Parent=players,CharacterAdded=signal(),CharacterAppearanceLoaded=signal()}
    end
    local p=visitor()
    local workspace={GetServerTimeNow=function() return now end}
    local task={spawn=function(f,...)
        local co=coroutine.create(f)
        assert(coroutine.resume(co,...))
        return co
    end,wait=coroutine.yield,delay=function() return {} end,cancel=function() end}
    local Instance={new=function() return {} end}
    local script={Parent={Ledger=(function()
        -- MODULE Ledger
    end)()}}
    local function require(value) return value end
    local storage={Actors=Actors,CharacterSheet={OnServerEvent=signal(),FireClient=function() end},
        Attire=(function()
            -- MODULE Attire
        end)()}
    local store={GetAsync=function() return nil end}
    local services={Players=players,RunService={IsStudio=function() return true end},
        HttpService={GenerateGUID=function() return "saved" end},
        StarterPlayer={StarterPlayerScripts={Schedule=Schedule}},
        DataStoreService={GetDataStore=function()
            assert(not sessionOnly, "session build must never open a store")
            return store
        end}}
    local game={GameId=1,ReplicatedStorage=storage,GetService=function(_,name) return services[name] end,
        ServerStorage={FindFirstChild=function(_,name)
            assert(name=="SessionOnly")
            return sessionOnly
        end},
        BindToClose=function(_,f) close=f end}
    local start=(function()
        -- MODULE Profiles
    end)()
    local accounts,lot={},auction(10)
    local changed,active,clock=start(accounts,{lot})
    players.PlayerAdded.fire(p)
    local account,life=active(p)
    assert(account and life.rank==0 and life.qi==0 and not account.actor)
    assert(select(2,active(p))==life)
    life.coins=100
    assert(clock:bid(0,life,lot)==85)
    now=at
    if not shutdown then
        account.points=9
        changed(p)
        function store:UpdateAsync(_,mutate)
            local row=mutate(nil)
            assert(row.points==9 and not row.actor and not row.coins and not row.target)
            writeStarted=true
            coroutine.yield()
            return row
        end
        local leaving=task.spawn(players.PlayerRemoving.fire,p)
        assert(writeStarted and life.departed and not active(p) and not accounts[p])
        players.PlayerRemoving.fire(p)
        assert(coroutine.resume(leaving) and coroutine.status(leaving)=="dead")
        p.Parent=nil
        players.PlayerAdded.fire(p)
        assert(not accounts[p] and not p.CharacterAdded.fire)
        local replacement=visitor()
        players.PlayerAdded.fire(replacement)
        local _,fresh=active(replacement)
        assert(fresh.id~=life.id and not fresh.departed)
        local enemy=actor(971,1)
        Actors.dispatchHit(clock,now,{},fresh,enemy,1)
        assert(not active(replacement))
        Actors.depart(clock,now,enemy)
        assert(active(replacement))
    end
    close()
    assert(clock.stopped and not next(accounts) and life.departed and not life.lot and not lot.buyer)
    assert(life.coins==(if at<10 then 100 else 15) and (life.goods or 0)==(if at<10 then 0 else 1))
    players.PlayerAdded.fire(visitor())
    assert(not next(accounts))
end
for _,at in {9.99,10,11} do
    profileRemoval(at,false)
    profileRemoval(at,true)
    profileRemoval(at,true,true)
end
print("Profile removal, pending save, rejoin and shutdown passed")

-- CLI only. Keep observers alive through collection so a target reference
-- cannot disappear simply because the entire simulated world was dropped.
local function checkRetirement()
    local weak=setmetatable({}, {__mode="k"})
    local observers={}
    local function cycle(i)
        local lot=auction(10)
        local clock=Schedule.session({lot})
        local buyer,guard,observer=actor(i*3,1),actor(i*3+1,1),actor(i*3+2,0)
        buyer.coins=100
        observers[i]=observer
        weak[buyer],weak[guard],weak[clock],weak[lot]=true,true,true,true
        assert(clock:bid(0,buyer,lot)==85)
        Actors.dispatchHit(clock,1,{},observer,guard,1)
        assert(observer.target==guard.id)
        Actors.depart(clock,2,guard)
        Actors.depart(clock,3,buyer)
        clock:stop(4)
        assert(not lot.buyer and not buyer.lot and #clock.pending==0)
    end
    local control={}
    weak[control]=true
    for i=1,4096 do cycle(i) end
    collectgarbage("collect")
    collectgarbage("collect")
    assert(weak[control])
    for object in weak do assert(object==control,"retired actor or venue retained") end
    for _,observer in observers do
        assert(Schedule.activity(observer,nil,5)=="Routine" and not observer.targetLife)
    end
end
checkRetirement()
print("Shared actors passed movement, incidents, kin, calendar, auction and cleanup")
