-- Run the actual view controller with small service doubles. No renderer or physics.
local function signal()
    return {Connect=function(self, callback) table.insert(self,callback) end}
end
local function object()
    return {
        WaitForChild=function(self,key) return assert(self[key],key) end,
        FindFirstChild=function(self,key) return self[key] end,
        GetAttribute=function(self,key) return self[key] end,
        SetAttribute=function(self,key,value) self[key]=value end,
        Activated=signal(),
    }
end
local function args(...) return {...} end
local Vector2, Vector3, Color3 = {new=args}, {new=args}, {new=args,fromRGB=args}
local UDim2, UDim = {new=args,fromOffset=args}, {new=args}
local CFrame = {new=function(...) return {Position=args(...)} end,lookAt=args}
local Instance = {new=object}
local Enum = {Font={}, CameraType={Custom=1,Scriptable=2},
    KeyCode=setmetatable({}, {__index=function(_,key) return key end})}
local workspace = object()
workspace.CurrentCamera = {CameraType=1,FieldOfView=73,CFrame="start",Focus="target"}
workspace.MirrorLake,workspace.CloudPass,workspace.Terrain = {},{},object()
workspace.Terrain.HighCloud = {Enabled=true}
local user = object()
user.CharacterAdded,user.CharacterRemoving,user.PlayerGui = signal(),signal(),{}
local game = {Players={LocalPlayer=user},GetService=function(self,name) return assert(self[name],name) end,
    UserInputService={InputBegan=signal()}, Lighting=object(), ReplicatedStorage=object(),
    TweenService={}, ProximityPromptService={Enabled=true}, RunService={IsStudio=function() return false end}}
game.Lighting.ValleyMist,game.Lighting.RicePaper = {},{}
local store = game.ReplicatedStorage
store.VisitCourt,store.PeakCourt = {},object()
local peak = store.PeakCourt
peak.Parent,peak.Assembly,peak.Formation,peak.Sea = store,{Parent=peak},{Parent=peak},{Parent=peak}

-- SERVER_SOURCE

local cam = workspace.CurrentCamera
local function key(code)
    for _,press in game.UserInputService.InputBegan do press({KeyCode=code},false) end
end
for i=1,100 do
    key("G")
    assert(peak.Parent==workspace and cam.FieldOfView==68 and peak.Assembly.Parent==peak)
    assert(high.Visible and tour.Visible and not game.ProximityPromptService.Enabled)
    high.Activated[1]()
    assert(cam.FieldOfView==55)
    local fixed = cam.CFrame
    key("B")
    assert(peak.Assembly.Parent==store and cam.CFrame==fixed)
    tour.Activated[1]()
    assert(peak.Assembly.Parent==peak and cam.CFrame==fixed)
    key("F")
    key("B")
    if i%2==0 then user.CharacterRemoving[1]() else key("H") key("G") end
    assert(peak.Parent==store and peak.Assembly.Parent==peak and peak.Formation.Parent==peak)
    assert(cam.CameraType==1 and cam.FieldOfView==73 and cam.CFrame=="start" and cam.Focus=="target")
    assert(game.ProximityPromptService.Enabled and not tour.Visible)
end
print("100 sect view cycles restored camera, prompts and layers with service doubles")
