-- Solo Studio client. Focus the viewport before the countdown ends.
if not game then return end
local r=game:GetService("RunService")
assert(r:IsStudio() and r:IsClient() and r:IsRunning() and #game.Players:GetPlayers()==1)
local v=game:GetService("UserInputService"):CreateVirtualInput()
local char=game.Players.LocalPlayer.Character
local root=char.HumanoidRootPart
local cam=workspace.CurrentCamera
local function tap(k)
    v:SendKey(true,k,false)
    task.wait(.055)
    v:SendKey(false,k,false)
end
task.wait(9)
local travel=game.ReplicatedStorage.VisitCourt
travel:FireServer("@08 Mirror lake")
task.wait(3)
local failures,seams=0,0
local query=RaycastParams.new()
query.FilterDescendantsInstances={char}
query.RespectCanCollide=true
local function gap(p)
    local floor=workspace:Raycast(p,-Vector3.yAxis*7,query)
    return if floor then floor.Distance else 100
end
local function test(k,at,dir,wall)
    root.CFrame=CFrame.new(at)
    root.AssemblyLinearVelocity=Vector3.zero
    local backView=if k==Enum.KeyCode.S then dir elseif k==Enum.KeyCode.W then -dir else Vector3.zAxis
    cam.CFrame=CFrame.lookAt(at+Vector3.yAxis*7+backView*14,at)
    task.wait(.75)
    tap(k)
    task.wait(.06)
    local p=root.Position
    local last=root.Position
    local ground=gap(p)
    assert(ground<6)
    local back,rise,cross,brake=0,0,0,false
    local speeds={}
    local active=false
    local locked=true
    local auto=char.Humanoid.AutoRotate
    local t=0
    local peak,drift,stuck,worst=0,0,0,0
    v:SendKey(true,k,false)
    local held=true
    while t<.55 do
        local dt=r.PreRender:Wait()
        worst=math.max(worst,dt)
        t+=dt
        if t>.06 and held then v:SendKey(false,k,false)
            held=false end
        local step=root.Position-last
        last=root.Position
        rise=math.max(rise,math.abs(gap(last)-ground))
        cross=math.max(cross,math.abs((last-p):Dot(dir:Cross(Vector3.yAxis))))
        back=math.max(back,-step:Dot(dir))
        if peak>200 and step:Dot(dir)>.05 and step:Dot(dir)<dt*150 then brake=true end
        local speed=root.AssemblyLinearVelocity:Dot(dir)
        if speed>100 then
            locked=locked and not char.Humanoid.AutoRotate and root.CFrame.LookVector:Dot(-backView)>.99
                and char.Torso.CFrame.LookVector:Dot(-backView)>.78
        end
        active=active or speed>50
        peak=math.max(peak,speed)
        if speed>60 and step:Dot(dir)<.05 then stuck+=1 end
        if t>.43 then drift=math.max(drift,math.abs(speed)) end
        table.insert(speeds,math.round(speed))
    end
    local d=(root.Position-p):Dot(dir)
    print("G82 dash",k.Name,math.round(d*10)/10,math.round(peak),math.round(drift),stuck,math.round(worst*1000),table.concat(speeds,","))
    local valid=if wall then d>=1 and d<9 else d>=64 and d<=75 and brake and peak>=315
    print("G82 dash check",math.round(rise*100),math.round(cross*100),math.round(back*100),brake)
    if not locked or char.Humanoid.AutoRotate~=auto or not active or not valid or drift>1 or rise>.55 or cross>.6 or back>.45 or stuck>1 or root.Flicker.Enabled or worst>.1 then failures+=1 end
end
assert(char.Humanoid.RigType==Enum.HumanoidRigType.R6)
local at=Vector3.new(3072,262,92)
local z,x=Vector3.zAxis,Vector3.xAxis
test(Enum.KeyCode.W,at,-z)
test(Enum.KeyCode.S,at,z)
test(Enum.KeyCode.A,at-z*40,-x)
test(Enum.KeyCode.D,at-z*40,x)
test(Enum.KeyCode.D,at+x*16+z*40,x,true)
local wall=Instance.new("Part")
wall.Anchored=true
wall.Size=Vector3.new(.2,10,6)
wall.CFrame=CFrame.new(at+x*10+z*3.9)
wall.Parent=workspace
test(Enum.KeyCode.D,at,x,true)
wall:Destroy()
travel:FireServer("@02 High court")
task.wait(3)
for _,a in workspace.PeakCourt:GetChildren() do
    if a.Name:match("^Apron%d+$") then
        seams+=1
        local side=if a.Position.Z < -3400 then 1 else -1
        local edge=a.Position+Vector3.yAxis*14
        print("G82 dash seam",a.Name)
        test(Enum.KeyCode.S,edge-z*36,z)
        test(Enum.KeyCode.W,edge+z*36,-z)
        local lane=a.CFrame.RightVector
        local joint=edge+lane*side*a.Size.X*.5
        test(Enum.KeyCode.S,joint-lane*36,lane)
        test(Enum.KeyCode.W,joint+lane*36,-lane)
    end
end
travel:FireServer("@01 Gate")
print("G82 dash failures",failures)
assert(failures==0 and seams==8)
