-- Compare the same view on this client. Leave other editors and the server alone.
local lighting = game:GetService("Lighting")
local input = game:GetService("UserInputService")
local mist = lighting:WaitForChild("ValleyMist")
local grade = lighting:WaitForChild("RicePaper")
local flat = {
    ClockTime = 14.5, Brightness = 2, Ambient = Color3.fromRGB(127,127,127),
    OutdoorAmbient = Color3.fromRGB(172,167,176), ColorShift_Top = Color3.new(),
    EnvironmentDiffuseScale = 0, EnvironmentSpecularScale = 0, GlobalShadows = false,
}
local morning = {}
for key in flat do morning[key] = lighting[key] end
local active = true
input.InputBegan:Connect(function(key, handled)
    if handled or key.KeyCode ~= Enum.KeyCode.L then return end
    active = not active
    mist.Parent = if active then lighting else script
    grade.Enabled = active
    local settings = if active then morning else flat
    for name, value in settings do lighting[name] = value end
end)

-- V frames the architecture and both cloud layers from a repeatable position.
local clouds = workspace.Terrain:WaitForChild("HighCloud")
local backdrop = workspace:WaitForChild("CloudPass")
local storage = game:GetService("ReplicatedStorage")
local visit = storage:WaitForChild("VisitCourt")
local player = game.Players.LocalPlayer
local court = storage:WaitForChild("PeakCourt")
local formation = court:WaitForChild("Formation")
local sea = court:WaitForChild("Sea")
local prompts = game:GetService("ProximityPromptService")
local saved
local view
local refresh
local function restore()
    if not saved then return end
    court.Parent = storage
    formation.Parent = court
    sea.Parent = if clouds.Enabled then court else storage
    view = nil
    local camera = workspace.CurrentCamera
    camera.CFrame, camera.Focus = saved.frame, saved.focus
    camera.FieldOfView, camera.CameraType = saved.fov, saved.mode
    prompts.Enabled = saved.prompts
    saved = nil
    refresh()
end

local walking
local function stopWalk()
    if walking then
        walking:Move(Vector3.zero)
        walking = nil
        refresh()
    end
end

local function selectView(code)
    if code == Enum.KeyCode.B then
        if walking then stopWalk() return end
        local avatar = player.Character
        if saved or not avatar or not avatar:GetAttribute("InCourt") then return end
        local root = avatar:FindFirstChild("HumanoidRootPart")
        local humanoid = avatar:FindFirstChildOfClass("Humanoid")
        if not root or not humanoid or math.abs(root.Position.X+640)>10 then return end
        walking = humanoid
        refresh()
        local returning = root.Position.Z < 30
        local targets = if returning then {0,80,183} else {100,15,-65,-106}
        for _,z in targets do
            if (z-root.Position.Z)*(if returning then 1 else -1)>0 then
                humanoid:MoveTo(Vector3.new(-640,if z < -100 then 12 elseif z==100 then 8 else 0,z))
                if not humanoid.MoveToFinished:Wait() or walking ~= humanoid then break end
            end
        end
        if walking == humanoid then stopWalk() end
        return
    end
    if code == Enum.KeyCode.M or code == Enum.KeyCode.H or code == Enum.KeyCode.G or code == Enum.KeyCode.V then
        stopWalk()
    end
    if code == Enum.KeyCode.M then
        restore()
        visit:FireServer()
    elseif code == Enum.KeyCode.C then
        clouds.Enabled = not clouds.Enabled
        sea.Parent = if clouds.Enabled then court else storage
        for _, layer in backdrop:GetChildren() do
            if layer.Name:match("^Vapor") then
                layer.LocalTransparencyModifier = if clouds.Enabled then 0 else 1
            end
        end
    elseif code == Enum.KeyCode.F and view == Enum.KeyCode.G then
        formation.Parent = if formation.Parent == court then storage else court
        refresh()
    elseif code == Enum.KeyCode.V or code == Enum.KeyCode.G or code == Enum.KeyCode.H then
        if saved then
            local same = view == code
            restore()
            if same then return end
        end
        local camera = workspace.CurrentCamera
        if camera.CameraType ~= Enum.CameraType.Custom then return end
        saved = {frame=camera.CFrame, focus=camera.Focus, fov=camera.FieldOfView, mode=camera.CameraType, prompts=prompts.Enabled}
        prompts.Enabled = false
        view = code
        refresh()
        camera.CameraType = Enum.CameraType.Scriptable
        if view == Enum.KeyCode.H then
            camera.FieldOfView = 62
            camera.Focus = CFrame.new(-640,18,-20)
            camera.CFrame = CFrame.lookAt(Vector3.new(-640,121,226),camera.Focus.Position)
            return
        end
        if view == Enum.KeyCode.G then
            court.Parent = workspace
            camera.FieldOfView = 51
            camera.Focus = CFrame.new(1400,76,0)
            camera.CFrame = CFrame.lookAt(Vector3.new(1400,32,204),camera.Focus.Position)
            return
        end
        camera.FieldOfView = 55
        camera.Focus = CFrame.new(0,30,30)
        camera.CFrame = CFrame.lookAt(Vector3.new(0,17,118),camera.Focus.Position)
    end

end

local ui = Instance.new("ScreenGui")
ui.Name = "WorkshopViews"
ui.ResetOnSpawn = false
ui.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
local function button(label, offset, code)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(90,31)
    b.AnchorPoint = Vector2.new(.5,1)
    b.Position = UDim2.new(.5,offset,1,-6)
    b.Font = Enum.Font.GothamMedium
    b.TextSize = 13
    b.TextColor3 = Color3.fromRGB(255,235,194)
    b.BackgroundColor3 = Color3.fromRGB(19,42,52)
    b.Text = label
    b.Parent = ui
    Instance.new("UICorner",b).CornerRadius = UDim.new(0,6)
    b.Activated:Connect(function() selectView(code) end)
    return b
end
local tour = button("B  Walk",-96,Enum.KeyCode.B)
local peaks = button("G  Sect",-96,Enum.KeyCode.G)
local ward = button("F  Array",96,Enum.KeyCode.F)
local walk = button("M  Court",0,Enum.KeyCode.M)
local weather = button("C  Clouds",0,Enum.KeyCode.C)
local high = button("H  Vista",96,Enum.KeyCode.H)
refresh = function()
    tour.Visible = not view and player.Character ~= nil and player.Character:GetAttribute("InCourt") == true
    tour.Text = if walking then "B  Stop" else "B  Walk"
    peaks.Visible = not tour.Visible
    ward.Visible = view == Enum.KeyCode.G
    weather.Visible = ward.Visible
    walk.Visible = not ward.Visible
    high.Visible = not ward.Visible
    high.Text = if view == Enum.KeyCode.H then "H  Return" else "H  Vista"
    walk.Text = if player.Character and player.Character:GetAttribute("InCourt") then "M  Return" else "M  Court"
    peaks.Text = if ward.Visible then "G  Return" else "G  Sect"
    ward.Text = if formation.Parent == court then "F  Hide array" else "F  Show array"
end
local function bind(avatar)
    avatar:GetAttributeChangedSignal("InCourt"):Connect(refresh)
    refresh()
end
player.CharacterAdded:Connect(bind)
if player.Character then bind(player.Character) else refresh() end
input.InputBegan:Connect(function(key, handled)
    if not handled then selectView(key.KeyCode) end
end)
player.CharacterRemoving:Connect(function() stopWalk() restore() end)
