-- Local fixture only. This is never included in the standalone models.
local Lantern = require(game.ReplicatedStorage:WaitForChild("Lantern"))
local left = workspace:WaitForChild("LanternLit")
local right = workspace:WaitForChild("LanternUnlit")
local function check(model, on)
    local part = model.Paper
    assert(part.Glow.Enabled == on)
    assert(part.Material == (if on then Enum.Material.Neon else Enum.Material.Fabric))
end
local function run()
    check(left,true)
    check(right,false)
    Lantern.setLit(left,false)
    check(left,false)
    check(right,false)
    Lantern.setLit(right,true)
    Lantern.setLit(right,true)
    check(left,false)
    check(right,true)
    Lantern.setLit(left,true)
    Lantern.setLit(right,false)
    check(left,true)
    check(right,false)
    local damaged = right:Clone()
    damaged.Paper.Glow:Destroy()
    assert(not pcall(Lantern.setLit,damaged,true))
    assert(damaged.Paper.Material == Enum.Material.Fabric)
    damaged:Destroy()
    local a,b = workspace:WaitForChild("BridgeSpan"),workspace:WaitForChild("BridgeEnd")
    assert((a:GetPivot() * CFrame.new(0,0,-12)):FuzzyEq(b:GetPivot()))
    for _,m in {left,right,a,b,workspace.MountainGate,workspace.Pine,workspace.Maple} do
        assert(m.PrimaryPart == m.Origin)
    end
end
local pass,reason = pcall(run)
local gui = Instance.new("ScreenGui")
gui.ResetOnSpawn = false
gui.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
local label = Instance.new("TextLabel")
label.AnchorPoint = Vector2.new(.5,1)
label.Position = UDim2.new(.5,0,1,-24)
label.Size = UDim2.new(.85,0,0,58)
label.BackgroundColor3 = Color3.fromHex(if pass then "164c48" else "882c29")
label.TextColor3 = Color3.fromHex("fff0cf")
label.TextSize = 16
label.Font = Enum.Font.GothamMedium
label.TextWrapped = true
label.Text = if pass then "PASS   /   Independent lights, reset, pivots and bridge join" else "FAIL   /   "..tostring(reason)
label.Parent = gui
