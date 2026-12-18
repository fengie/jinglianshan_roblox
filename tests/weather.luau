-- In fresh solo Studio Play at Gate, paste the client command and focus the viewport.
-- Use normal motion and the default cloud setting. Stop Play to restore the preview.
if not game then return end
local r=game:GetService("RunService")
assert(r:IsStudio() and r:IsClient() and r:IsRunning() and #game.Players:GetPlayers()==1)
local v=game:GetService("UserInputService"):CreateVirtualInput()
local function key(k)
    v:SendKey(true,k,false)
    task.wait(.08)
    v:SendKey(false,k,false)
    task.wait(.6)
end
local function bench(folder,on)
    local field=workspace:FindFirstChild("ValleyAir")
    assert((field~=nil)==on)
    local from={}
    if field then
        assert(#field:GetChildren()==12)
        for _,part in field:GetChildren() do from[part]=part.Position end
    end
    local count,rate,wings=0,0,{}
    for _,part in folder:GetChildren() do
        if part:FindFirstChild("Contour") then assert(part.Transparency==1) end
        local anchor=part:FindFirstChild("CloudWind")
        if anchor then
            local fog=anchor.CloudSilk
            assert(fog.Enabled and fog.Speed.Min>=8 and fog.Lifetime.Max<=7)
            if part.Name:sub(1,7)=="Cumulus" then
                local center=anchor.WorldPosition+Vector3.new(fog.Speed.Min/.8*3,0,5)
                assert(center.Y>290 and center.Z> -120 and center.Z< -85)
                wings[math.sign(center.X-3072)]=true
            end
            count+=1
            rate+=fog.Rate
        end
    end
    assert(count<=32 and rate<=16.001 and (count>0)==on)
    if on and folder.Name=="Mists" then assert(wings[-1] and wings[1]) end
    local dt,times,slow=0,{},0
    while dt<10 do
        local t=r.PreRender:Wait()
        dt+=t
        table.insert(times,t*1000)
        if t>1/30 then slow+=1 end
    end
    table.sort(times)
    local n=#times
    print("Effects",folder.Name,on,string.format("fps %.1f p95 %.1f p99 %.1f max %.1f slow %d emitters %d",n/dt,times[math.ceil(n*.95)],times[math.ceil(n*.99)],times[n],slow,count))
    for part,p in from do
        local dx=part.Position.X-p.X
        assert(dx>80 or dx< -280)
    end
end
task.wait(10)
local seen=0
for _,model in workspace:GetChildren() do
    if table.find({"TeaCounter","StonePagoda","Maple","Pine","BannerPole"},model.Name) then
        local solids=0
        for _,part in model:GetDescendants() do
            if part:IsA("BasePart") and part.CanCollide and part.CanQuery then solids+=1 end
        end
        assert(solids>0,model.Name)
        seen+=1
    end
end
assert(seen==6)
local avatar=game.Players.LocalPlayer.Character
local pool=workspace.LocalEffects
assert(#pool:GetChildren()==0)
local hand=avatar:FindFirstChild("RightHand") or avatar["Right Arm"]
local function relative()
    return avatar.HumanoidRootPart.CFrame:PointToObjectSpace(hand.Position)
end
local rest=relative()
local mouse=workspace.CurrentCamera.ViewportSize/2
v:SendMouseButton(mouse,Enum.UserInputType.MouseButton1,true,0)
task.wait(.08)
v:SendMouseButton(mouse,Enum.UserInputType.MouseButton1,false,0)
local start,reach=os.clock(),0
while os.clock()-start<.55 do
    r.PreRender:Wait()
    reach=math.max(reach,(relative()-rest).Magnitude)
end
task.wait(.3)
print("Effects palm",reach,(relative()-rest).Magnitude)
assert(reach>1 and (relative()-rest).Magnitude<.65)
assert(#pool:GetChildren()==1)
key(Enum.KeyCode.Space)
task.wait(1)
assert(#pool:GetChildren()==2)
avatar.HumanoidRootPart.CFrame+=Vector3.yAxis*34
task.wait(1.6)
assert(#pool:GetChildren()==3)
for i=1,10 do
    v:SendMouseButton(mouse,Enum.UserInputType.MouseButton1,true,0)
    task.wait(.08)
    v:SendMouseButton(mouse,Enum.UserInputType.MouseButton1,false,0)
    task.wait(.6)
    task.wait(.1)
end
assert(#pool:GetChildren()==3)
for _,anchor in pool:GetChildren() do
    assert(anchor.Sound.IsLoaded and anchor.PointLight.Brightness==0)
end
key(Enum.KeyCode.T)
local function compare(folder)
    bench(folder,true)
    key(Enum.KeyCode.C)
    bench(folder,false)
    key(Enum.KeyCode.C)
    bench(folder,true)
end
compare(workspace.CloudPass)
local function go(where)
    game.ReplicatedStorage.VisitCourt:FireServer("@"..where)
    task.wait(3)
end
go("02 High court")
compare(workspace.PeakCourt.Sea)
go("08 Mirror lake")
compare(workspace.MirrorLake.Mists)
go("01 Gate")
assert(#workspace.ValleyAir:GetChildren()==12 and not workspace:FindFirstChild("LakeActivity"))
print("Effects complete",#workspace.LocalEffects:GetChildren(),#workspace.ValleyAir:GetChildren())
