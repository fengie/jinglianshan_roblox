local player=game.Players.LocalPlayer
local input=game:GetService("UserInputService")
local tween=game:GetService("TweenService")
local debris=game:GetService("Debris")
local storage=game:GetService("ReplicatedStorage")
local D=require(storage:WaitForChild("Dao"))
local pulse=storage:WaitForChild("Pulse")
local gui=Instance.new("ScreenGui")
gui.Name="Disciple"
gui.ResetOnSpawn=false
gui.DisplayOrder=2
gui.Parent=player:WaitForChild("PlayerGui")
local ink=Color3.fromHex("201c21")
local paper=Color3.fromHex("f8e6c7")
local gold=Color3.fromHex("f5bd64")
local red=Color3.fromHex("8e3029")
local function frame(w,h,y,anchor)
    local f=Instance.new("Frame")
    f.AnchorPoint=Vector2.new(.5,anchor)
    f.Position=UDim2.new(.5,0,anchor,y)
    f.Size=UDim2.fromOffset(w,h)
    f.Parent=gui
    Instance.new("UICorner",f)
    Instance.new("UIStroke",f).Color=gold
    Instance.new("UIScale",f)
    return f
end
local bar=frame(462,100,-8,1)
local shop=frame(410,244,-32,.5)
shop.Visible=false
local function fit()
    local width,height=gui.AbsoluteSize.X,gui.AbsoluteSize.Y
    if width<40 or height<130 then return end
    bar.UIScale.Scale=math.min(1,(width-12)/462,height/390)
    shop.UIScale.Scale=math.min(1,(width-12)/410,(height-104)/244)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
fit()
local function widget(f,x,y,w,h,text,click)
    local b=Instance.new(click and "TextButton" or "TextLabel")
    b.Size=UDim2.fromOffset(w,h)
    b.Position=UDim2.fromOffset(x,y)
    b.Text=text
    b.TextWrapped=true
    b.Font=Enum.Font.GothamMedium
    b.TextSize=13
    b.BackgroundTransparency=click and 0 or 1
    b.BackgroundColor3=red
    b.TextColor3=paper
    b.Parent=f
    if click then
        Instance.new("UICorner",b)
        b.Activated:Connect(click)
    end
    return b
end
local function paint()
    local dark=player:GetAttribute("InkMode")~=false
    for _,panel in {bar,shop} do
        panel.BackgroundColor3=dark and ink or paper
        for _,element in panel:GetChildren() do
            if element:IsA("TextLabel") then element.TextColor3=dark and paper or ink end
        end
    end
end
local status=widget(bar,5,1,452,24,"Entering valley…")
local note=widget(bar,4,23,338,30,"Cross the red bridge · face a spirit to strike")
local phase=widget(bar,342,23,116,30,"Ready")
local count=0
local function message(text)
    count+=1
    local n=count
    note.Text=text
    task.delay(4,function() if count==n then note.Text="Hold R to charge · B to break through" end end)
end
local function send(key,...) pulse:FireServer(key,...) end
local held
local actions={Q="Petal",F="Tide",R="Lotus",T="Leap",B="Rise",V="Duel"}
for i,k in {"Q","F","R","T","B","V"} do
    local key=actions[k]
    local button=widget(bar,7+75*(i-1),54,72,40,k.." "..key,function()
        if k~="R" then send(key) end
    end)
    if k=="R" then
        button.InputBegan:Connect(function(e)
            if e.UserInputType==Enum.UserInputType.Touch or e.UserInputType==Enum.UserInputType.MouseButton1 then
                held=e
                send("Lotus")
            end
        end)
    end
end
input.InputBegan:Connect(function(e,handled)
    if handled or shop.Visible then return end
    local key=actions[e.KeyCode.Name]
    if key then send(key) end
end)
input.InputEnded:Connect(function(e)
    if e==held or e.KeyCode==Enum.KeyCode.R or (held and e.UserInputType==Enum.UserInputType.MouseButton1) then
        held=nil
        send("Release")
    end
end)

local offers,index,price={},1,3
local header=widget(shop,8,4,346,34,"")
widget(shop,358,6,44,32,"Close",function() shop.Visible=false end)
local investments={}
for i,k in {"Sect","Mine","Keeper"} do
    investments[i]=widget(shop,10+132*(i-1),42,126,36,k,function() send(k) end)
end
local listing=widget(shop,8,80,394,28,"")
local list=widget(shop,59,110,170,36,"",function() send("List",price) end)
local function adjust(delta)
    price=math.clamp(price+delta,1,99)
    list.Text="Offer 1 ore · "..price.." silver"
end
adjust(0)
widget(shop,10,110,44,36,"−",function() adjust(-1) end)
widget(shop,234,110,44,36,"+",function() adjust(1) end)
widget(shop,284,110,116,36,"Withdraw",function() send("List",0) end)
local offer=widget(shop,10,148,390,40,"")
local function browse(dx)
    index=#offers>0 and (index-1+dx)%#offers+1 or 1
    local o=offers[index]
    offer.Text=o and (index.."/"..#offers.." · "..o[1].." · "..o[5].." ore · "..o[3].." silver each") or "No other stalls selling · refresh for new offers"
end
widget(shop,10,194,54,38,"Prev",function() browse(-1) end)
widget(shop,70,194,54,38,"Next",function() browse(1) end)
widget(shop,130,194,132,38,"Buy one",function()
    local o=offers[index]
    if o then send("Buy",o[2],o[4]) else message("No offers") end
end)
widget(shop,268,194,132,38,"Refresh",function() send("Shop") end)
player:GetAttributeChangedSignal("InkMode"):Connect(paint)
paint()

-- Optional presentation layer. Warning geometry never spends the accent budget.
local module=storage:FindFirstChild("Flow")
local flow=if module then require(module) else nil
local warnings={}
local burstLimit,burstsPerSecond=8,10
local bursts,lastBurst=burstLimit,os.clock()
local function effect(pos,key,delay,id)
    if id and warnings[id] then warnings[id]:Destroy() warnings[id]=nil end
    local radius=key=="Ember" and 12 or D.moves[key].radius or 4
    local ring=Instance.new("Part")
    ring.Anchored=true
    ring.CanCollide,ring.CanTouch,ring.CanQuery=false,false,false
    ring.Shape=Enum.PartType.Cylinder
    ring.Material=Enum.Material.Neon
    ring.Color=key=="Ember" and Color3.fromHex("ff4933") or key=="Lotus" and gold or Color3.fromHex("67e9cf")
    ring.Transparency=delay>0 and .75 or .4
    ring.Size=Vector3.new(.1,2*radius,2*radius)
    ring.CFrame=CFrame.new(pos-Vector3.new(0,2.6,0))*CFrame.Angles(0,0,math.pi/2)
    ring.Parent=workspace
    local duration=delay>0 and delay or .24
    tween:Create(ring,TweenInfo.new(duration),{Transparency=delay>0 and .5 or 1,
        Size=Vector3.new(delay>0 and .16 or 3,2*radius,2*radius)}):Play()
    debris:AddItem(ring,duration)
    if delay>0 then
        if id then
            warnings[id]=ring
            task.delay(delay,function() if warnings[id]==ring then warnings[id]=nil end end)
        end
        return
    end
    -- Only petals spend the budget. Rings and warning cleanup always run.
    local now=os.clock()
    bursts=math.min(burstLimit,bursts+(now-lastBurst)*burstsPerSecond)
    lastBurst=now
    if bursts<1 then return end
    bursts-=1
    if flow then flow.contact(pos,ring.Color,1,true) return end
    for i=1,6 do
        local petal=ring:Clone()
        petal.Shape=Enum.PartType.Ball
        petal.Size=Vector3.new(.45,.16,1.8)
        local start=CFrame.new(pos)*CFrame.Angles(0,i*math.pi/3,0)
        petal.CFrame=start
        petal.Parent=workspace
        tween:Create(petal,TweenInfo.new(.38),{CFrame=start*CFrame.new(0,2,-radius)*CFrame.Angles(.8,0,.5),Transparency=1}):Play()
        debris:AddItem(petal,.4)
    end
end
local function impacts(hits)
    for i=1,#hits,3 do
        effect(hits[i],hits[i+1],0,hits[i+2])
    end
end
local sequence=0
pulse.OnClientEvent:Connect(function(kind,a,b,c,d,e,f,g)
    if kind=="Stats" then
        status.Text=a.." · Qi "..b.." · Insight "..c.." · Ore "..d.." · Silver "..e..(f and " · DUEL" or "")
    elseif kind=="Note" then message(a)
    elseif kind=="FX" then effect(a,b,c,d)
    elseif kind=="Impacts" then impacts(a)
    elseif kind=="Wind" then
        sequence+=1
        phase.Text=a=="Lotus" and "Charging" or "Startup"
    elseif kind=="Lag" then
        local id=sequence
        phase.Text="Recover "..a.."s"
        task.delay(a,function() if sequence==id then phase.Text="Ready" end end)
    elseif kind=="Market" then
        offers=a
        header.Text=b and player.Name.." Pavilion" or "Sect exchange · server session"
        investments[1].Text=b and "Sect founded" or "Found sect · 4"
        investments[2].Text=c and (g and "Resume mine" or "Pause · 1 per 30s") or "Open mine · 6"
        investments[3].Text=d and "Keeper hired" or "Hire keeper · 5"
        listing.Text="Your stall · "..f.." ore · "..e.." silver each"
        browse(0)
        shop.Visible=true
    end
end)
player.CharacterAdded:Connect(function()
    phase.Text="Ready"
    shop.Visible=false
end)
