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
local W,D,J=Enum.KeyCode.W,Enum.KeyCode.D,Enum.KeyCode.Space
local at=Vector3.new(3072,262,70)
local function reset()
    root.CFrame=CFrame.new(at)
    root.AssemblyLinearVelocity=Vector3.zero
    cam.CFrame=CFrame.lookAt(at+Vector3.new(0,7,14),at)
    task.wait(.75)
    return root.Position.Y
end
local function key(k,down)
    v:SendKey(down,k,false)
end
local base=reset()
tap(J)
task.wait(.22)
key(D,true)
task.wait(.06)
tap(J)
local boost=root.AssemblyLinearVelocity
key(D,false)
task.wait(.22)
tap(J)
local third=root.AssemblyLinearVelocity.Y
print("G82 leap",boost.X,boost.Y,third,root.Position.Y-base)
task.wait(.85)
local wall=Instance.new("Part")
wall.Anchored=true
wall.Size=Vector3.new(24,60,2)
wall.Position=Vector3.new(at.X,base+27,at.Z-5)
wall.Parent=workspace
local function climb(t)
    reset()
    key(W,true)
    task.wait(.14)
    key(J,true)
    task.wait(t)
    key(J,false)
    key(W,false)
    return root.Position.Y-base
end
local short=climb(.22)
local tall=climb(.98)
print("G82 climb",short,tall,root.AssemblyLinearVelocity.Y)
task.wait(.9)
local saved=climb(.42)
task.wait(.12)
tap(J)
local after=root.AssemblyLinearVelocity.Y
tap(D)
task.wait(.05)
local x=root.Position.X
tap(D)
task.wait(.35)
local d=root.Position.X-x
wall:Destroy()
print("G82 chain",saved,after,d)
task.wait(1)
local landed=math.abs(root.Position.Y-base)<.25
travel:FireServer("@01 Gate")
print("G82 park",landed)
assert(landed and boost.X>12 and boost.Y>25 and third<23 and short>3 and tall>short+8 and tall<36 and saved>9 and after>25 and d>64 and d<75)
