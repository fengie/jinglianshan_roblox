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
if not pass then return end

-- Opt in only. Move the real local avatar without teleporting or changing the map.
local player = game.Players.LocalPlayer
local heartbeat = game:GetService("RunService").Heartbeat
local button = Instance.new("TextButton")
button.AnchorPoint = Vector2.new(.5,1)
button.Position = UDim2.new(.5,0,1,-90)
button.Size = UDim2.fromOffset(224,44)
button.BackgroundColor3 = Color3.fromHex("ffce73")
button.TextColor3 = Color3.fromHex("32251b")
button.Font = Enum.Font.GothamBold
button.TextSize = 15
button.Text = "Walk bridge and return"
Instance.new("UICorner",button)
button.Parent = gui

local function cross(character, humanoid, root)
    local near,far = workspace.Court0,workspace.Court1
    local first,last = workspace.BridgeSpan.Deck,workspace.BridgeEnd.Deck
    local params = RaycastParams.new()
    params.FilterDescendantsInstances = {character}
    params.RespectCanCollide = true
    local function floor()
        local hit = workspace:Raycast(root.Position,Vector3.new(0,-10,0),params)
        return hit and hit.Instance
    end
    local start = workspace.Start.Position
    if floor() ~= near or (root.Position-start).Magnitude > 7 then
        return false,"Stand near spawn or restart with Shift+F5, then F5"
    end
    local function leg(title, surfaces, target)
        local index = 1
        local elapsed = 0
        humanoid:MoveTo(target)
        while elapsed < 7 do
            elapsed += heartbeat:Wait()
            if character ~= player.Character or humanoid.Health <= 0 then
                return false,"Respawn and retry"
            end
            if humanoid.FloorMaterial == Enum.Material.Air then
                return false,title.." / lost footing"
            end
            local part = floor()
            if index < #surfaces and part == surfaces[index+1] then
                index += 1
            elseif part ~= surfaces[index] then
                return false,title.." / left the walking route"
            end
            label.Text = title.."   /   "..index.." of 4 surfaces"
            local delta = root.Position-target
            if index == 4 and Vector2.new(delta.X,delta.Z).Magnitude <= 1.5 then
                return true
            end
        end
        return false,title.." / stalled on surface "..index
    end
    local reached,message = leg("Outbound",{near,first,last,far},far.Position)
    if not reached then return false,message end
    return leg("Return",{far,last,first,near},start)
end

local busy = false
button.Activated:Connect(function()
    if busy then return end
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root or humanoid.FloorMaterial == Enum.Material.Air then
        label.Text = "Wait for the avatar to land, then retry"
        return
    end
    busy = true
    button.Visible = false
    label.BackgroundColor3 = Color3.fromHex("233349")
    local ok,complete,message = pcall(cross,character,humanoid,root)
    if humanoid.Parent then humanoid:Move(Vector3.zero) end
    local success = ok and complete
    label.BackgroundColor3 = Color3.fromHex(if success then "164c48" else "882c29")
    label.Text = if success then "PASS   /   Walked both decks out and back"
        else "FAIL   /   "..tostring(if ok then message else complete)
    button.Text = if success then "Walk again" else "Retry from spawn"
    button.Visible = true
    busy = false
end)
