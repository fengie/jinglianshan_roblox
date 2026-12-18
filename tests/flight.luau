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
print("G82 air rig",char.Humanoid.RigType,root:FindFirstChild("Dash"))
assert(char.Humanoid.RigType==Enum.HumanoidRigType.R6 and not root:FindFirstChild("Dash"))
local W,J=Enum.KeyCode.W,Enum.KeyCode.Space
local at=Vector3.new(3072,262,88)
local function flight(mode)
    root.CFrame=CFrame.new(at)
    root.AssemblyLinearVelocity=Vector3.zero
    cam.CFrame=CFrame.lookAt(at+Vector3.new(0,7,14),at)
    task.wait(.8)
    local floor=root.Position.Y
    if mode=="rising" or mode=="falling" then tap(J) end
    if mode=="falling" then task.wait(.17) end
    tap(W)
    task.wait(.055)
    local p=root.Position
    local up=root.AssemblyLinearVelocity.Y
    v:SendKey(true,W,false)
    local upright=true
    local drop=0
    local released,jumpUp=false,false
    local t,first,early,high,peak,enabled=0,0,0,p.Y,0,false
    while t<1.05 do
        t+=r.PreRender:Wait()
        upright=upright and root.CFrame.UpVector.Y>.85 and char.Humanoid:GetState()~=Enum.HumanoidStateType.FallingDown
        if first==0 and -root.AssemblyLinearVelocity.Z>80 then
            enabled=true
            first=t
            if mode=="during" then v:SendKey(true,J,false) end
        end
        if t<.07 then early=p.Z-root.Position.Z end
        if t>=.07 and not released then released=true
            v:SendKey(false,W,false) end
        if t>=.14 and not jumpUp and mode=="during" then jumpUp=true
            v:SendKey(false,J,false) end
        if enabled and -root.AssemblyLinearVelocity.Z>15 then drop=math.max(drop,high-root.Position.Y) end
        high=math.max(high,root.Position.Y)
        peak=math.max(peak,-root.AssemblyLinearVelocity.Z)
    end
    local d=p.Z-root.Position.Z
    print("G82 air",mode,math.round(up),math.round(d*10)/10,math.round(peak),math.round(high-floor),math.round(early),enabled,upright,math.round(drop*100))
    local phase=if mode=="rising" then up>0 elseif mode=="falling" then up<0 else true
    return phase and upright and enabled and drop<.4 and d>64 and d<75 and peak>315 and early>3 and (mode=="ground" or high-floor>3) and not root.Flicker.Enabled and root.AssemblyLinearVelocity.Magnitude<1
end
local ok=true
for _,mode in {"ground","rising","falling","during"} do
    local pass=flight(mode)
    ok=ok and pass
end
-- Start high enough to outlast cooldown and both double taps.
root.CFrame=CFrame.new(at+Vector3.yAxis*200)
root.AssemblyLinearVelocity=Vector3.zero
task.wait(.15)
local function burst(k)
    tap(k)
    task.wait(.055)
    local start=root.Position
    tap(k)
    task.wait(.32)
    return ((root.Position-start)*Vector3.new(1,0,1)).Magnitude
end
local first=burst(W)
task.wait(.24)
local second=burst(Enum.KeyCode.A)
assert(char.Humanoid.FloorMaterial==Enum.Material.Air and first>60 and second<14)
task.wait(1.6)
assert(char.Humanoid.FloorMaterial~=Enum.Material.Air)
local again=burst(Enum.KeyCode.S)
print("Air charge",first,second,again)
assert(again>60)
travel:FireServer("@01 Gate")
print("G82 air complete",ok)
assert(ok)
