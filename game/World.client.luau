-- The game begins on the mountain; the catalogue and inspection cameras live in the lab.
local player = game.Players.LocalPlayer
local storage = game:GetService("ReplicatedStorage")
local run = game:GetService("RunService")
local json = game:GetService("HttpService")
local residents = require(script.Parent:WaitForChild("Residents"))
local court = workspace:WaitForChild("PeakCourt"):WaitForChild("High court"):WaitForChild("Court")
local home = court.Position + Vector3.new(0,6,0)

local gui = Instance.new("ScreenGui")
gui.Name = "CultivationJournal"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
local journal = Instance.new("TextLabel")
journal.AnchorPoint = Vector2.new(.5,0)
journal.Position = UDim2.new(.5,0,0,12)
journal.Size = UDim2.new(.78,0,0,60)
journal.BackgroundColor3 = Color3.fromRGB(20,37,45)
journal.BackgroundTransparency = .12
journal.TextColor3 = Color3.fromRGB(246,233,208)
journal.Font = Enum.Font.GothamMedium
journal.TextSize = 16
journal.TextWrapped = true
journal.Parent = gui
local function refresh()
    local personal = player:GetAttribute("SectJournal") or "High court — take a job in the west hall. Hold Q at the desk. Session only."
    journal.Text = personal .. "\n" .. (court:GetAttribute("Apothecary") or "")
end
court:GetAttributeChangedSignal("Apothecary"):Connect(refresh)
player:GetAttributeChangedSignal("SectJournal"):Connect(refresh)
refresh()

-- Keep the stalk on the bridge when another traveller takes the flower.
-- The replicated station supplies the location and the server owns the harvest.
local field = court:WaitForChild("DutyField")
local plant = Instance.new("Model")
plant.Name = "Cloudwort"
local base = CFrame.new(field.WorldPosition + Vector3.new(0,-3,3))
local petals = {}
local function leaf(cf, size, color, bloom)
    local part = Instance.new("Part")
    part.Shape = Enum.PartType.Ball
    part.Size, part.CFrame, part.Color = size, cf, color
    part.Material = if bloom then Enum.Material.Neon else Enum.Material.SmoothPlastic
    part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
    part.Parent = plant
    if bloom then table.insert(petals, part) end
end
for i=1,7 do
    local turn = base * CFrame.Angles(0,i*math.pi*2/7,0)
    leaf(turn*CFrame.new(0,.62,1)*CFrame.Angles(-.52,0,0),
        Vector3.new(.68,.19,2.8),Color3.fromRGB(51,142,115))
    leaf(turn*CFrame.new(0,2.15,.63)*CFrame.Angles(-.65,0,0),
        Vector3.new(.65,.24,1.85),Color3.fromRGB(140,240,228),true)
end
leaf(base*CFrame.new(0,.9,0),Vector3.new(.28,2.1,.28),Color3.fromRGB(70,151,118))
leaf(base*CFrame.new(0,2.3,0),Vector3.new(.82,1.35,.82),Color3.fromRGB(255,191,78),true)
plant.Parent = workspace

local function available()
    return (court:GetAttribute("CloudwortReturns") or 0) - workspace:GetServerTimeNow()
end
local function showAction(prompt)
    if not prompt:IsA("ProximityPrompt") then return end
    local action = prompt.Parent.Name:match("^Duty(%a+)$")
    local duty = player:GetAttribute("SectDuty") or "Choose"
    if action=="Hunt" or action=="Gather" then
        prompt.Enabled = duty=="Choose"
    elseif action=="Report" then
        prompt.Enabled = duty=="Report"
    elseif action=="Practice" then
        prompt.Enabled = player:GetAttribute("HasHerb")==true
    elseif action=="Field" then
        prompt.Enabled = duty=="Hunt" or duty=="Gather"
        prompt.ActionText = if duty=="Hunt" then "Hunt (trial)"
            elseif available()>0 then "Check regrowth" else "Pick cloudwort"
    end
end
local function prompts()
    for _, anchor in court:GetChildren() do
        if anchor:IsA("Attachment") then
            local prompt = anchor:FindFirstChildOfClass("ProximityPrompt")
            if prompt then showAction(prompt) end
        end
    end
end
local function bloom()
    local delaySeconds = available()
    for _, petal in petals do petal.Transparency = if delaySeconds>0 then 1 else 0 end
    prompts()
    if delaySeconds>0 then task.delay(delaySeconds+.05,bloom) end
end
court.DescendantAdded:Connect(showAction)
player:GetAttributeChangedSignal("SectDuty"):Connect(prompts)
player:GetAttributeChangedSignal("HasHerb"):Connect(prompts)
court:GetAttributeChangedSignal("CloudwortReturns"):Connect(bloom)
bloom()

-- Two shared, server-scheduled duties; local models only visualize their current legs.
local detail = Instance.new("Folder")
detail.Name = "CourtResidents"
detail.Parent = workspace
detail.DescendantAdded:Connect(function(item)
    if item:IsA("ProximityPrompt") and item.Name=="ResidentGreeting" then
        item.UIOffset = Vector2.new(0,-80)
    end
end)
local actors = {}
for slot = 1,2 do
    local start = home + Vector3.new(-187-93*(slot-1),0,303)
    local zones = {residents.box(start,14,29),residents.box(start+Vector3.new(0,0,-48),14,20),
        residents.box(start+Vector3.new(0,0,-90),14,20)}
    residents.add(actors,detail,"Disciple",slot,32,zones)
    local actor = actors[#actors]
    local key = "Duty"..slot
    local function follow()
        local data = court:GetAttribute(key)
        if data then residents.assign(actor,json:JSONDecode(data),home) end
    end
    court:GetAttributeChangedSignal(key):Connect(follow)
    follow()
end
run.RenderStepped:Connect(function()
    local camera = workspace.CurrentCamera
    if camera then residents.step(actors,camera.CFrame,workspace:GetServerTimeNow()) end
end)

require(storage:WaitForChild("Flow")).start(function()
    local wardrobe = player.PlayerGui:FindFirstChild("DiscipleRecord")
    local sheet = wardrobe and wardrobe:FindFirstChild("Sheet")
    return sheet and sheet.Visible
end)
