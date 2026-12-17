local Players=game:GetService("Players")
local storage=game:GetService("ReplicatedStorage")
local D=require(storage.Dao)
local pulse, world=storage.Pulse, workspace.Valley
local online, spirits, bindings={},{},{}
-- Retain recent reconnects only. No player or character handles in this cache.
local offline, order, generation = {}, {}, 0
local reconnectLimit = 256
local function cancel(a)
    a.cast=nil
    a.duel=false
end
local vault={coins=1200}

local function label(part,text)
    local board=Instance.new("BillboardGui")
    board.Size=UDim2.fromOffset(186,30)
    board.StudsOffset=Vector3.new(0,3,0)
    board.MaxDistance=68
    local title=Instance.new("TextLabel")
    title.Size=UDim2.fromScale(1,1)
    title.BackgroundTransparency=1
    title.TextColor3=Color3.fromRGB(255,230,173)
    title.TextStrokeTransparency=.12
    title.Font=Enum.Font.Garamond
    title.TextSize=21
    title.Text=text
    title.Parent=board
    board.Parent=part
    return title
end
label(world.Crossing,"East · Spirit valley →")
label(world.Arena,"Duel court · opt in")
label(world.Market,"Sect exchange")
label(world.Vein,"Spirit ore")
for i=0,3 do
    local part=world["Wisp"..i]
    spirits[i+1]={part=part,hp=55,title=label(part,"Ember · 55"),ready=0}
end

local function body(p)
    local c=p.Character
    local root=c and c:FindFirstChild("HumanoidRootPart")
    local h=c and c:FindFirstChildOfClass("Humanoid")
    if root and h and h.Health>0 then return root,h end
end
local function court(v)
    return math.abs(v.Y-3)<6 and D.inside(v.X,v.Z,95,29,23)
end
local function tell(p,text)
    pulse:FireClient(p,"Note",text)
end
-- Pack only resolved player strikes, in order, within this server step.
local function flush(p,viewer)
    local hits=viewer[3]
    if not hits then return end
    if #hits==3 then
        pulse:FireClient(p,"FX",hits[1],hits[2],0,hits[3])
    else
        pulse:FireClient(p,"Impacts",hits)
    end
    viewer[3]=nil
end
local function fx(center,key,delay,id,viewers)
    for p in online do
        local known=viewers and viewers[p]
        local r,h
        if known then
            r,h=known[1],known[2]
        else
            r,h=body(p)
            if viewers then
                known={r,h}
                viewers[p]=known
            end
        end
        -- A previous impact in this step may have killed a viewer.
        if r and h.Health>0 and (r.Position-center).Magnitude<85 then
            if known and id and delay==0 then
                local hits=known[3] or {}
                known[3]=hits
                local n=#hits
                hits[n+1],hits[n+2],hits[n+3]=center,key,id
                if #hits==16*3 then flush(p,known) end
            else
                pulse:FireClient(p,"FX",center,key,delay,id)
            end
        end
    end
end
local function sync(p,a)
    pulse:FireClient(p,"Stats",D.realms[a.realm],math.floor(a.qi),a.insight,a.ore,a.coins,a.duel)
end
local function join(p)
    if online[p] then return end
    local id=p.UserId
    local a=offline[id]
    if a then
        table.remove(order,assert(table.find(order,id)))
        offline[id]=nil
    else
        generation+=1
        a=D.new()
        a.generation=generation
    end
    online[p]=a
    cancel(a)
    a.nextTick=os.clock()+30
    local function dress(c)
        local root=c:WaitForChild("HumanoidRootPart",8)
        if not root or online[p]~=a or p.Character~=c then return end
        for _,piece in {
            {Vector3.new(2.18,.32,1.28),CFrame.new(0,-.68,0),"882326"},
            {Vector3.new(.38,.38,.1),CFrame.new(0,-.67,-.68)*CFrame.Angles(0,0,.785),"e9b654"},
            {Vector3.new(.46,1.85,.12),CFrame.new(.78,-1.42,.68)*CFrame.Angles(-.18,0,.14),"973228"}
        } do
            local silk=Instance.new("Part")
            silk.Name="CourtSilk"
            silk.Size=piece[1]
            silk.Color=Color3.fromHex(piece[3])
            silk.CanCollide,silk.CanTouch,silk.CanQuery=false,false,false
            silk.Massless=true
            silk.CFrame=root.CFrame*piece[2]
            local joint=Instance.new("WeldConstraint",silk)
            joint.Part0,joint.Part1=root,silk
            silk.Parent=c
        end
    end
    if p.Character then task.spawn(dress,p.Character) end
    bindings[p]=p.CharacterAdded:Connect(function(c)
        cancel(a)
        dress(c)
    end)
end
Players.PlayerAdded:Connect(join)
Players.PlayerRemoving:Connect(function(p)
    local a=online[p]
    if a then
        bindings[p]:Disconnect()
        bindings[p]=nil
        cancel(a)
        D.list(a,0)
        online[p]=nil
        local id=p.UserId
        offline[id]=a
        table.insert(order,id)
        if #order>reconnectLimit then
            local oldest=table.remove(order,1)
            vault.coins+=offline[oldest].coins
            offline[oldest]=nil
        end
    end
end)
for _,p in Players:GetPlayers() do join(p) end

-- A stale client must never buy from a later incarnation of an evicted shop.
local function token(a)
    return a.generation.."/"..a.quote
end
local function market(p,a)
    local offers={}
    for other,b in online do
        if other~=p and b.stock>0 then
            table.insert(offers,{other.Name,other.UserId,b.price,token(b),b.stock})
        end
    end
    table.sort(offers,function(x,y) return x[3]<y[3] or x[3]==y[3] and x[2]<y[2] end)
    pulse:FireClient(p,"Market",offers,a.sect,a.mine,a.keeper,a.price,a.stock,a.paused)
end
local function near(r,part)
    return (r.Position-part.Position).Magnitude<=11
end
local function interact(p,key,arg,quote)
    local a=online[p]
    local r,h=body(p)
    local now=os.clock()
    if not a or not r or type(key)~="string" or #key>12 then return end
    if key=="Release" then D.release(a,now) return end
    if now<(a.nextInput or 0) then return end
    a.nextInput=now+.075
    if D.moves[key] then
        if key=="Leap" and h.FloorMaterial==Enum.Material.Air then return tell(p,"Land first") end
        local ok,reason=D.start(a,key,now)
        if not ok then return tell(p,reason) end
        local m=D.moves[key]
        local cast=a.cast
        cast.origin=r.Position
        cast.center=r.Position+r.CFrame.LookVector*(m.reach or 0)
        cast.host=r
        cast.combat=a.duel and court(r.Position)
        if m.radius then fx(cast.center,key,a.cast.strike-now,p.UserId) end
        pulse:FireClient(p,"Wind",key)
    elseif key=="Duel" then
        if not court(r.Position) then return tell(p,"Enter the black and gold court to duel") end
        if a.cast or now<a.ready then return tell(p,"Recover first") end
        a.duel=not a.duel
        tell(p,a.duel and "Duel on · leave the court to stop" or "Duel off")
    elseif key=="Rise" then
        tell(p,D.breakthrough(a))
    elseif key=="Gather" and near(r,world.Vein) then
        if now<(a.harvest or 0) then return tell(p,"Vein replenishing · 5 seconds") end
        if a.ore+a.stock>=30 then return tell(p,"Ore storage full") end
        a.harvest=now+5
        a.ore+=1
        tell(p,"Gathered one spirit ore")
    elseif near(r,world.Market) then
        if key=="Sect" or key=="Mine" or key=="Keeper" then
            tell(p,D.invest(a,vault,key))
        elseif key=="List" then
            tell(p,D.list(a,arg))
        elseif key=="Buy" then
            local seller
            for other,b in online do if other.UserId==arg then seller=b end end
            local version = seller and quote==token(seller) and seller.quote or nil
            tell(p,D.buy(a,seller,vault,version))
        elseif key~="Shop" then return end
        market(p,a)
    else
        return tell(p,"Return to the exchange or vein")
    end
    sync(p,a)
end
pulse.OnServerEvent:Connect(interact)
for _,item in {{world.Market,"Shop","Open exchange"},{world.Vein,"Gather","Gather ore"}} do
    local prompt=Instance.new("ProximityPrompt")
    prompt.ActionText=item[3]
    prompt.RequiresLineOfSight=false
    prompt.HoldDuration=.3
    prompt.Triggered:Connect(function(p) interact(p,item[2]) end)
    prompt.Parent=item[1]
end

local function resolve(p,a,r,h,t,viewers)
    local cast=a.cast
    local key,damage=D.resolve(a,t)
    if not key then return end
    local m=D.moves[key]
    pulse:FireClient(p,"Lag",m.lag)
    if r~=cast.host or (r.Position-cast.origin).Magnitude>9 then return tell(p,"Cast interrupted · stay closer") end
    if key=="Leap" then
        if h.FloorMaterial~=Enum.Material.Air then
            r.AssemblyLinearVelocity=r.CFrame.LookVector*38+Vector3.new(0,84,0)
            fx(r.Position,key,0,nil,viewers)
        end
        return
    end
    fx(cast.center,key,0,p.UserId,viewers)
    if cast.combat and a.duel and court(r.Position) then
        for q,b in online do
            if p==q or not b.duel then continue end
            local target,human=body(q)
            if target and court(target.Position) and (target.Position-cast.center).Magnitude<=m.radius then
                human:TakeDamage(damage)
                tell(q,p.Name.." · "..key.." · "..damage)
            end
        end
    end
    for _,s in spirits do
        if s.hp<=0 or (s.part.Position-cast.center).Magnitude>m.radius then continue end
        s.hp=math.max(0,s.hp-math.round(damage*(1+.18*(a.realm-1))))
        s.title.Text="Ember · "..s.hp
        if s.hp==0 then
            s.part.Transparency=1
            s.title.Text=""
            s.ready=t+8
            s.attacking=false
            tell(p,"Insight +1 · Silver +"..D.reward(a,vault))
        end
    end
end

local last=os.clock()
local nextSync=last
while task.wait(.05) do
    -- Share lookups only within this non-yielding step. Windups run independently.
    local viewers={}
    local t=os.clock()
    for p,a in online do
        local r,h=body(p)
        if not r or not court(r.Position) then a.duel=false end
        if not r then a.cast=nil continue end
        if a.cast then resolve(p,a,r,h,t,viewers) else a.qi=math.min(100,a.qi+12*(t-last)) end
        if t>=a.nextTick then
            D.produce(a,vault)
            a.nextTick=t+30
        end
        if t>=nextSync then sync(p,a) end
    end
    for p,viewer in viewers do flush(p,viewer) end
    if t>=nextSync then nextSync=t+.6 end
    last=t
    for _,s in spirits do
        if t<s.ready then continue end
        if s.hp==0 then
            s.hp=55
            s.part.Transparency=0
            s.title.Text="Ember · 55"
        end
        local pos=s.part.Position
        if s.attacking then
            fx(pos,"Ember",0,nil,viewers)
            for p in online do
                local r,h=body(p)
                if r and (r.Position-pos).Magnitude<=12 then h:TakeDamage(18) end
            end
            s.attacking=false
            s.ready=t+1.5
        else
            s.ready=t+.3
            for p in online do
                local r=body(p)
                if r and (r.Position-pos).Magnitude<=16 then
                    s.attacking=true
                    s.ready=t+.95
                    fx(pos,"Ember",.95,nil,viewers)
                    break
                end
            end
        end
    end
end
