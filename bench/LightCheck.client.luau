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
local saved
local function restore()
    if not saved then return end
    local camera = workspace.CurrentCamera
    camera.CFrame, camera.Focus = saved.frame, saved.focus
    camera.FieldOfView, camera.CameraType = saved.fov, saved.mode
    saved = nil
end

input.InputBegan:Connect(function(key, handled)
    if handled then return end
    if key.KeyCode == Enum.KeyCode.C then
        clouds.Enabled = not clouds.Enabled
        for _, layer in backdrop:GetChildren() do
            if layer.Name:match("^Vapor") then
                layer.LocalTransparencyModifier = if clouds.Enabled then 0 else 1
            end
        end
    elseif key.KeyCode == Enum.KeyCode.V then
        if saved then restore() return end
        local camera = workspace.CurrentCamera
        if camera.CameraType ~= Enum.CameraType.Custom then return end
        saved = {frame=camera.CFrame, focus=camera.Focus, fov=camera.FieldOfView, mode=camera.CameraType}
        camera.CameraType = Enum.CameraType.Scriptable
        camera.FieldOfView = 55
        camera.Focus = CFrame.new(0,30,30)
        camera.CFrame = CFrame.lookAt(Vector3.new(0,17,118),camera.Focus.Position)
    end
end)
game.Players.LocalPlayer.CharacterRemoving:Connect(restore)
