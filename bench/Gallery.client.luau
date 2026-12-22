-- One local turntable per visitor. Never reparent or rotate the exhibits.
local residents = require(script.Parent:WaitForChild("Residents"))
local core = game:GetService("StarterGui")
local heartbeat = game:GetService("RunService").Heartbeat
local player = game.Players.LocalPlayer
local storage = game:GetService("ReplicatedStorage")
local bindPreview = require(storage:WaitForChild("PreviewCamera"))
local visit = storage:WaitForChild("VisitCourt")
local prompts = game:GetService("ProximityPromptService")
local gui = player:WaitForChild("PlayerGui")
local views = gui:WaitForChild("WorkshopViews")
local props = workspace:WaitForChild("Exhibits")
local kit = workspace:WaitForChild("Kit")
local catalogue = storage:WaitForChild("Catalogue")
local ink = Color3.fromRGB(16,34,43)
local jade = Color3.fromRGB(37,72,78)
local gold = Color3.fromRGB(253,202,126)
local paper = Color3.fromRGB(255,242,213)

local screen = Instance.new("ScreenGui")
screen.Name = "KunlunGallery"
screen.ResetOnSpawn = false
screen.DisplayOrder = 3
screen.Parent = gui

local function box(class, parent, color, x,y,w,h)
    local obj = Instance.new(class)
    obj.BackgroundColor3 = color
    obj.BorderSizePixel = 0
    obj.Position = UDim2.fromOffset(x,y)
    obj.Size = UDim2.fromOffset(w,h)
    obj.Parent = parent
    Instance.new("UICorner",obj).CornerRadius = UDim.new(0,7)
    return obj
end
local function text(parent, label, size, x,y,w,h, button)
    local obj = box(if button then "TextButton" else "TextLabel", parent, jade, x,y,w,h)
    obj.Text, obj.Font, obj.TextSize = label, Enum.Font.GothamMedium, size
    obj.TextColor3, obj.TextWrapped = paper, true
    if not button then obj.BackgroundTransparency = 1 end
    return obj
end
local function accent(b, active)
    b.BackgroundColor3 = if active then gold else jade
    b.TextColor3 = if active then ink else paper
end
local function pretty(key)
    return (key:gsub("(%l)(%u)", "%1 %2"):gsub("(%a)(%d)", "%1 %2"))
end

local open = text(screen,"Browse kit",14,0,0,186,31,true)
open.AnchorPoint = Vector2.new(.5,1)
open.Position = UDim2.new(.5,-48,1,-42)
accent(open,true)
local panel = box("Frame",screen,ink,0,0,620,360)
panel.AnchorPoint = Vector2.new(.5,.5)
panel.Position = UDim2.fromScale(.5,.5)
panel.Visible = false
panel.Active = true
local search = box("TextBox",panel,jade,10,7,132,33)
search.Text,search.PlaceholderText = "","Find a piece"
search.TextColor3,search.PlaceholderColor3 = paper,paper
search.Font,search.TextSize = Enum.Font.GothamMedium,14
search.ClearTextOnFocus = false
local title = text(panel,"",19,153,5,352,36)
local close = text(panel,"Back",15,514,8,95,31,true)
local rail = box("ScrollingFrame",panel,ink,10,46,137,258)
rail.ScrollBarThickness = 4
rail.ScrollBarImageColor3 = gold
rail.ScrollingDirection = Enum.ScrollingDirection.Y
local home = text(panel,"To gate",15,10,312,132,36,true)
local preview = box("ViewportFrame",panel,Color3.fromRGB(66,96,103),155,46,453,175)
local camera = Instance.new("Camera")
camera.FieldOfView = 38
camera.Parent = preview
preview.CurrentCamera = camera
local method = text(panel,"",14,156,222,452,44)
local strip = box("ScrollingFrame",panel,ink,155,266,453,40)
strip.ScrollBarThickness = 3
strip.ScrollBarImageColor3 = gold
strip.ScrollingDirection = Enum.ScrollingDirection.X
local prev = text(panel,"Prev",15,155,312,88,36,true)
local nextItem = text(panel,"Next",15,249,312,88,36,true)
local turn = text(panel,"Turn 45°",15,343,312,106,36,true)
local go = text(panel,"Visit exhibit",15,455,312,153,36,true)
accent(go,true)

-- A narrow phone keeps readable controls by stacking the preview over the browser.
-- Opposing low keys reveal the two sides of a bevel at a fixed pose.
local light = text(panel,"",14,0,0,90,34,true)
local side = 0
local function illuminate()
    light.Text = if side==0 then "Soft light" elseif side==1 then "West light" else "East light"
    preview.LightDirection = if side==0 then Vector3.new(-.5,-1,-.7) else Vector3.new(side,-.25,-.18)
    preview.Ambient = if side==0 then Color3.fromRGB(171,176,188) else Color3.fromRGB(85,93,112)
end
preview.LightColor = Color3.fromRGB(255,235,204)
illuminate()
light.Activated:Connect(function()
    side = if side==0 then 1 elseif side==1 then -1 else 0
    illuminate()
end)
local sections, tabs, chips = {}, {}, {}
local selected, slot, angle, model, savedPrompts = 1,1,0,nil,true
local function resize()
    local size = screen.AbsoluteSize
    if size.X < 1 or size.Y < 1 then return end
    local portrait = size.X < 520 and size.Y > size.X
    local width,height = if portrait then 360 else 620, if portrait then 510 else 360
    panel.Size = UDim2.fromOffset(width,height)
    panel.UIScale.Scale = math.min(1.24,(size.X-8)/width,(size.Y-8)/height)
    local function layout(item,x,y,w,h)
        item.Position, item.Size = UDim2.fromOffset(x,y),UDim2.fromOffset(w,h)
    end
    if portrait then
        layout(title,6,4,184,40)
        title.TextSize = 15
        layout(light,194,6,88,34)
        layout(close,286,6,64,34)
        layout(preview,10,46,340,170)
        layout(method,10,217,340,50)
        layout(search,10,273,132,33)
        layout(rail,10,310,137,145)
        layout(strip,155,273,195,180)
        layout(home,10,462,71,38)
        layout(prev,85,462,55,38)
        layout(nextItem,144,462,55,38)
        layout(turn,203,462,65,38)
        layout(go,272,462,78,38)
    else
        layout(search,10,7,132,33)
        layout(title,153,4,277,40)
        title.TextSize = 18
        layout(light,434,6,94,34)
        layout(close,533,6,76,34)
        layout(preview,155,46,453,175)
        layout(method,156,222,452,44)
        layout(rail,10,46,137,258)
        layout(strip,155,266,453,40)
        layout(home,10,312,132,36)
        layout(prev,155,312,88,36)
        layout(nextItem,249,312,88,36)
        layout(turn,343,312,106,36)
        layout(go,455,312,153,36)
    end
    strip.ScrollingDirection = if portrait then Enum.ScrollingDirection.Y else Enum.ScrollingDirection.X
    local visible = if portrait then 5 else 3
    local pitch = (if portrait then 180 else 453)/visible
    for i,b in chips do
        local start = (i-1)*pitch
        if portrait then layout(b,0,start+1,188,pitch-3) else layout(b,start+2,0,pitch-4,34) end
    end
    local extent = #chips*pitch
    strip.CanvasSize = if portrait then UDim2.fromOffset(0,extent) else UDim2.fromOffset(extent,0)
    -- CanvasPosition takes screen pixels even inside a scaled panel.
    local first = math.clamp(slot-1-math.floor(visible/2),0,math.max(0,#chips-visible))
    local offset = math.round(first*pitch*panel.UIScale.Scale)
    strip.CanvasPosition = if portrait then Vector2.new(0,offset) else Vector2.new(offset,0)
end
Instance.new("UIScale",panel)
screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)

local neighbours = {}
local function cloneExhibit(item)
    if not item or not item:IsA("Model") or not item.PrimaryPart or not item.Archivable then return nil end
    local copy = item:Clone()
    if copy and not copy.PrimaryPart then
        copy:Destroy()
        return nil
    end
    return copy
end
local motion = {name="Motion",names={"OpenPalm","FrontKick"},notes={"Prev / Next freeze key poses. Turn to compare silhouettes."}}
-- Keep the little cloud outside the model so turning never fits the camera to the vapour.
local vent = text(preview,"Vent steam",14,6,6,100,34,true)
vent.Visible = false
local lidParts = {"Lid0","Lid1","Handle0","Handle1"}
local plumeHeight = 2.65
local ventHeight
local stopVent
vent.Activated:Connect(function()
    if stopVent then stopVent() return end
    if not vent.Visible or not model then return end
    local closed = {}
    for _,key in lidParts do closed[model[key]] = model[key].CFrame end
    local center = model.Lid0.Position
    local mist = {}
    for i=1,6 do
        local wisp = Instance.new("Part")
        wisp.Shape = Enum.PartType.Ball
        wisp.Color = Color3.fromRGB(255,240,207)
        wisp.Anchored,wisp.CanCollide,wisp.CanTouch,wisp.CanQuery = true,false,false,false
        wisp.Parent = preview
        mist[i] = wisp
    end
    local elapsed,connection = 0,nil
    stopVent = function()
        if connection then connection:Disconnect() end
        for part,cf in closed do part.CFrame = cf end
        for _,wisp in mist do wisp:Destroy() end
        vent.Text,stopVent = "Vent steam",nil
    end
    vent.Text = "Clear steam"
    local function breathe(t)
        -- A quick lift, a softer second knock, then the last curls escape.
        local rise = math.clamp(t/.16,0,1)
        local lift = .53*math.sin(math.pi*rise/2)*math.max(0,1-t/.94)
                   + .14*math.sin(math.pi*math.clamp((t-.45)/.35,0,1))
        local delta = Vector3.new(0,lift,0)
        for part,cf in closed do part.CFrame = cf+delta end
        for i,wisp in mist do
            local u = math.clamp((t-.05-.096*(i-1))/1.4,0,1)
            local a = i*2.4+.68*u
            local r = 1.58+1.4*u-.88*u*u
            local d = .18+.75*u
            wisp.Size = Vector3.new(d,d*(.48+1.45*u),d)
            wisp.Position = center+Vector3.new(r*math.cos(a)+u*u,plumeHeight*u*(.72*u+.28),r*math.sin(a))
            wisp.Transparency = 1-.58*math.sin(math.pi*u)^.65
        end
    end
    if game:GetService("GuiService").ReducedMotionEnabled then
        breathe(.66)
        return
    end
    breathe(0)
    connection = heartbeat:Connect(function(dt)
        elapsed += dt
        if elapsed>=1.96 then stopVent() else breathe(elapsed) end
    end)
end)
local draw,loop,time,sound
local audible = false
local function pause()
    if loop then loop:Disconnect() loop=nil end
    if sound then sound:Stop() end
    go.Text = "Play"
end
local function play()
    go.Text = "Pause"
    loop = heartbeat:Connect(function(dt)
        local before = time
        time = (time+dt)%2
        local contact = draw(time)
        if contact and before<contact and time>=contact and dt<.09 and audible and sound.IsLoaded then
            sound.TimePosition = .035
            sound:Play()
        end
    end)
end
local function clearPreview()
    if stopVent then stopVent() end
    vent.Visible = false
    pause()
    if sound then sound:Destroy() sound=nil end
    draw = nil
    if model then model:Destroy() model=nil end
    for _,item in neighbours do item:Destroy() end
    table.clear(neighbours)
end
local frame
local inspect,clearView = bindPreview(preview,panel,function()
    angle = 0
    frame()
end)
frame = function()
    if not model then return end
    if draw then
        local a = angle+.95
        inspect(Vector3.new(0,.25,0),Vector3.new(11*math.sin(a),.45,-11*math.cos(a)))
        return
    end
    if #neighbours == 2 then
        for i,piece in {neighbours[1],model,neighbours[2]} do
            piece:PivotTo(CFrame.new(39*(i-2),0,0)*CFrame.Angles(0,angle,0))
        end
        local center = Vector3.new(0,4,0)
        local ratio = preview.AbsoluteSize.Y / math.max(1,preview.AbsoluteSize.X)
        inspect(center,Vector3.new(0,1,.65).Unit*math.max(99,205*ratio+18))
        return
    end
    local cf, size = model:GetBoundingBox()
    local center = cf.Position
    if vent.Visible then
        -- Frame the entire motion envelope even before the first lift.
        -- The fixed floor and resting lid keep mid-vent turns from bobbing.
        local target = Vector3.new(0,ventHeight/2,0)
        local eye = Vector3.new(math.sin(angle),.27,math.cos(angle)).Unit
        inspect(target,eye*(ventHeight*1.86))
        return
    end
    local eye = Vector3.new(math.sin(angle),.58,math.cos(angle)).Unit
    inspect(center,eye*size.Magnitude*1.42)
end
preview:GetPropertyChangedSignal("AbsoluteSize"):Connect(frame)
local serial,pending=0,nil
local function choose(group, index)
    if pending then return end
    local row = sections[group]
    local name = row.names[index]
    local item = props:FindFirstChild(name) or kit:FindFirstChild(name)
    local copy,pose
    if row==motion then
        copy,pose = residents.study(index==2)
    else
        copy = cloneExhibit(item)
    end
    if not copy then
        go.Visible = model ~= nil
        if not model then title.Text = "No preview" end
        method.Text = pretty(name).." unavailable. "..(if model then "Previous selection kept." else "Try another piece.")
        return
    end
    go.Visible = true
    if not pose then copy:PivotTo(CFrame.identity) end
    copy.Parent = preview
    clearPreview()
    model = copy
    vent.Visible = name=="SteamTower"
    if vent.Visible then
        for _,key in lidParts do
            if not copy:FindFirstChild(key) then vent.Visible=false break end
        end
        if vent.Visible then ventHeight=copy.Lid0.Position.Y+plumeHeight+1 end
    end
    go.Text = if name=="BridgeSpan" or name=="BridgeEnd" then "Bridge checks" else "Visit exhibit"
    if pose then
        sound = Instance.new("Sound")
        sound.SoundId = "rbxasset://sounds/action_jump_land.mp3"
        sound.Volume = .45
        sound.Parent = screen
        draw,time = pose,0
        draw(time)
        play()
    elseif item:FindFirstChild("Kind") and item.Kind.Value == "Patch" then
        for _,offset in {-1,1} do
            local other = cloneExhibit(kit:FindFirstChild(row.names[(index-1+offset)%#row.names+1]))
            if other then
                other.Parent = preview
                table.insert(neighbours,other)
            end
        end
        if #neighbours < 2 then
            for _,other in neighbours do other:Destroy() end
            table.clear(neighbours)
        end
    end
    if selected ~= group or #chips == 0 then
        if selected ~= group then angle = 0 end
        for _,b in chips do b:Destroy() end
        table.clear(chips)
        for i,key in row.names do
            local b = text(strip,pretty(key),14,0,0,124,34,true)
            b.Activated:Connect(function() choose(group,i) end)
            chips[i] = b
        end
        if pose then
            local b = text(strip,"",14,0,0,124,34,true)
            local function label()
                b.Text = if audible then "Sound on" else "Sound off"
            end
            b.Activated:Connect(function()
                audible = not audible
                if not audible then sound:Stop() end
                label()
            end)
            label()
            chips[3] = b
        end
    end
    if selected ~= group or slot ~= index then clearView() end
    selected, slot = group,index
    frame()
    title.Text = pretty(name)..(if #neighbours == 2 then "   ·   centre" else "   ·   "..index.." / "..#row.names)
    method.Text = if name=="SteamTower" and not vent.Visible then "Steam unavailable. Turn to see the stacked baskets."
        else row.notes[index] or row.notes[1]
    for i,b in tabs do accent(b,i==group) end
    for i,b in chips do accent(b,i==slot) end
    resize()
end

local total = 0
for _,entry in catalogue:GetChildren() do
    local fields = entry.Value:split("|")
    local order = tonumber(table.remove(fields,1))
    local notes = table.remove(fields,1):split("~")
    sections[order] = {name=entry.Name,notes=notes,names=fields}
    total += #fields
end
table.insert(sections,2,motion)
for i,row in sections do
    local b = text(rail,row.name.."  ·  "..#row.names,14,0,(i-1)*37,130,33,true)
    b.Activated:Connect(function() choose(i,1) end)
    tabs[i] = b
end
rail.CanvasSize = UDim2.fromOffset(0,#sections*37)
-- Search the same catalogue as Browse. Only an explicit pick changes the model.
local matches = {}
local function filter()
    for _,b in matches do b:Destroy() end
    table.clear(matches)
    local raw = search.Text
    local query = raw:lower():gsub("%s","")
    for _,tab in tabs do tab.Visible = query=="" end
    if query~="" then
        local function result(label,group,index)
            local b = text(rail,label,14,0,#matches*37,130,33,true)
            table.insert(matches,b)
            b.Activated:Connect(function()
                if pending or not panel.Visible or search.Text~=raw then return end
                search.Text = ""
                if group then choose(group,index) end
            end)
        end
        for group,row in sections do
            for index,name in row.names do
                if name:lower():find(query,1,true) then result(pretty(name),group,index) end
            end
        end
        if #matches==0 then result("No match · Clear") end
    end
    rail.CanvasSize = UDim2.fromOffset(0,(if query=="" then #tabs else #matches)*37)
    rail.CanvasPosition = Vector2.new(0,0)
end
search:GetPropertyChangedSignal("Text"):Connect(filter)
open.Text = "Browse "..total.." pieces"
local function available()
    open.Visible = not panel.Visible and views:GetAttribute("AtGallery") == true
end
local chat,restore = Enum.CoreGuiType.Chat,false
local function leave()
    if not panel.Visible then return end
    pending=nil
    search:ReleaseFocus()
    search.Text=""
    panel.Visible = false
    views.Enabled = true
    if restore then core:SetCoreGuiEnabled(chat,true) end
    prompts.Enabled = savedPrompts
    player:SetAttribute("BrowsingGallery",nil)
    clearPreview()
    available()
end
views:GetAttributeChangedSignal("AtGallery"):Connect(available)
player.CharacterRemoving:Connect(leave)
open.Activated:Connect(function()
    if not open.Visible then return end
    restore = core:GetCoreGuiEnabled(chat)
    if restore then core:SetCoreGuiEnabled(chat,false) end
    savedPrompts = prompts.Enabled
    prompts.Enabled = false
    player:SetAttribute("BrowsingGallery",true)
    views.Enabled = false
    panel.Visible = true
    available()
    choose(selected,slot)
end)
local function step(delta)
    if not draw then
        choose(selected,(slot-1+delta)%#sections[selected].names+1)
        return
    end
    pause()
    local stops = {0,.55,.8,1.1,1.4}
    local best = 2
    for _,t in stops do
        local gap = ((t-time)*delta)%2
        if gap>.001 and gap<best then best=gap end
    end
    time = (time+delta*best)%2
    draw(time)
end
prev.Activated:Connect(function() step(-1) end)
nextItem.Activated:Connect(function() step(1) end)
turn.Activated:Connect(function() angle += math.pi/4 frame() end)
close.Activated:Connect(leave)
visit.OnClientEvent:Connect(function(id,result)
    if not pending or id~=pending then return end
    pending=nil
    if result==true then leave() else method.Text=result end
end)
local function request(key)
    if pending or not panel.Visible then return end
    serial+=1
    local id=serial
    pending=id
    method.Text="Travelling..."
    visit:FireServer(key,id,player.Character)
    task.delay(8,function()
        if pending~=id then return end
        pending=nil
        method.Text="Travel unconfirmed. Go back to check your location."
    end)
end
home.Activated:Connect(function() request("Home") end)
go.Activated:Connect(function()
    if not model then return end
    if draw then
        if loop then pause() else play() end
        return
    end
    local key = sections[selected].names[slot]
    request(if key=="BridgeSpan" or key=="BridgeEnd" then "BridgeLab" else key)
end)
available()

-- Build the entrance from catalogue copies. Keep a wide central passage and no new colliders.
local function sign(anchor, label, height, range)
    local tag = Instance.new("BillboardGui")
    tag.Size = UDim2.fromOffset(158,28)
    tag.StudsOffsetWorldSpace = Vector3.new(0,height,0)
    tag.MaxDistance = range
    tag.LightInfluence = 0
    tag.Parent = anchor
    local name = text(tag,label,13,0,0,158,28)
    name.BackgroundTransparency = .08
    name.BackgroundColor3 = ink
    name.TextColor3 = gold
end
for _,case in {
    {"TeaCounter",-13,76,"MARKET   /   Props"},
    {"StonePagoda",13,76,"SHRINE   /   Forms"},
    {"Maple",-20,67},
    {"Pine",20,67},
    {"BannerPole",-8,63,"BAYS   /   32 × 16"},
    {"BannerPole",8,63,"PATCHES   /   Seeded"},
} do
    local item = cloneExhibit(props:WaitForChild(case[1], 5))
    if not item then continue end
    item:PivotTo(CFrame.new(case[2],0,case[3]))
    -- Physical exhibits inherit the kit collision flags, including open details.
    item.Parent = workspace
    if case[4] then sign(item.PrimaryPart,case[4],item:GetExtentsSize().Y+1.5,54) end
end
for _,rack in {props,kit} do
    for _,item in rack:GetChildren() do
        if item:IsA("Model") and item.PrimaryPart then
            sign(item.PrimaryPart,pretty(item.Name),item:GetExtentsSize().Y+1,if rack==props then 22 else 38)
        end
    end
end
