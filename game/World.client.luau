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

-- Two shared, server-scheduled duties; local models only visualize their current legs.
local detail = Instance.new("Folder")
detail.Name = "CourtResidents"
detail.Parent = workspace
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
