local player = game.Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "Lantern"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
local panel = Instance.new("Frame")
panel.Size = UDim2.new(0.94, 0, 0, 78)
-- Keep the objective and contrast switch out from under chat and the player list.
-- A short landscape view needs the gap above the action bar for world prompts.
local function fitObjective()
    local size = gui.AbsoluteSize
    local dock = size.X < 1300 and size.Y >= 600
    panel.AnchorPoint = Vector2.new(0.5, dock and 1 or 0)
    panel.Position = dock and UDim2.new(0.5, 0, 1, -116) or UDim2.new(0.5, 0, 0, 8)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitObjective)
fitObjective()
panel.BackgroundTransparency = 0.08
panel.BorderSizePixel = 0
panel.Parent = gui
Instance.new("UISizeConstraint", panel).MaxSize = Vector2.new(470, 90)
Instance.new("UICorner",panel).CornerRadius = UDim.new(0, 8)
local stroke = Instance.new("UIStroke",panel)
stroke.Color = Color3.fromRGB(183,143,79)
local function label(class, x, y, w, h, font, size)
    local text = Instance.new(class)
    text.BackgroundTransparency = 1
    text.Position = UDim2.fromOffset(x,y)
    text.Size = UDim2.new(w, w == 1 and -72 or 52, 0, h)
    text.TextWrapped = true
    text.TextXAlignment = Enum.TextXAlignment.Left
    text.Font, text.TextSize = font, size
    text.Parent = panel
    return text
end
local title = label("TextLabel",16,6,1,24,Enum.Font.Garamond,23)
local note = label("TextLabel",16,30,1,43,Enum.Font.Gotham,14)
local mode = label("TextButton",0,12,0,52,Enum.Font.GothamBold,12)
mode.AnchorPoint = Vector2.new(1,0)
mode.Position = UDim2.new(1,-6,0,12)
mode.TextXAlignment = Enum.TextXAlignment.Center
local dark = true
local function paint()
    local ink, paper = Color3.fromRGB(30,26,28), Color3.fromRGB(247,234,207)
    panel.BackgroundColor3 = dark and ink or paper
    note.TextColor3 = dark and paper or ink
    title.TextColor3 = dark and Color3.fromRGB(250,199,112) or Color3.fromRGB(132,43,35)
    mode.TextColor3 = title.TextColor3
    player:SetAttribute("InkMode",dark)
    mode.Text = dark and "Light" or "Dark"
end
paint()
mode.Activated:Connect(function() dark = not dark paint() end)
title.Text, note.Text = "Jinglianshan", "Waiting for the river…"
local function start()
    local trial = require(game.ReplicatedStorage:WaitForChild("Trial", 12))
    local stations = workspace:WaitForChild("Stations",12)
    local lines = {
        shore={"The river", "Take a flame from the lantern."},
        fork={"One flame", "Left · Carry the flame. Right · Burn it to fly to the bell."},
        pines={"The ridge  ·  0 / 2", "Follow the left path to the pine lantern."},
        falls={"The ridge  ·  1 / 2", "Cross the red bridge. Light the lantern by the falls."},
        together={"The ridge  ·  2 / 2", "Climb to the bell. Something follows your light."},
        alone={"The wind", "Ring the summit bell."},
        ash={"A single note", "The echo fades. The path below stays dark."},
        bloom={"An answering light", "Two lights return your call. The ridge fills with fireflies."},
    }
    local rim = assert(assert(workspace:WaitForChild("Shrines",12), "Shrines"):WaitForChild("BellRim",12), "BellRim")
    local prompts = {}
    for name in trial.prompts do
        local part = assert(stations:WaitForChild(name,12),name)
        local prompt = assert(part:WaitForChild("ProximityPrompt",12),name)
        local marker = Instance.new("Highlight")
        marker.Adornee = name == "Bell" and rim or part
        marker.FillTransparency = 0.62
        marker.FillColor, marker.OutlineColor = Color3.fromRGB(255,163,52), Color3.fromRGB(255,228,151)
        marker.Parent = part
        prompts[name] = {prompt, marker}
    end
    -- These are client-owned. A fast traveller never lights someone else's trail.
    local lamps = {stations.Pines, stations.Falls}
    local lights = {}
    for i, lamp in lamps do
        local light = Instance.new("PointLight")
        light.Enabled = false
        light.Color = Color3.fromRGB(255, 171, 78)
        light.Range, light.Brightness = 18, 3
        light.Parent = lamp
        lights[i] = light
    end
    local sparks = {}
    for i=1,16 do
        local spark = Instance.new("Part")
        spark.Shape = Enum.PartType.Ball
        spark.Size = Vector3.one * (i==1 and 0.72 or 0.35)
        spark.Material = Enum.Material.Neon
        spark.Color = i%2==0 and Color3.fromRGB(255,115,77) or Color3.fromRGB(255,218,137)
        spark.Anchored, spark.CanCollide, spark.CanTouch, spark.CanQuery = true,false,false,false
        spark.Transparency = 1
        spark.Parent = workspace
        sparks[i] = spark
    end
    local state
    local function show()
        state = player:GetAttribute("Trial") or "shore"
        title.Text, note.Text = table.unpack(lines[state])
        for name, pair in prompts do
            local active = trial.accepts(state,name) ~= nil
            pair[1].Enabled, pair[2].Enabled = active, active
        end
        for i, lamp in lamps do
            local lit = i <= trial.lightCount(state)
            lights[i].Enabled = lit
            lamp.Color = lit and Color3.fromRGB(255, 209, 117) or Color3.fromRGB(72, 52, 49)
            lamp.Material = lit and Enum.Material.Neon or Enum.Material.Wood
        end
        for _, spark in sparks do spark.Transparency = 1 end
    end
    player:GetAttributeChangedSignal("Trial"):Connect(show)
    show()
    game:GetService("RunService").RenderStepped:Connect(function(dt)
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        local t = os.clock()
        if state=="bloom" then
            for i,spark in sparks do
                local angle = i*math.pi/8+t*0.55
                spark.Position = stations.Bell.Position + Vector3.new(math.cos(angle)*5, math.sin(t*1.5+i)+1, math.sin(angle)*5)
                spark.Transparency = 0
            end
        elseif root and state~="shore" and state~="ash" and state~="alone" then
            sparks[1].Position = root.Position + Vector3.new(2*math.cos(t),2+0.35*math.sin(t*3),2*math.sin(t))
            sparks[1].Transparency = 0
            -- A light for every person guided home. A damped trail lags behind a turn.
            for i=1,trial.lightCount(state) do
                local spark = sparks[i+1]
                local target = root.CFrame:PointToWorldSpace(Vector3.new(
                    (i==1 and -1 or 1)*1.6, 1.4+math.sin(t*3+i)*0.45, 2+i))
                local snap = spark.Transparency == 1 or (spark.Position-target).Magnitude > 24
                spark.Position = snap and target or spark.Position:Lerp(target, 1-math.exp(-7*dt))
                spark.Transparency = 0
            end
        end
    end)
end
local ok, reason = pcall(start)
if not ok then
    title.Text, note.Text = "ERROR  ·  Wayfinder", "Trial unavailable. Reopen the place and check Studio Output."
    warn("Wayfinder startup failed", reason)
end
