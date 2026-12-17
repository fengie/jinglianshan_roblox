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
local atLake = false
input.InputBegan:Connect(function(key, handled)
    if atLake or handled or key.KeyCode ~= Enum.KeyCode.L then return end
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
local routes = if workspace:FindFirstChild("PeakCourt") then storage:WaitForChild("Travel") else nil
local court = (if routes then workspace else storage):WaitForChild("PeakCourt")
local formation = court:WaitForChild("Formation")
local sea = court:WaitForChild("Sea")
local prompts = game:GetService("ProximityPromptService")
local saved
local view
local assembly = court:WaitForChild("Assembly")
local elevated = false
local refresh
local rippleConnection
local function stopRipples()
    if rippleConnection then rippleConnection:Disconnect() rippleConnection = nil end
end
local function restore()
    if not saved then return end
    if not routes then court.Parent = storage end
    formation.Parent = court
    assembly.Parent = court
    elevated = false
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
local walkGeneration = 0
local function stopWalk()
    if walking then
        walkGeneration += 1
        walking:Move(Vector3.zero)
        walking = nil
        refresh()
    end
end

-- A small, client-only procession. No server AI or avatar assets.
local tweens = game:GetService("TweenService")
local lake = workspace:WaitForChild("MirrorLake")
local effects
local motions = {}
local function clearActivity()
    stopRipples()
    for _,motion in motions do
        motion:Cancel()
        motion:Destroy()
    end
    table.clear(motions)
    if effects then effects:Destroy() effects = nil end
end
local dusk = false
local function inLake()
    return player.Character and player.Character:GetAttribute("AtLake") == true
end

local function procession(folder, side, lane, home)
    local z = -31 + lane*44
    local root
    local function robe(name, offset, size, tint)
        local piece = Instance.new("Part")
        piece.Name = name
        piece.Anchored = not root
        piece.CanCollide, piece.CanTouch, piece.CanQuery = false,false,false
        piece.Massless = true
        piece.Size = size
        piece.Color = Color3.fromHex(tint)
        piece.Material = if name == "Disciple" or name == "Sleeve" then Enum.Material.Fabric else Enum.Material.Wood
        piece.CFrame = (if home then CFrame.new(home) else CFrame.new(3072+side*68,260.5,z))*CFrame.new(offset)
        piece.Parent = folder
        if root then
            local joint = Instance.new("WeldConstraint")
            joint.Part0, joint.Part1 = root,piece
            joint.Parent = piece
        end
        return piece
    end
    root = robe("Disciple",Vector3.zero,Vector3.new(2,4.8,1.4),if lane==1 then "195666" else "fff0cf")
    robe("Sash",Vector3.new(0,.4,0),Vector3.new(2.2,.4,1.6),"cd8e37")
    robe("Head",Vector3.new(0,3,0),Vector3.new(1.4,1.4,1.4),"dbab80")
    robe("Hair",Vector3.new(0,3.7,0),Vector3.new(1.5,.7,1.5),"1f2234")
    robe("Bun",Vector3.new(0,4.3,0),Vector3.new(.7,.7,.7),"232332")
    for _,s in {-1,1} do
        robe("Sleeve",Vector3.new(s*1.3,1,0),Vector3.new(.8,2,1.5),"659ba1")
    end
    if home then return root end
    local motion = tweens:Create(root,TweenInfo.new(6+lane+side,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true,1),
        {CFrame=root.CFrame+Vector3.new(0,0,24)})
    table.insert(motions,motion)
    motion:Play()
end

local function veil(folder,x,y,z,width)
    local anchor = Instance.new("Part")
    anchor.Name = "Spray"
    anchor.Size = Vector3.new(width,1,4)
    anchor.Anchored, anchor.Transparency = true,1
    anchor.CanCollide, anchor.CanQuery, anchor.CanTouch = false,false,false
    anchor.Position = Vector3.new(3072+x,258+y,z)
    anchor.Parent = folder
    local fog = Instance.new("ParticleEmitter")
    fog.Texture = "rbxasset://textures/particles/smoke_main.dds"
    fog.Color = ColorSequence.new(Color3.fromRGB(220,244,255))
    fog.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0,1),
        NumberSequenceKeypoint.new(.35,.57),NumberSequenceKeypoint.new(1,1)})
    fog.Size = NumberSequence.new(width*.46,width*.92)
    fog.LightInfluence = .15
    fog.Lifetime = NumberRange.new(4,6)
    fog.Rate = 3
    fog.Speed = NumberRange.new(1,3)
    fog.Acceleration = Vector3.new(1,0,0)
    fog.RotSpeed = NumberRange.new(-9,9)
    fog.Parent = anchor
end

-- Intersect the eye-to-reflected-silhouette rays with the water plane.
local shoreEye = Vector3.new(3072,300,10)
local function project(eye, stroke)
    local height = eye.Y-256
    if height < .5 or eye.Z < -150 then return nil end
    local scale = height/(height+stroke.depth)
    local z = eye.Z+(stroke.z-eye.Z)*scale
    if z < -161 or z > -55 then return nil end
    local x = eye.X+(stroke.x-eye.X)*scale+stroke.offset
    local width = stroke.width*scale
    if math.abs(x-3072)+width*.5 > 123 then return nil end
    return Vector3.new(x,256.12,z), Vector3.new(width,.045,
        math.clamp((eye.Z-z)*scale*stroke.step/height*.68,.22,1.75))
end

local function glints(folder)
    local strokes = {}
    for _,piece in lake.Horizon:GetChildren() do
        local band = piece.Name:match("^%a+")
        if band ~= "Screen" and band ~= "Eave" and band ~= "Cascade" and band ~= "Court" and band ~= "Beacon" then continue end
        if math.abs(piece.Position.X-3072)>36 then continue end
        local h = piece.Size.Y
        local count = math.clamp(math.ceil(h/3),1,6)
        for i = 1,count do
            if #strokes >= 48 then break end
            local y = piece.Position.Y+h*((i-.5)/count-.5)
            local line = Instance.new("Part")
            line.Name = "Ripple"
            line.Anchored, line.CastShadow = true,false
            line.CanCollide, line.CanTouch, line.CanQuery = false,false,false
            line.Color = piece.Color
            line.Material = if band=="Screen" or band=="Beacon" then Enum.Material.Neon else Enum.Material.SmoothPlastic
            line.Transparency = 1
            line.Parent = folder
            table.insert(strokes,{line=line,x=piece.Position.X,z=piece.Position.Z,depth=y-256,
                width=piece.Size.X*(.87+.11*math.sin(i*5)),offset=math.sin(y)*.55,
                step=h/count,fade=if band=="Beacon" then .32 elseif band=="Screen" then .68 else .59})
        end
    end
    local elapsed, last = 1, nil
    rippleConnection = game:GetService("RunService").Heartbeat:Connect(function(dt)
        elapsed += dt
        if elapsed < 1/24 or not workspace.CurrentCamera then return end
        elapsed = 0
        local eye = workspace.CurrentCamera.CFrame.Position
        if last then
            local delta = eye-last
            if delta.X^2+delta.Y^2+delta.Z^2 < .035^2 then return end
        end
        last = eye
        for _,stroke in strokes do
            local pos, size = project(eye,stroke)
            local line = stroke.line
            if pos then
                line.Size, line.Position, line.Transparency = size, pos, stroke.fade
            elseif line.Transparency ~= 1 then
                line.Transparency = 1
            end
        end
    end)
end

local function skyLight()
    local here = inLake()
    local sunset = here and dusk
    lighting.ClockTime = if here then (if sunset then 17.45 else 8) else morning.ClockTime
    lighting.EnvironmentSpecularScale = if here then .88 else morning.EnvironmentSpecularScale
    lighting.OutdoorAmbient = if sunset then Color3.fromRGB(161,129,139) else morning.OutdoorAmbient
    mist.Color = if sunset then Color3.fromRGB(255,211,155) else Color3.fromRGB(210,229,234)
    mist.Haze = if here then 2.9 else 2.05
    mist.Glare = if here then .34 else .12
    grade.TintColor = if sunset then Color3.fromRGB(255,213,180) else Color3.fromRGB(255,248,238)
end

local previousClouds
local function enterLake()
    if atLake then
        clouds.Enabled = previousClouds
    end
    atLake = inLake() == true
    if atLake then
        previousClouds = clouds.Enabled
        clouds.Enabled = true
    end
    if atLake and not active then
        active = true
        mist.Parent, grade.Enabled = lighting,true
        for key,value in morning do lighting[key] = value end
    end
    if storage:FindFirstChild("Mists") then storage.Mists.Parent = lake end
    if storage:FindFirstChild("Mandala") then storage.Mandala.Parent = lake end
    clearActivity()
    if inLake() then
        effects = Instance.new("Folder")
        effects.Name = "LakeActivity"
        effects.Parent = workspace
        glints(effects)
        for _,side in {-1,1} do
            for lane = 0,2 do procession(effects,side,lane) end
            veil(effects,side*38,1,-158,28)
            veil(effects,side*135,4,-88,60)
            veil(effects,side*76,25,-174,59)
            veil(effects,side*120,61,-205,86)
            veil(effects,side*94,-6,104,65)
        end
    end
    if active then skyLight() end
    refresh()
end

local function sectCamera(camera)
    if routes then
        local size = camera.ViewportSize
        local narrow = size.X < size.Y
        camera.FieldOfView = if elevated then (if narrow then 76 else 55) else (if narrow then 82 else 68)
        local target = Vector3.new(1400,233,-4270)
        -- Widen the lens on tall screens. Pulling back past 500 studs lost the hall in Studio.
        local eye = if elevated then Vector3.new(1400,441,-3990) else Vector3.new(1400,312,-3920)
        camera.Focus, camera.CFrame = CFrame.new(target), CFrame.lookAt(eye,target)
        return
    end
    if elevated then
        camera.FieldOfView = 55
        camera.Focus = CFrame.new(1400,78,0)
        camera.CFrame = CFrame.lookAt(Vector3.new(1400,129,81),camera.Focus.Position)
    else
        camera.FieldOfView = 68
        camera.Focus = CFrame.new(1400,111,0)
        camera.CFrame = CFrame.lookAt(Vector3.new(1400,32,204),camera.Focus.Position)
    end
end

local function jump(stop)
    stopWalk()
    restore()
    visit:FireServer("@"..stop.Name)
end

local function selectView(code)
    if player:GetAttribute("BrowsingGallery") then return end
    if routes and code == Enum.KeyCode.G and not view then
        jump(routes:WaitForChild("02 High court"))
        return
    end
    if routes and code == Enum.KeyCode.P then code = Enum.KeyCode.G end
    if code == Enum.KeyCode.K then
        stopWalk()
        restore()
        visit:FireServer("Lake")
        return
    end
    if inLake() then
        if code == Enum.KeyCode.T then
            dusk = not dusk
            skyLight()
            refresh()
            return
        elseif code == Enum.KeyCode.C then
            clouds.Enabled = not clouds.Enabled
            local banks = lake:FindFirstChild("Mists") or storage:FindFirstChild("Mists")
            banks.Parent = if clouds.Enabled then lake else storage
            for _,item in effects:GetDescendants() do
                if item:IsA("ParticleEmitter") then
                    item.Enabled = clouds.Enabled
                    if not clouds.Enabled then item:Clear() end
                end
            end
            return
        elseif code == Enum.KeyCode.F then
            local ring = lake:FindFirstChild("Mandala") or storage:FindFirstChild("Mandala")
            ring.Parent = if ring.Parent == lake then storage else lake
            return
        elseif code ~= Enum.KeyCode.H and code ~= Enum.KeyCode.B then
            return
        end
    end
    if view == Enum.KeyCode.G then
        if code == Enum.KeyCode.H then
            elevated = not elevated
            sectCamera(workspace.CurrentCamera)
            refresh()
            return
        elseif code == Enum.KeyCode.B then
            assembly.Parent = if assembly.Parent == court then storage else court
            refresh()
            return
        end
    end
    if code == Enum.KeyCode.B then
        if walking then stopWalk() return end
        local avatar = player.Character
        if saved or not avatar or not (avatar:GetAttribute("InCourt") or inLake()) then return end
        local root = avatar:FindFirstChild("HumanoidRootPart")
        local humanoid = avatar:FindFirstChildOfClass("Humanoid")
        if not root or not humanoid or math.abs(root.Position.X-(if inLake() then 3072 else -640))>10 then return end
        local generation = walkGeneration
        walking = humanoid
        refresh()
        local returning = root.Position.Z < 30
        local targets = if returning then {0,80,183} else {100,15,-65,-106}
        if inLake() then targets = if returning then {54,138} else {60,-48} end
        for _,z in targets do
            if (z-root.Position.Z)*(if returning then 1 else -1)>0 then
                humanoid:MoveTo(if inLake() then Vector3.new(3072,258,z) else Vector3.new(-640,if z < -100 then 12 elseif z==100 then 8 else 0,z))
                if not humanoid.MoveToFinished:Wait() or generation ~= walkGeneration then break end
            end
        end
        if generation == walkGeneration then stopWalk() end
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
            if inLake() then
                camera.FieldOfView = 72
                camera.Focus = CFrame.new(3072,290,-185)
                camera.CFrame = CFrame.lookAt(shoreEye,camera.Focus.Position)
                return
            end
            camera.FieldOfView = 62
            camera.Focus = CFrame.new(-640,18,-20)
            camera.CFrame = CFrame.lookAt(Vector3.new(-640,121,226),camera.Focus.Position)
            return
        end
        if view == Enum.KeyCode.G then
            if not routes then court.Parent = workspace end
            sectCamera(camera)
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
local function button(label, offset, code, action)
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
    b.Activated:Connect(action or function() selectView(code) end)
    return b
end
local gate = button("K  Lake",0,Enum.KeyCode.K)
gate.Position = UDim2.new(.5,-96,1,-42)
local sun = button("T  Dusk",-96,Enum.KeyCode.T)
local tour = button("B  Walk",-96,Enum.KeyCode.B)
local peaks = button("G  Sect",-96,Enum.KeyCode.G)
local ward = button("F  Array",96,Enum.KeyCode.F)
local walk = button("M  Court",0,Enum.KeyCode.M)
local weather = button("C  Clouds",0,Enum.KeyCode.C)
local high = button("H  Vista",96,Enum.KeyCode.H)
refresh = function()
    tour.Position = UDim2.new(.5,-96,1,-6)
    gate.Visible = not view and not inLake() and not (player.Character and player.Character:GetAttribute("InCourt"))
    ui:SetAttribute("AtGallery",gate.Visible)
    sun.Visible = inLake() == true
    sun.Text = if dusk then "T  Dawn" else "T  Dusk"
    if inLake() then
        peaks.Visible, ward.Visible, weather.Visible, walk.Visible, tour.Visible = false,false,false,false,false
        tour.Visible = not view
        tour.Position = UDim2.new(.5,0,1,-42)
        tour.Text = if walking then "B  Stop" else "B  Walk"
        high.Position = UDim2.new(.5,96,1,-6)
        high.Visible, gate.Visible = true,true
        gate.Position, gate.Text = UDim2.new(.5,0,1,-6),"K  Return"
        high.Text = if view then "H  Return" else "H  Shore"
        return
    end
    gate.Position, gate.Text = UDim2.new(.5,-96,1,-42),"K  Lake"
    if workspace:FindFirstChild("Exhibits") and gate.Visible then
        gate.Position = UDim2.new(.5,96,1,-42)
    end
    tour.Visible = not view and player.Character ~= nil and player.Character:GetAttribute("InCourt") == true
    tour.Text = if walking then "B  Stop" else "B  Walk"
    peaks.Visible = not tour.Visible
    ward.Visible = view == Enum.KeyCode.G
    weather.Visible = ward.Visible
    walk.Visible = not ward.Visible
    high.Visible = true
    high.Position = UDim2.new(.5,96,1,if ward.Visible then -42 else -6)
    high.Text = if view == Enum.KeyCode.H then "H  Return" else "H  Vista"
    walk.Text = if player.Character and player.Character:GetAttribute("InCourt") then "M  Return" else "M  Court"
    peaks.Text = if ward.Visible then "G  Return" elseif routes then "G  High court" else "G  Sect"
    if ward.Visible then
        high.Text = if elevated then "H  Peaks" else "H  Court"
        tour.Visible = true
        tour.Position = UDim2.new(.5,-96,1,-42)
        tour.Text = if assembly.Parent == court then "B  Hide ranks" else "B  Ranks"
    end
    ward.Text = if formation.Parent == court then "F  Hide array" else "F  Show array"
end
local observers = {}
local function unbind()
    for _,connection in observers do connection:Disconnect() end
    table.clear(observers)
end
local function bind(avatar)
    unbind()
    observers[1] = avatar:GetAttributeChangedSignal("AtLake"):Connect(enterLake)
    observers[2] = avatar:GetAttributeChangedSignal("InCourt"):Connect(refresh)
    enterLake()
end
player.CharacterAdded:Connect(bind)
if player.Character then bind(player.Character) else refresh() end
-- A single menu for touch and keyboard. Travel also exits tours and fixed cameras.
local travelMenu
if routes then
    local stops = routes:GetChildren()
    table.sort(stops,function(a,b) return a.Name < b.Name end)
    travelMenu = Instance.new("Frame")
    travelMenu.BackgroundColor3 = Color3.fromRGB(12,30,39)
    travelMenu.BorderSizePixel = 0
    travelMenu.AnchorPoint = Vector2.new(.5,.5)
    travelMenu.Position = UDim2.fromScale(.5,.5)
    travelMenu.Visible, travelMenu.Active = false,true
    -- Keep the raised panel behind its own buttons.
    ui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    travelMenu.ZIndex = 4
    travelMenu.Parent = ui
    Instance.new("UICorner",travelMenu)
    local scale = Instance.new("UIScale",travelMenu)
    local function fit()
        local size = ui.AbsoluteSize
        if size.X<1 or size.Y<1 then return end
        local cols = if size.X < size.Y then 2 else 4
        local w,h = cols*136+12, math.ceil(#stops/cols)*46+58
        travelMenu.Size = UDim2.fromOffset(w,h)
        scale.Scale = math.min(1.2,(size.X-10)/w,(size.Y-10)/h)
        for i,stop in stops do
            travelMenu[stop.Name].Position = UDim2.fromOffset(10+(i-1)%cols*136,49+math.floor((i-1)/cols)*46)
        end
    end
    local function toggle()
        travelMenu.Visible = not travelMenu.Visible
    end
    local launch = button("J  Travel",0,nil,toggle)
    launch.Position = UDim2.new(.5,0,1,-78)
    launch.BackgroundColor3 = Color3.fromRGB(140,68,39)
    local close = button("KUNLUN    /    Fast travel                Close  X",0,nil,toggle)
    close.Parent, close.AnchorPoint = travelMenu,Vector2.zero
    close.Position, close.Size = UDim2.fromOffset(10,7),UDim2.new(1,-20,0,35)
    for i,stop in stops do
        local b = button(stop.Name:sub(4),0,nil,function()
            travelMenu.Visible = false
            jump(stop)
        end)
        b.Name, b.Parent, b.AnchorPoint = stop.Name,travelMenu,Vector2.zero
        b.Size = UDim2.fromOffset(128,39)
        if i<=3 then b.BackgroundColor3 = Color3.fromRGB(135,66,39) end
    end
    travelMenu:GetPropertyChangedSignal("Visible"):Connect(function()
        ui.DisplayOrder = if travelMenu.Visible then 5 else 0
    end)
    fit()
    ui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
    player:GetAttributeChangedSignal("BrowsingGallery"):Connect(function() travelMenu.Visible=false end)
end
input.InputBegan:Connect(function(key, handled)
    if handled or player:GetAttribute("BrowsingGallery") then return end
    if travelMenu then
        if key.KeyCode == Enum.KeyCode.J and not input:IsKeyDown(Enum.KeyCode.LeftShift) then
            travelMenu.Visible = not travelMenu.Visible
            return
        end
        if travelMenu.Visible then return end
    end
    selectView(key.KeyCode)
end)
player.CharacterRemoving:Connect(function()
    if travelMenu then travelMenu.Visible = false end
    unbind()
    stopWalk()
    restore()
    clearActivity()
end)

-- Only the occupied town gets detail. A single clock drives all cosmetic actors.
if routes then
    local towns = {}
    local services = {}
    local stops = routes:GetChildren()
    table.sort(stops,function(a,b) return a.Name < b.Name end)
    for _,i in {2,4,5,7,6} do
        local town = court:WaitForChild(stops[i].Name:sub(4))
        table.insert(towns,{district=town,stop=stops[i],floor=town:WaitForChild("Court")})
    end
    local activeTown,detail,started
    local walkers = {}
    local banner = Instance.new("TextLabel")
    banner.AnchorPoint = Vector2.new(.5,0)
    banner.Position = UDim2.fromScale(.5,.11)
    banner.Size = UDim2.new(.92,0,0,36)
    banner.BackgroundColor3 = Color3.fromRGB(12,30,39)
    banner.TextColor3 = Color3.fromRGB(255,226,169)
    banner.Font = Enum.Font.GothamMedium
    banner.TextSize,banner.TextWrapped,banner.Visible = 14,true,false
    banner.Parent = ui
    local untilTime = 0
    local function notice(text)
        banner.Text,banner.Visible = text,true
        untilTime = os.clock()+6
    end
    local function clearTown()
        if detail then detail:Destroy() end
        table.clear(walkers)
        detail,activeTown,started = nil,nil,nil
        banner.Visible = false
    end
    local function enter(t)
        activeTown = t
        detail = Instance.new("Folder")
        detail.Name = "PeakLife"
        local home = t.floor.Position+Vector3.new(0,6,0)
        for _,side in {-1,1} do
            for j=0,2 do
                for k,key in {"RestBench",t.district.Trade.Value,"RibbonPillar"} do
                    local prop = workspace.Exhibits[key]:Clone()
                    for _,p in prop:GetDescendants() do
                        if p:IsA("BasePart") then
                            p.CanCollide,p.CanTouch,p.CanQuery = false,false,false
                        end
                    end
                    prop:ScaleTo(1.4)
                    prop:PivotTo(CFrame.new(home+Vector3.new(side*(187+93*j+15*(k-2)),0,277))*CFrame.Angles(0,math.pi,0))
                    prop.Parent = detail
                end
            end
            for lane=1,8 do
                local root = procession(detail,side,lane,home)
                table.insert(walkers,{root=root,side=side,index=lane,home=home})
            end
        end
        detail.Parent = workspace
        notice(t.district.Name.."   /   West - timed run     North - relay     East - finish")
    end
    for i,t in towns do
        for _,desk in t.district:GetChildren() do
            local service = desk:FindFirstChild("Service")
            if service then
                table.insert(services, service.Triggered:Connect(function()
                    if activeTown ~= t then return end
                    if desk.Name:match("^Relay") then
                        jump(towns[i%#towns+1].stop)
                    elseif desk.Name:match("^Trial") then
                        started = os.clock()
                        notice("Cross the court to the eastern hall. Use its desk to finish.")
                    elseif started then
                        notice(string.format("%s   /   Crossing   %.2f s",t.district.Name,os.clock()-started))
                        started = nil
                    else
                        notice("Begin at the western hall.")
                    end
                end))
            end
        end
    end
    local elapsed = 0
    local heartbeat = game:GetService("RunService").Heartbeat:Connect(function(dt)
        elapsed += dt
        if elapsed < (if activeTown then 1/20 else .25) then return end
        elapsed = 0
        local body = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        local selected
        if body then
            for _,t in towns do
                local p = body.Position-t.floor.Position
                if math.abs(p.X)<460 and math.abs(p.Z)<430 and math.abs(p.Y)<200 then selected=t break end
            end
        end
        if selected ~= activeTown then
            clearTown()
            if selected then enter(selected) end
        end
        if not selected then return end
        local now = os.clock()
        if now>untilTime then
            banner.Visible = started ~= nil
            if started then banner.Text = string.format("East hall   /   %.1f s",now-started) end
        end
        local clock = workspace:GetServerTimeNow()
        for _,actor in walkers do
            local j,s = actor.index,actor.side
            local a = clock*(.095+.006*j)+j*2.4+s
            local x = if j<=4 then 198+21*math.cos(a) else 267+99*math.cos(a)
            local z = if j<=4 then 8+162*math.sin(a) else (if j<=6 then 249 else -168)+10*math.sin(a)
            if j==8 then x,z = 47+26*math.cos(a),-207+12*math.sin(a) end
            local pos = actor.home+Vector3.new(s*x,2.45+.08*math.sin(clock*9+j),z)
            local dir = Vector3.new(-s*(if j<=4 then 21 elseif j==8 then 26 else 99)*math.sin(a),0,(if j<=4 then 162 else 10)*math.cos(a))
            actor.root.CFrame = CFrame.lookAt(pos,pos+dir)
        end
    end)
    table.insert(services,player.CharacterRemoving:Connect(clearTown))
    script.Destroying:Connect(function()
        heartbeat:Disconnect()
        for _,connection in services do connection:Disconnect() end
        clearTown()
    end)
end

-- Studio sample
local run = game:GetService("RunService")
if run:IsStudio() then
    local stats = game:GetService("Stats")
    -- Studio can start in the background before either focus event fires.
    local focused = nil
    local entireWindow = false
    local losses = 0
    -- One local snapshot. The engine follows the real parts without polling.
    local boxes, usedBoxes = {}, false
    local function clearBoxes()
        for _,box in boxes do box:Destroy() end
        table.clear(boxes)
    end
    -- Read cached status only at sample boundaries or on J. Never fetch or log IDs.
    local content = game:GetService("ContentProvider")
    local function status(part)
        return content:GetAssetFetchStatus(part.MeshId)
    end
    local function meshStatus(avatar)
        if not avatar then return false,"no character" end
        local parts, meshes, failed, unknown = 0,0,0,0
        for _,part in avatar:GetChildren() do
            if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                parts += 1
                if part:IsA("MeshPart") then
                    meshes += 1
                    local ok,state = pcall(status,part)
                    if ok and state == Enum.AssetFetchStatus.Failure then
                        failed += 1
                    elseif not ok or state ~= Enum.AssetFetchStatus.Success then
                        unknown += 1
                    end
                end
                if parts == 15 then break end
            end
        end
        return parts > 0 and failed+unknown == 0,
            string.format("parts=%d meshes=%d failed=%d unknown=%d",parts,meshes,failed,unknown)
    end
    local function showParts(avatar, tint, role)
        if not avatar then return end
        local _,summary = meshStatus(avatar)
        print("Body snapshot "..role.." "..summary)
        local count = 0
        for _,part in avatar:GetChildren() do
            if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                local box = Instance.new("SelectionBox")
                box.Adornee = part
                box.Color3, box.SurfaceColor3 = tint,tint
                box.LineThickness, box.SurfaceTransparency = .025,.35
                box.Parent = part
                table.insert(boxes,box)
                count += 1
                if count == 15 then break end
            end
        end
    end
    input.WindowFocused:Connect(function() focused = true end)
    input.WindowFocusReleased:Connect(function()
        focused = false
        entireWindow = false
        losses += 1
    end)
    -- Half-millisecond bins. Report the true peak separately for long stalls.
    local bins = table.create(500,0)
    local elapsed, frames, slow, peak = 0, 0, 0, 0
    local function percentile(fraction)
        local target = math.ceil(frames*fraction)
        for i,n in bins do
            target -= n
            if target <= 0 then return i/2 end
        end
        error("Missing frame samples")
    end
    local recovering = false
    run.PreRender:Connect(function(dt)
        local bin = math.clamp(math.ceil(dt*2000),1,#bins)
        bins[bin] += 1
        elapsed += dt
        frames += 1
        peak = math.max(peak,dt)
        if dt > .05 then slow += 1 end
        if elapsed < 30 then return end
        local ready,summary = meshStatus(player.Character)
        if #boxes > 0 then
            print("Kit client excluded. Press J to clear body boxes.")
        elseif usedBoxes then
            print("Kit client excluded. Body boxes changed during window.")
        elseif not ready then
            print("Kit client excluded. Body meshes "..summary)
        elseif recovering then
            print("Kit client excluded. Body meshes recovering.")
        elseif entireWindow then
            print(string.format("Kit client %.1fs frames=%d p50Ms=%.1f p95Ms=%.1f over50ms=%d maxMs=%.1f instances=%d heapKB=%.0f processMB=%.1f",
                elapsed,frames,percentile(.5),percentile(.95),slow,peak*1000,
                stats.InstanceCount,gcinfo(),stats:GetTotalMemoryUsageMb()))
        else
            print("Kit client excluded. Focus the viewport for a full window.")
        end
        recovering = not ready
        entireWindow = focused == true
        usedBoxes = #boxes > 0
        for i=1,#bins do bins[i]=0 end
        elapsed, frames, slow, peak = 0, 0, 0, 0
    end)

    -- Optional Studio exercise. Never retry an unconfirmed server move.
    local testing = false
    local players = game:GetService("Players")
    local changes = 0
    local function changed()
        changes += 1
        clearBoxes()
    end
    player.CharacterRemoving:Connect(clearBoxes)
    players.PlayerAdded:Connect(changed)
    players.PlayerRemoving:Connect(changed)
    local function exercise(avatar, idle, label)
        local occupancy = changes
        local function check(here)
            assert(changes == occupancy, "Players changed")
            assert(player.Character == avatar and not avatar:GetAttribute("InCourt") and not view and not walking)
            assert(inLake() == here and atLake == here)
            local folder = workspace:FindFirstChild("LakeActivity")
            assert(folder == effects)
            if here then
                assert(folder and rippleConnection and rippleConnection.Connected and #motions == 6)
                local actors = 0
                for _,item in folder:GetChildren() do
                    if item.Name == "Disciple" then actors += 1 end
                end
                assert(actors == 6)
            else
                assert(not folder and not rippleConnection and #motions == 0)
            end
        end
        check(false)
        print(label .. " started")
        for cycle = 1,3 do
            for _ = 1,8 do
                for _,here in {true,false} do
                    check(not idle and not here)
                    if not idle then selectView(Enum.KeyCode.K) end
                    task.wait(1.5)
                    check(not idle and here)
                end
            end
            task.wait(60)
            for point = 1,3 do
                if point > 1 then task.wait(5) end
                check(false)
                print(string.format("%s cycle=%d point=%d instances=%d heapKB=%.0f processMB=%.1f",
                    label,cycle,point,stats.InstanceCount,gcinfo(),stats:GetTotalMemoryUsageMb()))
            end
        end
    end
    input.InputBegan:Connect(function(key,handled)
        if focused == nil then focused = true end
        if not focused or handled or testing then return end
        if key.KeyCode == Enum.KeyCode.J and (not routes or input:IsKeyDown(Enum.KeyCode.LeftShift)) then
            usedBoxes = true
            if #boxes > 0 then clearBoxes() return end
            showParts(player.Character,Color3.fromRGB(70,226,196),"local")
            for _,peer in players:GetPlayers() do
                if peer ~= player and peer.Character then
                    showParts(peer.Character,Color3.fromRGB(255,179,63),"peer")
                    break
                end
            end
            return
        end
        local idle = key.KeyCode == Enum.KeyCode.U
        if #boxes > 0 or (not idle and key.KeyCode ~= Enum.KeyCode.Y) or not player.Character then return end
        local label = if idle then "Lake idle" else "Lake recovery"
        testing = true
        local before = losses
        local ok,reason = pcall(exercise,player.Character,idle,label)
        testing = false
        if not ok then
            warn(label .. " interrupted. Check location and reset before retrying.",reason)
        elseif losses ~= before then
            warn(label .. " interrupted. Focus changed during the run. Restart Play and repeat.")
        else
            print(label .. " complete")
        end
    end)
end
