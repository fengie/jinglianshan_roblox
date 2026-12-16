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
