-- Session duties. Only settled progress can persist.
local jobs = {
    Hunt={title="Hunt the ridge beast",reward=9,pose="Form",seconds=8},
    Gather={title="Collect cloudwort",reward=5,pose="Offer",seconds=5},
}
local price = 7
local market
local function openMarket(stock)
    market={stock=stock,regrow=0,news="Gather west to supply the east hall"}
end
local function transfer(a,delta)
    market.stock+=delta
    market.news=(a.id or "A traveller")..(if delta>0 then " delivered cloudwort" else " bought cloudwort")
end
local function account()
    return {points=0,herbs=0,practice=0,completed=0}
end

-- Only server outcomes settle.
local function act(a,action,outcome,now)
    if a.dead then return false end
    if jobs[action] and not a.job then
        a.job=action
    elseif action=="Field" and a.job and not a.proof then
        if outcome=="Lost" then
            a.dead=true
        elseif outcome=="Retreat" then
            a.job=nil
        elseif outcome=="Success" then
            if market and a.job=="Gather" then
                if now<market.regrow then return false end
                market.regrow=now+55
            end
            a.proof=true
        else return false end
    elseif action=="Report" and a.proof then
        if market and a.job=="Gather" then transfer(a,1) end
        a.points+=jobs[a.job].reward
        a.completed+=1
        a.job,a.proof=nil,nil
    elseif action=="Buy" and a.points>=price and a.herbs==0 then
        if market then
            if market.stock==0 then return false end
            transfer(a,-1)
        end
        a.points-=price
        a.herbs=1
    elseif action=="Practice" and a.herbs==1 then
        a.herbs=0
        a.practice+=1
    else return false end
    return true
end

local function body(x,z,y) return {x,y or 0,z} end
local west,east=body(-310,-226),body(310,-226)
local fork,lip,field=body(-310,-92),body(-448,0),body(-640,0,-17)
local altar=body(-218,236)
local function room(slot) return body(-187-93*(slot-1),306) end
local function pathLength(path)
    local total=0
    for i=2,#path do
        local a,b=path[i-1],path[i]
        total+=math.sqrt((a[1]-b[1])^2+(a[2]-b[2])^2+(a[3]-b[3])^2)
    end
    return total
end

local function resident(slot,generation)
    local a=account()
    a.slot,a.generation=slot,generation
    a.id=(if slot==1 then "Lan " else "Shen ")..generation
    a.home=room(slot)
    a.reserve=if slot==1 then 0 else 5
    a.pace=if slot==1 then 16 else 14
    a.phase="Rest"
    return a
end

local function leg(a,now,phase,label,pose,hold,path)
    a.phase=phase
    local start=now+.4 -- allow the next leg to arrive before movement
    a.due=start+pathLength(path)/a.pace+hold
    a.view={start=start,pace=a.pace,path=path,pose=pose,
        name=a.id.." / "..label,identity=a.id,points=a.points,practice=a.practice}
    return a
end

local function expedition(a,now,outcome,book)
    local lane=-201-((a.attempt or 0)*13+a.slot*7)%27
    local door=body(a.home[1],236)
    local south,north=body(lane,160),body(lane,-120)
    local home=a.home
    if a.phase=="Rest" then
        a.attempt=(a.attempt or 0)+1
        local cautious=a.points<price and a.reserve>0 and a.attempt%3~=0
        local pick=if cautious or (a.attempt+a.slot+a.generation)%3==1 then "Gather" else "Hunt"
        if market then
            local shortfall=price+a.reserve-a.points
            local danger=a.reserve+(a.lastRetreat and 5 or 0)
            local surplus=math.max(0,market.stock-1)
            pick=if market.stock==0 or (surplus==0 and shortfall<=jobs.Gather.reward) or
                danger>=jobs.Hunt.reward-jobs.Gather.reward+2*surplus then "Gather" else "Hunt"
        end
        a.pick=pick
        return leg(a,now,"Hall","Choose / "..jobs[pick].title,"Look",5,
            {home,door,south,north,body(-310,-170),west})
    elseif a.phase=="Hall" then
        assert(act(a,a.pick))
        local job=jobs[a.job]
        return leg(a,now,"Field",job.title,job.pose,job.seconds,{west,fork,body(-425,-92),lip,field})
    elseif a.phase=="Field" then
        local taskName=a.job
        local missed=not act(a,"Field",outcome,now)
        if missed then
            assert(taskName=="Gather" and market and now<market.regrow)
            assert(act(a,"Field","Retreat"))
        end
        a.lastRetreat=outcome=="Retreat"
        if a.dead then
            local entry=a.id.." fell / "..jobs[taskName].title
            if #book==16 then table.remove(book,1) end
            table.insert(book,{name=entry,at=now,practice=a.practice,points=a.points})
            a.fallen=a.id
            a.id="Rites keeper "..a.slot
            return leg(a,now,"Rites","Mourn "..a.fallen,"Bow",24,{home,door,altar})
        end
        return leg(a,now,"Return",if missed then "Picked bare" elseif a.proof then "Bring proof to west hall" else "Retreat to safety",
            "Bow",4,{field,lip,body(-425,-92),fork,west})
    elseif a.phase=="Rites" then
        return leg(a,now,"Succession","Prepare a vacant room","Still",5,{altar,door,home})
    elseif a.phase=="Succession" then
        return expedition(resident(a.slot,a.generation+1),now,nil,book)
    elseif a.phase=="Return" then
        local paid=a.proof
        if paid then assert(act(a,"Report")) end
        if paid and a.points>=price+a.reserve and (not market or market.stock>0) then
            return leg(a,now,"Market","Buy a cultivation herb","Offer",4,
                {west,body(-310,-146),body(310,-146),east})
        end
        return leg(a,now,"Rest",if paid then "Save contributions" else "Recover","Still",12,
            {west,body(-310,-170),north,south,door,home})
    elseif a.phase=="Market" then
        if not act(a,"Buy") then
            assert(market and market.stock==0 and a.herbs==0 and a.points>=price)
            return leg(a,now,"Rest","Sold out / keep my points","Look",4,
                {east,body(310,-146),body(199,-120),body(199,156),body(150,220),body(0,220),door,home})
        end
        return leg(a,now,"Room","Cultivate with herbs","Still",18,
            {east,body(310,-146),body(199,-120),body(199,156),body(150,220),body(0,220),door,home})
    elseif a.phase=="Room" then
        assert(act(a,"Practice"))
        return leg(a,now,"Rest","Rest after cultivation","Still",7,{home,home})
    end
    error("Unknown duty")
end

-- Studio gallery adapter
local court=workspace.PeakCourt["High court"].Court
local origin=court.Position+Vector3.new(0,6,0)
local function point(at) return origin+Vector3.new(at[1],at[2],at[3]) end
local roster=game:GetService("Players")
local json=game:GetService("HttpService")
local accounts,book,team={},{},{resident(1,1),resident(2,1)}
if game.ServerStorage and game.ServerStorage:FindFirstChild("SessionOnly") then
    openMarket(1)
end
local function announce()
    if market then
        court:SetAttribute("CloudwortReturns",market.regrow)
        court:SetAttribute("HerbsInStock",market.stock)
        court:SetAttribute("Apothecary",string.format("East hall  ·  %d herbs left   /   %s",market.stock,market.news))
    end
end
announce()
local function update(player,a,hint)
    if market then
        player:SetAttribute("SectDuty",if a.proof then "Report" else a.job or "Choose")
        player:SetAttribute("HasHerb",a.herbs>0)
    end
    local nextStep=if a.proof then "Report west" elseif a.job then jobs[a.job].title.." / west bridge"
        elseif a.herbs>0 then "Cultivate in SW lodge" elseif a.points>=price then "Trade east or save" else "Take a west hall job"
    player:SetAttribute("SectJournal",string.format("%s   /   %d pts   /   Practice %d   /   %s",hint,a.points,a.practice,nextStep))
end
local changed,active=require(script.Parent.Profiles)(accounts)

local function station(action,label,at,hold)
    local anchor=Instance.new("Attachment")
    anchor.Name="Duty"..action
    anchor.Position=point(at)-court.Position+Vector3.new(0,3,0)
    anchor.Parent=court
    local prompt=Instance.new("ProximityPrompt")
    prompt.ActionText=label
    prompt.ObjectText="High court"
    prompt.MaxActivationDistance=12
    prompt.HoldDuration=hold or .35
    prompt.RequiresLineOfSight=false
    prompt.KeyboardKeyCode=Enum.KeyCode.Q
    prompt.Parent=anchor
    prompt.Triggered:Connect(function(player)
        local avatar=player.Character
        local root=avatar and avatar:FindFirstChild("HumanoidRootPart")
        local human=avatar and avatar:FindFirstChildOfClass("Humanoid")
        if player.Parent~=roster or not root or not human or human.Health<=0
            or (root.Position-anchor.WorldPosition).Magnitude>14 then return end
        local now=workspace:GetServerTimeNow()
        local a=active(player)
        if not a then return end
        if now<(a.ready or 0) then return end
        a.ready=now+.5
        local delivery=market and action=="Report" and a.job=="Gather" and a.proof
        if action=="Memorial" then
            update(player,a,if #book>0 then book[#book].name else "No fallen disciples")
        elseif action=="Field" and a.job and now<a.departed+6 then
            update(player,a,"Scout the bridge first")
        elseif act(a,action,"Success",now) then
            announce()
            if jobs[action] then a.departed=now end
            if action=="Report" or action=="Buy" or action=="Practice" then changed(player) end
            local harvested=market and action=="Field" and a.job=="Gather"
            update(player,a,if delivery then "You supplied East hall (+5)" elseif harvested then "Carrying cloudwort" else label)
        elseif market and action=="Field" and a.job=="Gather" and not a.proof then
            update(player,a,"Regrowing / wait "..math.ceil(market.regrow-now).."s")
        elseif action=="Buy" and market and market.stock==0 then
            update(player,a,"Sold out / gather west")
        else update(player,a,"Check your next step") end
    end)
end
station("Hunt","Accept hunt (+9)",body(-325,-226))
station("Gather","Gather herbs (+5)",body(-295,-226))
station("Report","Report for points",west)
station("Field","Resolve field task (trial)",field,2)
station("Buy","Buy herb (7 pts)",east)
station("Practice","Cultivate",room(1),3)
station("Memorial","Pay respects",altar,1)

-- Replace the field trial with encounter results when combat exists.
local random=Random.new()
while script.Parent do
    local now=workspace:GetServerTimeNow()
    local wake=math.huge
    for i,a in team do
        if not a.due or now>=a.due then
            local outcome="Success"
            if a.phase=="Field" and a.job=="Hunt" and a.attempt>1 then
                local roll=random:NextInteger(1,20)
                outcome=if roll==1 then "Lost" elseif roll<=4-math.min(a.practice,2) then "Retreat" else "Success"
            end
            local nextActor=expedition(a,now,outcome,book)
            announce()
            team[i]=nextActor
            court:SetAttribute("Duty"..i,json:JSONEncode(nextActor.view))
            if nextActor.phase=="Rites" then
                court:SetAttribute("Memorial",json:JSONEncode(book))
            end
        end
        wake=math.min(wake,team[i].due)
    end
    task.wait(math.max(.1,wake-workspace:GetServerTimeNow()))
end
