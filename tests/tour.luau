-- Solo Studio Play client only. Paste all at once and focus the viewport.
local function stats(times)
    table.sort(times)
    return times[math.ceil(#times*.95)],times[#times]
end
if not game then
    local t=table.create(20,16)
    t[1]=80
    local p95,maximum=stats(t)
    assert(p95==16 and maximum==80)
    return
end
local run=game:GetService("RunService")
local input=game:GetService("UserInputService")
local st=game:GetService("Stats")
local store=game.ReplicatedStorage
local c=workspace.CurrentCamera
local p=game.Players.LocalPlayer
assert(run:IsClient() and run:IsStudio() and run:IsRunning() and #game.Players:GetPlayers()==1)
local root=p.Character.HumanoidRootPart
local gate=store.Travel["01 Gate"]
local stops=store.Travel:GetChildren()
table.sort(stops,function(a,b) return a.Name<b.Name end)
assert(#stops==16 and (root.Position-gate.Value).Magnitude<24 and c.CameraType==Enum.CameraType.Custom)
assert(not p:GetAttribute("TourActive") and not p:GetAttribute("BrowsingGallery"))
local v=assert(input:CreateVirtualInput())
local function key(k)
    v:SendKey(true,k,false)
    task.wait(.08)
    v:SendKey(false,k,false)
    task.wait(.3)
end
local function click(t)
    for _,b in p.PlayerGui.KunlunGallery:GetDescendants() do
        if b:IsA("TextButton") and b.Text:sub(1,#t)==t then
            local x=b.AbsolutePosition+b.AbsoluteSize/2+game:GetService("GuiService"):GetGuiInset()
            v:SendMousePosition(x)
            task.wait(.1)
            v:SendMouseButton(x,Enum.UserInputType.MouseButton1,true,0)
            task.wait(.08)
            v:SendMouseButton(x,Enum.UserInputType.MouseButton1,false,0)
            task.wait(.3)
            return
        end
    end
    error(t)
end
local function population()
    local parts={}
    local folders=0
    local function scan(f)
        for _,a in f:GetChildren() do
            if a:GetAttribute("ResidentId") then table.insert(parts,a.HumanoidRootPart) end
        end
    end
    for _,f in workspace:GetChildren() do
        if f.Name=="PeakLife" or f.Name=="RiverLife" or f.Name=="LakeActivity" then
            folders+=1
            scan(f)
        end
    end
    local ranks=workspace.PeakCourt:FindFirstChild("Assembly")
    if ranks then scan(ranks) end
    return parts,folders
end
local flags,steps,rows=0,0,0
local function sample(label,seconds,turn)
    local parts=population()
    local times,last={},{}
    local elapsed,slow,cpu,gpu,jump,moves=0,0,0,0,0,0
    while elapsed<seconds do
        local dt=run.PreRender:Wait()
        elapsed+=dt
        table.insert(times,dt*1000)
        if dt>1/30 then slow+=1 end
        cpu+=st.RenderCPUFrameTime
        gpu+=st.RenderGPUFrameTime
        for _,part in parts do
            local pos=part.Position
            local _,shown=c:WorldToViewportPoint(pos)
            if shown and (pos-c.CFrame.Position).Magnitude>160 then
                if last[part] then
                    local d=(last[part]-pos).Magnitude
                    if d>.001 then
                        moves+=1
                        jump=math.max(jump,d)
                    end
                end
                last[part]=pos
            else last[part]=nil end
        end
        if turn then
            c.CFrame=c.Focus*CFrame.Angles(0,math.min(1,elapsed/seconds)*math.pi*2,0)*CFrame.new(0,6,22)
        end
    end
    local n=#times
    local tail,peak=stats(times)
    local live,folders=population()
    local alert=tail>33 or peak>100 or jump>1
    if alert then flags+=1 end
    rows+=1
    steps+=moves
    print("Tour",label,string.format("fps %.1f p95 %.1f max %.1f slow %d/%d cpu %.1f gpu %.1f steps %d jump %.3f rigs %d folders %d inst %d",n/elapsed,tail,peak,slow,n,cpu*1000/n,gpu*1000/n,moves,jump,#live,folders,st.InstanceCount),if alert then "REVIEW" else "-")
    return #live,folders
end
local function visit(stop)
    assert(#game.Players:GetPlayers()==1 and root.Parent)
    store.VisitCourt:FireServer("@"..stop.Name)
    local count,folders=sample(stop.Name.." entry",2)
    assert((root.Position-stop.Value).Magnitude<24,"arrival "..stop.Name)
    if stop==gate then assert(count==0 and folders==0,"retained activity") end
    c.CameraType=Enum.CameraType.Scriptable
    c.Focus=CFrame.new(root.Position+Vector3.new(0,4,0))
    c.CFrame=c.Focus*CFrame.new(0,6,22)
    sample(stop.Name.." still",2)
    sample(stop.Name.." turn",2,true)
    c.CameraType=Enum.CameraType.Custom
end
local overview=false
local function tour()
    print("Tour ready")
    task.wait(10)
    visit(gate)
    click("Browse")
    assert(p:GetAttribute("BrowsingGallery"),"browser")
    sample("gallery",2)
    click("Next")
    sample("next",2)
    click("Back")
    assert(not p:GetAttribute("BrowsingGallery"))
    key(Enum.KeyCode.P)
    overview=c.CameraType==Enum.CameraType.Scriptable
    assert(overview)
    assert(sample("assembly",4)==12)
    key(Enum.KeyCode.B)
    assert(sample("empty",3)==0)
    key(Enum.KeyCode.B)
    assert(sample("restored",3)==12)
    key(Enum.KeyCode.P)
    overview=false
    assert(c.CameraType==Enum.CameraType.Custom)
    for i=2,#stops do visit(stops[i]) end
    visit(gate)
    assert(steps>0,"no distant motion observed")
end
local cf,focus=c.CFrame,c.Focus
p:SetAttribute("TourActive",true)
local lost=input.WindowFocusReleased:Connect(function()
    flags+=1
    print("Tour invalid focus")
end)
local ok,err=pcall(tour)
lost:Disconnect()
if p:GetAttribute("BrowsingGallery") then pcall(click,"Back") end
if overview then pcall(key,Enum.KeyCode.P) end
if not ok then
    task.wait(1)
    store.VisitCourt:FireServer("@"..gate.Name)
    task.wait(2)
end
c.CFrame,c.Focus,c.CameraType=cf,focus,Enum.CameraType.Custom
p:SetAttribute("TourActive",nil)
assert(ok,err)
print("Tour complete",rows,flags,steps)
