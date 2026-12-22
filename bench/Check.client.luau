local rack = workspace:WaitForChild("Exhibits")
local bridge = workspace:WaitForChild("BridgeLab")
local Lantern = require(game.ReplicatedStorage:WaitForChild("Lantern"))
local left = rack:WaitForChild("LanternLit")
local right = rack:WaitForChild("LanternUnlit")
local function check(model, on)
    local part = model.Paper
    assert(part.Glow.Enabled == on)
    assert(part.Material == (if on then Enum.Material.Neon else Enum.Material.Fabric))
end
local courtyard = "TeaCounter HerbRack RiceChest CeramicStand ScrollDesk BookShelf BellFrame DrumStand StoneSeat IncenseTable LotusBasin ScreenWall BambooGrove RockGarden BannerPole PathBeacon DyeVat SilkLoom ThreadTree ClothPress PaperDryer BrushPot SealBench PrintRack FruitCart SteamTower SpiceBins NoodleBar WellHouse WaterTrough RainChain FishDryer Waystone TrailSign PackFrame TravelChest TeaFlask RainCape MapBoard RestBench ShrineRoof OfferingTray VotiveWall BronzeUrn PrayerTree StonePagoda TempleGong RibbonPillar LatticeWall MoonWindow CourtyardDoor CornerPost TileFence RainAwning HouseFront WatchTower RicePaddy TeaBush PersimmonTree Trellis GrainMill StrawStack SeedCart WindBell"
local names = string.split(courtyard, " ")
local groups = {"Market","Garden","Craft","River","Road","Shrine","Village","Farm"}
local function run()
    assert(#names == #groups*8, "Gallery groups")
    for _,key in names do
        local prop = assert(rack:WaitForChild(key,5),key)
        assert(prop.PrimaryPart == prop.Origin and prop.Core.CanCollide,key)
        for _,detail in prop:GetChildren() do
            assert(detail.Anchored and detail.CanCollide == detail.CanQuery and not detail.CanTouch and (detail~=prop.Origin or not detail.CanCollide),key.." / "..detail.Name)
        end
        local copy = prop:Clone()
        local target = prop:GetPivot() * CFrame.Angles(0,math.pi/2,0)
        copy:PivotTo(target)
        local ok = copy:GetPivot():FuzzyEq(target) and copy.PrimaryPart == copy.Origin
        copy:Destroy()
        assert(ok,key.." pivot")
    end
    -- Toggle detached copies so a failed check cannot change the exhibit.
    local left,right = left:Clone(),right:Clone()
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
    local a,b = rack:WaitForChild("BridgeSpan"),rack:WaitForChild("BridgeEnd")
    assert((a:GetPivot() * CFrame.new(0,0,-12)):FuzzyEq(b:GetPivot()))
    for _,m in {left,right,a,b,rack.MountainGate,rack.Pine,rack.Maple} do
        assert(m.PrimaryPart == m.Origin)
    end
    left:Destroy()
    right:Destroy()
end
local pass,reason = pcall(run)
local gui = Instance.new("ScreenGui")
gui.ResetOnSpawn = false
do
    gui.Enabled = false
    gui.DisplayOrder = 8
    local visitor = game.Players.LocalPlayer
    local connection, browsing
    local function observe(character)
        if connection then connection:Disconnect() browsing:Disconnect() end
        local function update()
            gui.Enabled = character:GetAttribute("BridgeChecks")==true and not visitor:GetAttribute("BrowsingGallery")
        end
        browsing = visitor:GetAttributeChangedSignal("BrowsingGallery"):Connect(update)
        connection = character:GetAttributeChangedSignal("BridgeChecks"):Connect(update)
        update()
    end
    visitor.CharacterAdded:Connect(observe)
    visitor.CharacterRemoving:Connect(function() gui.Enabled=false end)
    if visitor.Character then observe(visitor.Character) end
end
gui.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
local label = Instance.new("TextLabel")
label.AnchorPoint = Vector2.new(.5,1)
label.Position = UDim2.new(.5,0,1,-88)
label.Size = UDim2.new(.85,0,0,58)
label.BackgroundColor3 = Color3.fromHex(if pass then "164c48" else "882c29")
label.TextColor3 = Color3.fromHex("fff0cf")
label.TextSize = 16
label.Font = Enum.Font.GothamMedium
label.TextWrapped = true
label.Text = if pass then "PASS   /   "..#names.." props and alignment   /   Walk untested" else "FAIL   /   "..tostring(reason)
label.Parent = gui
if not pass then return end

-- Opt in only. Move the real local avatar without teleporting or changing the map.
local player = game.Players.LocalPlayer
local heartbeat = game:GetService("RunService").Heartbeat
local button = Instance.new("TextButton")
button.AnchorPoint = Vector2.new(.5,1)
button.Position = UDim2.new(.5,0,1,-154)
button.Size = UDim2.fromOffset(224,44)
button.BackgroundColor3 = Color3.fromHex("ffce73")
button.TextColor3 = Color3.fromHex("32251b")
button.Font = Enum.Font.GothamBold
button.TextSize = 15
button.Text = "Walk bridge and return"
Instance.new("UICorner",button)
button.Parent = gui

local function cross(character, humanoid, root)
    local near,far = workspace.NorthWalk,bridge.Court1
    local first,last = rack.BridgeSpan.Deck,rack.BridgeEnd.Deck
    local params = RaycastParams.new()
    params.FilterDescendantsInstances = {character}
    params.CollisionGroup = root.CollisionGroup
    params.RespectCanCollide = true
    local function floor()
        local hit = workspace:Raycast(root.Position,Vector3.new(0,-10,0),params)
        return hit and hit.Instance
    end
    local spawnPoint = Vector3.new(-162,.2,-5)
    local delta = root.Position-spawnPoint
    if Vector2.new(delta.X,delta.Z).Magnitude > 7 or math.abs(delta.Y) > 12 then
        return false,"Return to Bridge checks and retry"
    end
    -- Use the server reservation even if a peer reset or rejoined.
    -- Capture the lane once so a disconnect cannot change the return path.
    local players = game.Players:GetPlayers()
    local offset = Vector3.zero
    if #players == 2 then
        local lane = character:GetAttribute("BenchLane")
        if not lane then return false,"Wait for arrival and retry" end
        offset = Vector3.new(lane,0,0)
    elseif #players > 2 then
        return false,"Use one or two players for this check"
    end
    local start = spawnPoint+offset
    if #players == 2 then
        label.Text = "Moving to your lane"
        humanoid:MoveTo(start)
        local elapsed = 0
        while elapsed < 4 do
            elapsed += heartbeat:Wait()
            if not gui.Enabled then return false,"Visit bridge checks again" end
            if character ~= player.Character or humanoid.Health <= 0 then
                return false,"Respawn and retry"
            end
            local distance = root.Position-start
            if Vector2.new(distance.X,distance.Z).Magnitude <= 1.5 and floor() == near
                and humanoid:GetState() == Enum.HumanoidStateType.Running
                and math.abs(root.AssemblyLinearVelocity.Y) < 1
                and root.Position.Y < near.Position.Y + near.Size.Y/2 + 5 then break end
        end
        if elapsed >= 4 then return false,"Clear the bridge entrance and retry" end
    end
    if floor() ~= near then return false,"Stand on the starting court and retry" end
    local function leg(title, surfaces, target)
        local index = 1
        local elapsed = 0
        humanoid:MoveTo(target)
        while elapsed < 7 do
            elapsed += heartbeat:Wait()
            if not gui.Enabled then return false,"Visit bridge checks again" end
            if character ~= player.Character or humanoid.Health <= 0 then
                return false,"Respawn and retry"
            end
            if humanoid.FloorMaterial == Enum.Material.Air then
                return false,string.format("%s / lost footing on surface %d (%.1f, %.1f, %.1f)",title,index,root.Position.X,root.Position.Y,root.Position.Z)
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
    local reached,message = leg("Outbound",{near,first,last,far},far.Position+offset)
    if not reached then return false,message end
    return leg("Return",{far,last,first,near},start)
end

-- Preview one disposable clone per player. Leave the character and world camera alone.
local busy = false
local browse = button:Clone()
browse.Text = "Inspect "..#names.." props"
browse.BackgroundColor3 = Color3.fromHex("b1e2cf")
browse.Position = UDim2.new(.5,0,1,-206)
browse.Parent = gui

local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(.5,.5)
panel.Position = UDim2.fromScale(.5,.5)
panel.Size = UDim2.new(.94,0,1,-16)
panel.BackgroundColor3 = Color3.fromHex("152939")
panel.Visible = false
Instance.new("UICorner",panel)
panel.Parent = gui
local title = label:Clone()
-- Keep labels and touch targets together below the preview, clear of top overlays.
title.Size = UDim2.new(1,0,0,48)
title.BackgroundTransparency = 1
title.Parent = panel

local view = Instance.new("ViewportFrame")
view.Position = UDim2.fromOffset(0,4)
view.BackgroundColor3 = Color3.fromHex("334659")
view.Ambient = Color3.fromRGB(164,158,159)
view.LightColor = Color3.fromRGB(255,231,192)
view.LightDirection = Vector3.new(-1,-1,-1)
view.Parent = panel
local camera = Instance.new("Camera")
camera.FieldOfView = 36
camera.Parent = view
view.CurrentCamera = camera
local index,angle = 1,math.rad(23)
local preview
local frame
local inspect,clearView = require(game.ReplicatedStorage:WaitForChild("PreviewCamera"))(view,panel,function()
    angle = math.rad(23)
    frame()
end)
frame = function()
    if not preview then return end
    local bounds,size = preview:GetBoundingBox()
    local pixels = view.AbsoluteSize
    local ratio = math.clamp(pixels.X/math.max(1,pixels.Y),.1,1)
    local distance = size.Magnitude*.53 / math.sin(math.rad(camera.FieldOfView/2)*ratio)
    local direction = Vector3.new(math.sin(angle),.38,math.cos(angle)).Unit
    inspect(bounds.Position,direction*distance)
end
view:GetPropertyChangedSignal("AbsoluteSize"):Connect(frame)

-- One preview and eight reusable name buttons. Keep walking controls in place.
local inspectText = browse.Text
browse.TextWrapped = true
local choices, tabs = {}, {}
local function show(step)
    local target = (index-1+step)%#names+1
    local source = rack:FindFirstChild(names[target])
    if not source or not source:IsA("Model") or not source.Archivable then
        local message = names[target].." unavailable. Restore it and retry."
        if panel.Visible then title.Text = message else browse.Text = message end
        return
    end
    if preview then preview:Destroy() end
    index = target
    preview = source:Clone()
    preview:PivotTo(CFrame.identity)
    preview.Parent = view
    angle = math.rad(23)
    clearView()
    local group = math.ceil(index/8)
    title.Text = string.format("%02d / %d    %s    ·    %s",index,#names,names[index],groups[group])
    for slot,tab in tabs do
        tab.BackgroundColor3 = Color3.fromHex(if slot == group then "ffce73" else "d9c9b3")
    end
    for slot,choice in choices do
        local item = (group-1)*8+slot
        choice.Text = string.gsub(names[item],"(%l)(%u)","%1 %2")
        choice.BackgroundColor3 = Color3.fromHex(if item == index then "b1e2cf" else "29435a")
        choice.TextColor3 = Color3.fromHex(if item == index then "152939" else "fff0cf")
    end
    browse.Text = inspectText
    panel.Visible = true
    button.Visible = false
    browse.Visible = false
    label.Visible = false
    frame()
end

for slot = 1,8 do
    local choice = button:Clone()
    choice.Name = "Choice"..slot
    choice.TextWrapped = true
    choice.TextScaled = true
    local limit = Instance.new("UITextSizeConstraint",choice)
    limit.MaxTextSize = 15
    choice.Visible = true
    choice.Parent = panel
    choices[slot] = choice
    choice.Activated:Connect(function()
        show(slot-1-(index-1)%8)
    end)
end

for slot,group in groups do
    local tab = button:Clone()
    tabs[slot] = tab
    tab.Text = group
    tab.TextSize = 14
    tab.TextScaled = true
    local limit = Instance.new("UITextSizeConstraint",tab)
    limit.MaxTextSize = 14
    tab.Visible = true
    tab.Parent = panel
    tab.Activated:Connect(function()
        show((slot-1)*8+1-index)
    end)
end

local controls = {}
local function control(slot, text, callback)
    local action = button:Clone()
    action.Text = text
    controls[slot] = action
    action.TextSize = 14
    if slot ~= 3 then action.BackgroundColor3 = Color3.fromHex("b1e2cf") end
    action.Parent = panel
    action.Activated:Connect(callback)
end
control(1,"Prev",function() show(-1) end)
control(2,"Turn",function()
    angle += math.pi/4
    frame()
end)
control(3,"Next",function() show(1) end)
control(4,"Back",function()
    panel.Visible = false
    if preview then preview:Destroy() end
    preview = nil
    button.Visible = true
    browse.Visible = true
    label.Visible = true
end)
-- Put controls beside the model on short screens. Wrap tabs below 48 px per group.
title.TextScaled = true
local titleLimit = Instance.new("UITextSizeConstraint",title)
titleLimit.MaxTextSize = 16
local function layoutChoices()
    local size = panel.AbsoluteSize
    local wide = size.X >= 600 and size.Y < 420
    local split = size.X >= 420 and size.Y < (if wide then 304 else 352)
    local rail = if split then math.clamp(size.X-120,300,384) else 0
    local columns = if wide and not split then 8 else 4
    local twoRows = (if split then rail else size.X) < 384
    local extra = if twoRows then 48 else 0
    local bottom = (if columns == 8 then 152 else 200) + extra
    -- Five rows at 44 px with 2 px gutters leave room for a one-line caption.
    local tight = twoRows and not split and size.Y < 400
    local caption = if tight then 228 elseif split then 0 else bottom
    local line = if tight then 20 else 48
    title.Position = UDim2.new(.5,-rail/2,1,-caption)
    title.Size = UDim2.new(1,-rail,0,line)
    view.Size = UDim2.new(1,-rail,1,-caption-line-4)
    local function place(items, count, offset, gap)
        for slot,item in items do
            local x = ((slot-1)%count+.5)/count
            local y = -offset+48*math.floor((slot-1)/count)
            if tight then y = (y+8)/48*46 end
            if split and twoRows then y += 4 end
            if split then
                item.Position = UDim2.new(1,(x-1)*rail,1,y)
                item.Size = UDim2.new(0,rail/count-gap,0,44)
            else
                item.Position = UDim2.new(x,0,1,y)
                item.Size = UDim2.new(1/count,-gap,0,44)
            end
        end
    end
    place(choices,columns,bottom-48,6)
    place(tabs,if twoRows then 4 else #groups,56+extra,4)
    place(controls,4,8,8)
end
panel:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutChoices)
layoutChoices()

browse.Activated:Connect(function()
    if not busy then show(0) end
end)
button.Activated:Connect(function()
    if busy or panel.Visible then return end
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root or humanoid.FloorMaterial == Enum.Material.Air then
        label.Text = "Wait for the avatar to land, then retry"
        return
    end
    busy = true
    browse.Visible = false
    button.Visible = false
    label.BackgroundColor3 = Color3.fromHex("233349")
    local ok,complete,message = pcall(cross,character,humanoid,root)
    if humanoid.Parent then humanoid:Move(Vector3.zero) end
    local success = ok and complete
    label.BackgroundColor3 = Color3.fromHex(if success then "164c48" else "882c29")
    label.Text = if success then "PASS   /   Walked both decks out and back"
        else "FAIL   /   "..tostring(if ok then message else complete)
    button.Text = if success then "Walk again" else "Retry from bridge"
    button.Visible = true
    busy = false
    browse.Visible = true
end)
