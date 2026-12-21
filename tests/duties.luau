-- RULES

local Schedule=(function()
-- SCHEDULE
end)()
local function advance(a,outcome,book)
    local now=a.due or 0
    local previous=a.view
    local nextActor=expedition(a,now,outcome,book)
    local v=nextActor.view
    assert(nextActor.due>now and v.start>=now)
    local actor={offset=0,rejoin=0,lag=0}
    local copy=table.clone(v)
    copy.path=table.clone(v.path)
    Schedule.assign(actor,copy,point(0,0,0))
    local last=Schedule.sample(actor,now)
    if previous and previous.identity==v.identity then
        assert((last-point(unpack(previous.path[#previous.path]))).Magnitude<.001)
    end
    for step=1,math.ceil((nextActor.due-now)*10) do
        local pos=Schedule.sample(actor,now+step*.1)
        assert((pos-last).Magnitude<=v.pace*.1+.002)
        assert(pos.X>=-640.01 and pos.X<=311 and pos.Z>=-227 and pos.Z<=307)
        if pos.X < -448 then
            assert(math.abs(pos.Z)<1 and math.abs(pos.Y-(pos.X+448)*17/192)<.01)
        end
        last=pos
    end
    assert((last-point(unpack(v.path[#v.path]))).Magnitude<.001)
    return nextActor
end
local one,two=account(),account()
for _,wrong in {"Report","Buy","Practice","Field","Bogus"} do assert(not act(one,wrong,"Success")) end
assert(act(one,"Hunt") and not act(one,"Gather") and not act(one,"Report"))
assert(not act(one,"Field","Unknown") and act(one,"Field","Success"))
assert(not act(one,"Field","Success") and act(one,"Report") and not act(one,"Report"))
assert(one.points==9 and two.points==0)
assert(act(one,"Buy") and one.points==2 and not act(one,"Buy"))
assert(act(one,"Practice") and one.practice==1 and not act(one,"Practice"))
assert(act(two,"Gather") and act(two,"Field","Retreat") and not act(two,"Report"))
local book={}
local a,b=resident(1,1),resident(2,1)
for i=1,4 do
    a=advance(a,"Success",book)
    b=advance(b,"Success",book)
end
assert(a.phase=="Market" and a.points==9 and b.phase=="Rest" and b.points==5)
a=advance(a,nil,book)
assert(a.herbs==1 and a.points==2)
a=advance(a,nil,book)
assert(a.practice==1 and a.herbs==0)
for i=1,20 do
    a=advance(a,nil,book)
    a=advance(a,nil,book)
    local id=a.id
    a=advance(a,"Lost",book)
    assert(a.dead and a.phase=="Rites" and book[#book].name:find(id,1,true))
    assert(not act(a,"Report") and not act(a,"Practice"))
    a=advance(a,nil,book)
    assert(a.phase=="Succession")
    a=advance(a,nil,book)
    assert(a.id~=id and not a.dead and a.points==0 and a.practice==0)
    a=advance(a,nil,book)
    a=advance(a,"Retreat",book)
    a=advance(a,nil,book)
    assert(a.phase=="Rest" and a.points==0)
end
assert(#book==16 and book[1].name:find("Lan 5 ",1,true))
print("Duty paths, spending, saving, retreat, mourning, succession and bounded history passed")

-- Exercise the actual station handlers with two independent visitors.
local time=0
local stations={}
local roster={PlayerRemoving={Connect=function(_,f) stations.leave=f end}}
local floor={Position=point(0,-6,0)}
local workspace={PeakCourt={["High court"]={Court=floor}},GetServerTimeNow=function() return time end}
local game={GetService=function(_,service) if service=="Players" then return roster end end}
local Enum={KeyCode={Q="Q"}}
local Instance={new=function(kind)
    local item={}
    if kind=="ProximityPrompt" then
        item.Triggered={Connect=function(_,f)
            local anchor=item.Parent
            anchor.WorldPosition=anchor.Position+floor.Position
            stations[anchor.Name]={at=anchor.WorldPosition,use=f}
        end}
    end
    return item
end}
local script={Parent={Profiles={}}}
local changes=0
local function require(module)
    assert(module==script.Parent.Profiles)
    return function(list)
        roster.PlayerRemoving:Connect(function(p) list[p]=nil end)
        return function() changes+=1 end,function(p)
            list[p]=list[p] or account()
            return list[p]
        end
    end
end
-- STATIONS
local function visitor()
    local player={Parent=roster,root={},health={Health=100}}
    player.Character={FindFirstChild=function() return player.root end,
        FindFirstChildOfClass=function() return player.health end}
    function player:SetAttribute(key,value) self[key]=value end
    return player
end
local p,q=visitor(),visitor()
local function use(player,name,delay,offset)
    time+=delay or 1
    local station=stations["Duty"..name]
    player.root.Position=station.at+Vector3.new(offset or 0,0,0)
    station.use(player)
end
use(p,"Hunt",1,30)
assert(not accounts[p])
p.health.Health=0
use(p,"Hunt")
assert(not accounts[p])
p.health.Health=100
use(p,"Hunt")
use(p,"Field",.2)
use(p,"Field")
use(q,"Report")
assert(not accounts[p].proof and accounts[q].points==0)
use(q,"Gather")
use(p,"Field",7)
use(q,"Field")
use(p,"Report")
use(p,"Report")
use(q,"Report")
assert(accounts[p].points==9 and accounts[q].points==5)
use(q,"Buy")
use(p,"Buy")
use(p,"Practice")
use(p,"Practice")
assert(accounts[p].practice==1 and accounts[p].points==2 and accounts[q].herbs==0)
use(q,"Memorial")
assert(q.SectJournal:find("No fallen"))
stations.leave(p)
stations.leave(q)
assert(next(accounts)==nil and changes==4)
print("Shared station callbacks, two accounts, cooldown, range, health and teardown passed")

-- Replay the same departure with different supply, then let another buyer arrive first.
openMarket(0)
function floor:SetAttribute(key,value) self[key]=value end
local supplier=advance(resident(1,1),nil,book)
assert(supplier.pick=="Gather")
market.stock=1
local hunter=advance(resident(1,1),nil,book)
assert(hunter.pick=="Hunt" and advance(resident(2,1),nil,book).pick=="Gather")
for i=1,3 do hunter=advance(hunter,"Success",book) end
assert(hunter.phase=="Market" and hunter.points==9)
local buyer=visitor()
use(buyer,"Hunt")
use(buyer,"Field",7)
use(buyer,"Report")
use(buyer,"Buy")
assert(market.stock==0 and accounts[buyer].points==2 and accounts[buyer].herbs==1)
hunter=advance(hunter,nil,book)
assert(hunter.phase=="Rest" and hunter.herbs==0 and hunter.points==9)
assert(advance(hunter,nil,book).pick=="Gather")
for i=1,3 do supplier=advance(supplier,"Success",book) end
assert(market.stock==1 and supplier.points==5)
local donor=visitor()
-- Sync the visitor clock to the expedition. The resident just picked this bloom.
time=market.regrow-15
use(donor,"Gather")
use(donor,"Field",7)
assert(not accounts[donor].proof and donor.SectDuty=="Gather" and donor.SectJournal:find("Regrowing"))
local rival=visitor()
use(rival,"Gather")
use(donor,"Field",40)
assert(donor.SectDuty=="Report" and accounts[donor].proof)
local deadline=floor.CloudwortReturns
use(rival,"Field")
assert(rival.SectDuty=="Gather" and not accounts[rival].proof and floor.CloudwortReturns==deadline)
use(donor,"Report")
assert(donor.SectJournal:find("You supplied") and floor.HerbsInStock==2)
use(donor,"Report")
assert(market.stock==2 and accounts[donor].points==5 and floor.Apothecary:find("delivered"))
assert(advance(resident(2,1),nil,book).pick=="Hunt")
print("Supply, independent choices, contested purchase and single delivery passed")
use(rival,"Field",60)
use(rival,"Report")
assert(market.stock==3 and accounts[rival].points==5 and rival.SectDuty=="Choose")
use(buyer,"Gather")
assert(buyer.SectDuty=="Gather" and accounts[buyer].herbs==1)
use(buyer,"Practice")
assert(accounts[buyer].practice==1 and buyer.SectDuty=="Gather")
print("Shared harvest, recovery and concurrent options passed")
-- A visitor can also beat a resident to the same stalk.
local late=resident(2,1)
market.stock=0
late=expedition(late,time,nil,book)
late=advance(late,nil,book)
assert(late.job=="Gather")
time=late.due-1
use(buyer,"Field",0)
assert(accounts[buyer].proof)
late=advance(late,"Success",book)
assert(not late.proof and late.view.name:find("Picked bare"))
late=advance(late,nil,book)
assert(late.points==0 and market.stock==0)
print("Resident reached a bare stalk and returned without credit")
