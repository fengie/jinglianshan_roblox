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
local skyLight
local function compareLight()
    if atLake then return end
    active = not active
    mist.Parent = if active then lighting else script
    grade.Enabled = active
    local settings = if active then morning else flat
    for name, value in settings do lighting[name] = value end
    if active then skyLight() end
end

-- V frames the architecture and both cloud layers from a repeatable position.
local clouds = workspace.Terrain:WaitForChild("HighCloud")
local backdrop = workspace:WaitForChild("CloudPass")
local storage = game:GetService("ReplicatedStorage")
local visit = storage:WaitForChild("VisitCourt")
local player = game.Players.LocalPlayer
local function browsing()
    return player:GetAttribute("BrowsingGallery")
end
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
    if saved.resize then
        saved.resize:Disconnect()
        lighting.ExposureCompensation = saved.ev
    end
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

local residents = if script then require(script.Parent:WaitForChild("Residents")) else nil
local tweens = game:GetService("TweenService")
local lake = workspace:WaitForChild("MirrorLake")
local flow = if routes and script then require(storage:WaitForChild("Flow")) else nil
local travelMenu
if flow then
    flow.start(function()
        return view or browsing() or (travelMenu and travelMenu.Visible)
    end)
end
local effects
local motions = {}
local function clearActivity()
    stopRipples()
    table.clear(motions)
    if effects then effects:Destroy() effects = nil end
end
local dusk = false
local function inLake()
    return player.Character and player.Character:GetAttribute("AtLake") == true
end

-- Cloud motion. Use authored contours as placement guides only. The engine
-- advects soft wisps in world space between the shared weather checks.
local function cloudBudget(count)
    local slots=math.min(count,32)
    local rate=if slots>0 then math.min(.8,16/slots) else 0
    return slots,rate
end

-- Place a passing bank across the flanking towers. Keep the low veil
-- below the paths and leave the inner court free of spawn points.
local function bankProfile(tower,x,y,z,width)
    if tower then
        local side=if x<0 then -1 else 1
        return side*(69+(math.abs(x)-61)*.42), math.clamp(y+19,32,72),
            -112+(z%23), math.clamp(width*1.08,55,73)
    end
    return x,y,z,math.clamp(width*.78,42,110)
end

local layer
local pool,guides={},{}
local originalWind=workspace.GlobalWind
local function hideGuides(folder)
    for _,part in folder:GetChildren() do
        if part:FindFirstChild("Contour") then
            guides[part]=part.Transparency
            part.Transparency=1
        end
    end
end
local function wisp(index)
    local anchor=Instance.new("Attachment")
    anchor.Name="CloudWind"
    local fog=Instance.new("ParticleEmitter")
    fog.Name="CloudSilk"
    fog.Enabled=false
    fog.Texture="rbxasset://textures/particles/smoke_main.dds"
    fog.Lifetime=NumberRange.new(5,7)
    fog.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),
        NumberSequenceKeypoint.new(.19,.09),NumberSequenceKeypoint.new(.53,.22),
        NumberSequenceKeypoint.new(.77,.67),
        NumberSequenceKeypoint.new(1,1)})
    fog.Squash=NumberSequence.new({NumberSequenceKeypoint.new(0,-.08),
        NumberSequenceKeypoint.new(.58,-.45),NumberSequenceKeypoint.new(1,-.77)})
    fog.LightInfluence=.68
    fog.EmissionDirection=Enum.NormalId.Right
    fog.SpreadAngle=Vector2.new(8,10)
    fog.Acceleration=Vector3.new(.5,.32,1.25)
    fog.RotSpeed=NumberRange.new(-4,4)
    fog.Parent=anchor
    pool[index]=anchor
    return anchor
end
local function setLayer(folder)
    if layer==folder then return end
    for _,anchor in pool do
        anchor.CloudSilk.Enabled=false
        anchor.CloudSilk:Clear()
        anchor.Parent=nil
    end
    layer=folder
    workspace.GlobalWind=if folder then Vector3.new(16,0,4) else originalWind
    if not folder then return end
    local parts={}
    for _,part in folder:GetChildren() do
        if guides[part] then table.insert(parts,part) end
    end
    table.sort(parts,function(a,b) return a.Name<b.Name end)
    local slots,rate=cloudBudget(#parts)
    for i=1,slots do
        local part=parts[1+math.floor((i-.5)*#parts/slots)]
        local scale=part.Contour.Scale
        local tower=routes and folder.Name=="Mists" and part.Name:sub(1,7)=="Cumulus"
        local origin=if tower then routes["08 Mirror lake"].Value else Vector3.zero
        local offset=part.Position-origin
        local x,y,z,width=bankProfile(tower,offset.X,offset.Y,part.Position.Z,scale.X)
        local speed=math.clamp(width*.15,10,22)
        local anchor=pool[i] or wisp(i)
        local fog=anchor.CloudSilk
        fog.Rate=if tower then .32 else rate
        fog.Speed=NumberRange.new(speed*.8,speed*1.2)
        fog.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,width*.56),
            NumberSequenceKeypoint.new(.32,width,width*.24),NumberSequenceKeypoint.new(1,width*1.1)})
        fog.Color=ColorSequence.new(part.Color:Lerp(Color3.fromRGB(127,159,192),.48))
        -- A pooled emitter can render at its old bounds despite reporting
        -- the right WorldPosition. Apply the offset on the live guide.
        anchor.Position=Vector3.zero
        anchor.Parent=part
        anchor.Position=Vector3.new(x-offset.X-speed*3,y-offset.Y,z-part.Position.Z-5)
        fog.Enabled=true
        fog:Emit(1)
    end
end
local checkLayer=1
local function cloudsStep(dt)
    checkLayer+=dt
    if checkLayer<.25 then return end
    checkLayer=0
    local air
    if active and clouds.Enabled and not game:GetService("GuiService").ReducedMotionEnabled then
        local camera=workspace.CurrentCamera
        if atLake then air=lake:FindFirstChild("Mists")
        elseif view==Enum.KeyCode.G or (routes and camera and camera.CFrame.Position.Z< -1800) then air=sea
        else air=backdrop end
    end
    setLayer(air)
end
if script then
    hideGuides(backdrop)
    hideGuides(sea)
    hideGuides(lake:WaitForChild("Mists"))
    local link
    if not routes then link=game:GetService("RunService").Heartbeat:Connect(cloudsStep) end
    script.Destroying:Connect(function()
        if link then link:Disconnect() end
        setLayer(nil)
        for _,anchor in pool do anchor:Destroy() end
        for part,alpha in guides do if part.Parent then part.Transparency=alpha end end
    end)
end

local function veil(folder,i)
    local anchor=Instance.new("Part")
    anchor.Name="Wind"..i
    anchor.Size=Vector3.new(88,6,74)
    anchor.Anchored,anchor.Transparency,anchor.CastShadow=true,1,false
    anchor.CanCollide,anchor.CanQuery,anchor.CanTouch=false,false,false
    local fog=Instance.new("ParticleEmitter")
    fog.Texture="rbxasset://textures/particles/smoke_main.dds"
    fog.Color=ColorSequence.new(Color3.fromRGB(220,244,255))
    fog.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),
        NumberSequenceKeypoint.new(.28,.61),NumberSequenceKeypoint.new(.7,.78),NumberSequenceKeypoint.new(1,1)})
    fog.Size=NumberSequence.new(35,72)
    fog.Squash=NumberSequence.new(-.62)
    fog.LightInfluence=.42
    fog.Rate=2/3
    fog.Lifetime=NumberRange.new(4,6)
    fog.EmissionDirection=Enum.NormalId.Right
    fog.Speed=NumberRange.new(11,16)
    fog.Acceleration=Vector3.new(0,.22,3)
    fog.RotSpeed=NumberRange.new(-5,5)
    fog.Parent=anchor
    anchor.Parent=folder
    return anchor
end

-- Advect a world grid past the observer. Its phase never follows the avatar.
-- Recycle only the outer row / column. Adjacent cells cannot share a source.
local function windCell(i,t,x,z)
    local col,row=(i-1)%4,math.floor((i-1)/4)
    local dx=t*12+col*116+(row%2)*32
    local dz=t*3+row*128+(col%2)*6
    local u=dx+464*math.floor((x-dx+232)/464)
    local v=dz+384*math.floor((z-dz+192)/384)
    return u+9*math.sin(t*.17+i*5),7+(i*7)%19+4*math.sin(t*.21+i),v+12*math.sin(t*.13+i*2)
end

local function windField(parent)
    local banks
    local sources={}
    return function(eye,base)
        if not eye or not active or not clouds.Enabled or game:GetService("GuiService").ReducedMotionEnabled then
            if banks then banks:Destroy() banks=nil table.clear(sources) end
            return
        end
        if not banks then
            banks=Instance.new("Folder")
            banks.Name="ValleyAir"
            for i=1,12 do sources[i]=veil(banks,i) end
        end
        local t=workspace:GetServerTimeNow()
        for i,bank in sources do
            local x,y,z=windCell(i,t,eye.X,eye.Z)
            local pos=Vector3.new(x,base+y,z)
            local fog=bank.ParticleEmitter
            if (bank.Position-pos).Magnitude>540 then fog:Clear() end
            bank.Position=pos
            local show=(eye-pos).Magnitude>62
            if show~=fog.Enabled then fog.Enabled=show end
        end
        if not banks.Parent then banks.Parent=parent end
    end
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
    local standalone=if not routes and script then windField(folder) else nil
    local windElapsed=1
    local elapsed, last = 1, nil
    rippleConnection = game:GetService("RunService").Heartbeat:Connect(function(dt)
        elapsed += dt
        if not workspace.CurrentCamera then return end
        local view = workspace.CurrentCamera.CFrame
        if residents then residents.step(motions,view,workspace:GetServerTimeNow()) end
        if standalone then
            windElapsed+=dt
            if windElapsed>=.25 then
                windElapsed=0
                standalone(view.Position,258)
            end
        end
        if elapsed < 1/24 then return end
        elapsed = 0
        local eye = view.Position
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

-- Shared 18 minute solar day. Previews stay on this client, including across travel.
local preview = 0
local hours = {17.55,0,6.42,12}
local labels = {"T  Dusk","T  Night","T  Dawn","T  Noon","T  Live"}
local function solar(seconds,choice)
    return hours[choice] or (seconds%1080)/45
end

-- Hour, direct light, shaded fill, sky fill, sun, air, distant ridges,
-- tint, density, haze, glare, contrast, cloud tint, specular response.
local function key(h,b,a,o,s,m,d,t,density,haze,glare,contrast,c,spec)
    local rgb = Color3.fromHex
    return {h,b,rgb(a),rgb(o),rgb(s),rgb(m),rgb(d),rgb(t),density,haze,glare,contrast,rgb(c),spec}
end
local skies
if routes then
    local night = key(0,1.45,"414369","647ca2","7296ed","789cde","39466f","ccdeef",.414,3.25,0,.105,"8599d2",.65)
    skies = {
        night,
        key(5,1.1,"48456f","737bac","d9a5cd","afb7ea","67618d","d5d8ff",.44,3.55,.08,.11,"b09ecb",.6),
        key(6.42,2.95,"725775","a5959c","ffb566","ffdda5","997996","fff0dc",.42,3.7,.48,.145,"ffd2a0",.58),
        key(9,3.05,"485472","859db8","ffd194","cee9ff","718cae","fff5e7",.395,2.85,.22,.125,"ffefdc",.48),
        key(13,2.55,"425378","829ab1","ffdfaa","b7e1ff","547da0","f4fbff",.37,2.5,.16,.12,"fffaf1",.48),
        key(16,3,"544c69","9c929b","ffba78","ffecd0","8085a1","ffefdd",.39,2.95,.3,.14,"ffdfbf",.54),
        key(17.55,3.15,"674662","ac7d88","ff9445","ffc583","8c6486","ffe2c6",.412,3.55,.5,.165,"ffb474",.74),
        key(18.6,1.45,"504669","8375a1","d095ab","ad96ce","5c5383","e6d2ff",.43,3.3,.12,.125,"c699bf",.69),
        table.clone(night),
    }
    skies[#skies][1] = 20
end
local function applySky(time)
    local h = solar(time,preview)
    local a,b = skies[1],skies[2]
    for i=2,#skies do
        b = skies[i]
        if h<=b[1] then break end
        a = b
    end
    local t = if a==b then 0 else (h-a[1])/(b[1]-a[1])
    local function mix(i) return a[i]+(b[i]-a[i])*t end
    local function tint(i) return a[i]:Lerp(b[i],t) end
    lighting.ClockTime,lighting.Brightness = h,mix(2)
    lighting.Ambient,lighting.OutdoorAmbient,lighting.ColorShift_Top = tint(3),tint(4),tint(5)
    mist.Color,mist.Decay,grade.TintColor = tint(6),tint(7),tint(8)
    mist.Density,mist.Haze,mist.Glare = mix(9),mix(10)+(if atLake then .36 else 0),mix(11)
    grade.Contrast,clouds.Color = mix(12)*.62,tint(13)
    grade.Saturation = -.08 - .07*math.clamp((2.55-mix(2))/1.45,0,1)
    lighting.EnvironmentSpecularScale = if atLake then .88 else mix(14)
end

skyLight = function()
    if routes then
        applySky(workspace:GetServerTimeNow())
        return
    end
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
            for lane = 0,2 do
                local x = 3072+side*(34+lane*12)
                local box = residents.box
                residents.add(motions,effects,"Disciple",x,17+lane,{
                    box(Vector3.new(x,258,-24),10,20),box(Vector3.new(x,258,18),10,20),
                    box(Vector3.new(x,258,66),10,20)})
            end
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
    if browsing() then return end
    if code==Enum.KeyCode.L then return compareLight() end
    if routes and code==Enum.KeyCode.T then
        preview = (preview+1)%(#hours+1)
        if not active then
            active = true
            mist.Parent,grade.Enabled = lighting,true
            for name,value in morning do lighting[name] = value end
        end
        skyLight()
        refresh()
        return
    end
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
        prompts.Enabled = saved.prompts
        saved.ev = lighting.ExposureCompensation
        lighting.ExposureCompensation = saved.ev+.5
        camera.FieldOfView = 55
        camera.Focus = CFrame.new(0,24,32)
        local function frame()
            local s = camera.ViewportSize
            camera.CFrame = CFrame.new(0,24,48+math.max(102,106*s.Y/math.max(1,s.X)))
        end
        frame()
        saved.resize = camera:GetPropertyChangedSignal("ViewportSize"):Connect(frame)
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
if flow then
    local function practice()
        if not view and not browsing() then flow.practice() end
    end
    local formButton=button("M1  Palm",0,nil,practice)
    formButton.AnchorPoint=Vector2.new(0,1)
    formButton.Position=UDim2.new(0,8,1,-115)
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
local front = button("V  Full view",96,Enum.KeyCode.V)
front.Position = UDim2.new(.5,96,1,-114)
refresh = function()
    front.Text = if view==Enum.KeyCode.V then "V  Return" else "V  Full view"
    tour.Position = UDim2.new(.5,-96,1,-6)
    gate.Visible = not view and not inLake() and not (player.Character and player.Character:GetAttribute("InCourt"))
    front.Visible = gate.Visible or view==Enum.KeyCode.V
    ui:SetAttribute("AtGallery",gate.Visible)
    sun.Visible = routes ~= nil or inLake() == true
    if routes then sun.Position = UDim2.new(.5,96,1,-78) end
    sun.Text = if routes then labels[preview+1] elseif dusk then "T  Dawn" else "T  Dusk"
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
    if handled or browsing() then return end
    if travelMenu then
        if key.KeyCode == Enum.KeyCode.J and not input:IsKeyDown(Enum.KeyCode.LeftShift) then
            travelMenu.Visible = not travelMenu.Visible
            return
        end
        if travelMenu.Visible then return end
    end
    if flow and key.UserInputType==Enum.UserInputType.MouseButton1 and not view then flow.practice() return end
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
    local walkers,shutters,lanterns = {},{},{}
    local river = {district=workspace:WaitForChild("RiverCourt")}
    local markers = {}
    local function guide(parent,pos,target)
        local anchor = Instance.new("Attachment")
        anchor.Parent = parent
        anchor.WorldPosition = pos
        local service = Instance.new("ProximityPrompt")
        service.ActionText = "Travel to "..stops[target].Name:sub(4)
        service.ObjectText = "Hall relay"
        service.RequiresLineOfSight = false
        service.MaxActivationDistance = 13
        service.Parent = anchor
        table.insert(services,service.Triggered:Connect(function() jump(stops[target]) end))
        table.insert(markers,anchor)
    end
    local function hallMarker(folder,x,y,z,target)
        local runner
        for _,part in folder:GetChildren() do
            if part.Name:match("^Runner") or part.Name:match("^Carpet") then
                if math.abs(part.Position.X-x)<1 then runner=part break end
            end
        end
        guide(assert(runner),Vector3.new(x,y+3,z),target)
    end
    hallMarker(river.district.Hall,-640,12,-162,12)
    local sky = lake:WaitForChild("Horizon")
    hallMarker(sky,3072,301,-211,8)
    for _,side in {-1,1} do
        hallMarker(sky,3072+side*53,301,-181,if side<0 then 10 else 11)
        hallMarker(sky,3072+side*105,328,-177,9)
    end
    local banner = Instance.new("TextLabel")
    banner.AnchorPoint = Vector2.new(.5,0)
    banner.Position = UDim2.fromScale(.5,.015)
    banner.Size = UDim2.new(.92,0,0,36)
    banner.BackgroundTransparency = 1
    banner.TextStrokeColor3 = Color3.fromRGB(12,30,39)
    banner.TextStrokeTransparency = 0
    banner.TextColor3 = Color3.fromRGB(255,226,169)
    banner.Font = Enum.Font.GothamMedium
    banner.TextSize,banner.TextWrapped,banner.Visible = 14,true,false
    banner.Parent = ui
    local untilTime = 0
    local function notice(text)
        banner.Text,banner.Visible = text,true
        untilTime = os.clock()+6
    end
    local combat=require(script.Parent.Schedule)
    local rules=require(storage:WaitForChild("Actors"))
    local sparring=nil
    local function clearLine(root,actor)
        local q=RaycastParams.new()
        q.FilterType=Enum.RaycastFilterType.Exclude
        q.FilterDescendantsInstances={root.Parent,actor.root.Parent}
        q.RespectCanCollide=true
        return not workspace:Raycast(root.Position,actor.root.Position-root.Position,q)
    end
    -- One swept box on a single anchored slab. No path jobs or per-frame queries.
    local function safeStep(d,delta)
        local a,r=d.actor,d.root
        if math.abs(r.Position.Y-d.rig.Position.Y)>1 or not clearLine(r,a) then return false end
        local params=RaycastParams.new()
        params.FilterType=Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances={r.Parent,d.rig.Parent}
        params.RespectCanCollide=true
        local base=a.point
        if not base then return false end
        local hit=workspace:Raycast(base+Vector3.yAxis*2,-Vector3.yAxis*3,params)
        if not hit or math.abs(hit.Position.Y-base.Y)>.25 or hit.Normal.Y<.999 then return false end
        local floor=hit.Instance
        if not floor:IsA("Part") or floor.Shape~=Enum.PartType.Block or not floor.Anchored then return false end
        for _,pos in {base,base+delta} do
            local p=floor.CFrame:PointToObjectSpace(pos)
            if math.abs(p.X)+2>floor.Size.X/2 or math.abs(p.Z)+2>floor.Size.Z/2 then return false end
        end
        local box=OverlapParams.new()
        box.RespectCanCollide=true
        box.MaxParts=1
        box.FilterDescendantsInstances={r.Parent,d.rig.Parent,floor}
        local center=base+delta*.5+Vector3.yAxis*3
        return #workspace:GetPartBoundsInBox(CFrame.lookAt(center,center+delta),
            Vector3.new(4,5.9,delta.Magnitude+4),box)==0
    end
    local function stopWake(d)
        if not d.wake then return end
        if d.wake.Parent then
            flow.runTrail(d.wake,nil,true)
            d.wake.Attachment0:Destroy()
            d.wake.Attachment1:Destroy()
            d.wake:Destroy()
        end
        d.wake=nil
    end
    local function startWake(d,technique)
        if not technique or game:GetService("GuiService").ReducedMotionEnabled then return end
        local wake=Instance.new("Trail")
        wake.Attachment0=Instance.new("Attachment",d.rig)
        wake.Attachment1=Instance.new("Attachment",d.rig)
        wake.Attachment1.Position=Vector3.new(0,-1,0)
        wake.Parent=d.rig
        flow.runTrail(wake,technique,false)
        d.wake=wake
    end
    flow.onPalm=function(root)
        if sparring then
            local d=sparring
            if d.root~=root or d.actor.root~=d.rig or d.actor.duty~=d.duty then return end
            local delta=d.rig.Position-root.Position
            if delta.Magnitude<=8 and delta.Magnitude>.01 and root.CFrame.LookVector:Dot(delta.Unit)>=.55
                and clearLine(root,d.actor) then
                local mode=combat.drillPalm(d,workspace:GetServerTimeNow())
                if d.done then
                    stopWake(d)
                    notice(if mode=="Plead" then "Opponent yields" elseif mode=="Dead" then "Practice won" else "Practice ended")
                    sparring=nil
                end
            end
            return
        end
        local nearest,range=nil,8
        for _,list in {walkers,motions} do
            for _,a in list do
                if a.dead or not a.root then continue end
                local d=a.root.Position-root.Position
                if d.Magnitude>range or d.Magnitude<.01 or root.CFrame.LookVector:Dot(d.Unit)<.55 then continue end
                if clearLine(root,a) then nearest,range=a,d.Magnitude end
            end
        end
        if not nearest then return end
        local d=(root.Position-nearest.root.Position)*Vector3.new(1,0,1)
        if d.Magnitude<.01 then return end
        local school=if activeTown and activeTown~=river then activeTown.district.Trade.Value else nil
        local drill,move=combat.beginDrill(rules,nearest,school,workspace:GetServerTimeNow(),d.Unit,range)
        if drill then
            drill.root,drill.rig=root,nearest.root
            sparring=drill
            notice(nearest.role.."   /   Guard   /   "..move.name)
        end
    end
    local function spar()
        local d=sparring
        local a,r=d.actor,d.root
        local now=workspace:GetServerTimeNow()
        if a.root~=d.rig or a.duty~=d.duty or not a.root:IsDescendantOf(workspace)
            or not r:IsDescendantOf(workspace) or r.Parent~=player.Character
            or not r.Parent:FindFirstChild("Humanoid") or r.Parent.Humanoid.Health<=0 then
            stopWake(d)
            combat.endDrill(d,now)
            sparring=nil
            return
        end
        if d.wake and (now>=d.nextAt or game:GetService("GuiService").ReducedMotionEnabled) then stopWake(d) end
        if now<d.nextAt then return end
        local delta=r.Position-a.root.Position
        local flat=delta*Vector3.new(1,0,1)
        local range=delta.Magnitude
        local state,move=combat.drillStep(d,now,range,if flat.Magnitude>.01 then flat.Unit else nil,
            range<=8 and clearLine(r,a),safeStep)
        if state=="Finished" then
            notice(if d.visitor.dead then "Practice lost" else "Practice ended")
            sparring=nil
        elseif state=="Pursue" then
            startWake(d,move)
            notice(if move then move.name else "Closing distance")
        elseif state=="Contact" then
            flow.contact(r.Position,Color3.fromRGB(100,218,255),.8,true)
            notice(move.name.."   /   Practice HP "..d.visitor.hp)
        elseif state=="Guard" then notice("Guard   /   "..move.name)
        elseif state=="Evaded" then notice("Counter avoided")
        elseif state=="Search" and d.last~="Search" then notice("Searching for opponent") end
        d.last=state
    end
    local herbStudy = require(script.Parent:WaitForChild("HerbStudy"))
    local journal=banner:Clone()
    journal.Name="SectJournal"
    journal.Position=UDim2.new(.5,0,0,48)
    journal.Size=UDim2.new(.78,0,0,56)
    journal.Parent=ui
    local dutyLinks={}
    local function refreshJournal()
        journal.Visible=activeTown==towns[1]
        if journal.Visible then
            journal.Text=player:GetAttribute("SectJournal") or "West hall / Missions     East hall / Herbs     Southwest / Lodges"
            local lines={}
            for _,actor in walkers do
                local duty=actor.duty
                if duty then table.insert(lines,duty.name.." ("..duty.points..")") end
            end
            local stock=towns[1].floor:GetAttribute("Apothecary")
            journal.Text=journal.Text.."\n"..(stock or table.concat(lines,"     "))
        end
    end
    table.insert(services,player:GetAttributeChangedSignal("SectJournal"):Connect(refreshJournal))
    local function follow(actor,slot,home,floor)
        local key="Duty"..slot
        local function changed()
            local data=floor:GetAttribute(key)
            if not data then return end
            residents.assign(actor,game:GetService("HttpService"):JSONDecode(data),home)
            refreshJournal()
        end
        table.insert(dutyLinks,floor:GetAttributeChangedSignal(key):Connect(changed))
        changed()
    end
    local function clearTown()
        journal.Visible=false
        for _,link in dutyLinks do link:Disconnect() end
        table.clear(dutyLinks)
        for part,state in shutters do
            state.connection:Disconnect()
            if state.motion then state.motion:Cancel() state.motion:Destroy() end
            part.CFrame = state.home
            part.Service.ActionText = "Raise shutter"
        end
        table.clear(shutters)
        for part,frame in lanterns do part.CFrame = frame end
        table.clear(lanterns)
        if detail then detail:Destroy() end
        table.clear(walkers)
        detail,activeTown,started = nil,nil,nil
        banner.Visible = false
    end
    -- The arrival faces north. Build the foreground, threshold and far
    -- silhouettes together, once per active town. Nothing owns a timer.
    local function frameCourt(parent,home,trade)
        local ink,gold,stone = "263b43","b29564","56626a"
        local silk = ({TempleGong="853e38",BronzeUrn="365960",TeaCounter="406253",
            SpiceBins="955339",WaterTrough="544c67"})[trade]
        local collision={
            Stele="solid",Foot="solid",Pine="solid",Eave="solid",Roof="solid",Tier="solid",
            Light="solid",Finial="solid",Lintel="solid",Rim="solid",
            Paving="surface",Joint="surface",Way="surface",Jade="surface",Fillet="surface",
            Edge="surface",Lozenge="surface",Heart="surface",Eye="surface",Seal="surface",
            Silk="trim",Hem="trim",Knot="trim",Tassel="trim",Tip="trim",Script="trim",Bough="foliage",
        }
        local function piece(name,x,y,z,w,h,d,color,material,yaw,roll)
            local p = Instance.new("Part")
            p.Name,p.Anchored = name,true
            local solid = assert(collision[name],"Missing court collision policy for "..name)=="solid"
            p.CanCollide,p.CanTouch,p.CanQuery,p.CastShadow = solid,false,solid,false
            p.Size,p.Color,p.Material = Vector3.new(w,h,d),Color3.fromHex(color),material
            p.CFrame = CFrame.new(home+Vector3.new(x,y,z))*CFrame.Angles(0,yaw or 0,roll or 0)
            if name=="Bough" then
                local mesh = Instance.new("SpecialMesh")
                mesh.MeshType,mesh.Parent = Enum.MeshType.Sphere,p
            end
            p.Parent = parent
        end
        local marble,metal,slate = Enum.Material.Marble,Enum.Material.Metal,Enum.Material.Slate
        -- Cool flagstones, a processional spine and a broken rhythm of seals.
        for i=-4,4 do
            piece("Paving",i*36,.006,0,36,.05,322,if i%2==0 then "78888c" else "677c83",slate)
        end
        for i=-7,7 do piece("Joint",0,.022,i*21,322,.05,.32,ink,slate) end
        piece("Way",0,.035,-33,23,.05,386,ink,marble)
        piece("Jade",0,.044,-33,17,.05,386,stone,marble)
        for _,side in {-1,1} do
            piece("Fillet",side*9,.05,-33,.65,.05,386,gold,metal)
            piece("Edge",side*11,.05,-33,.2,.05,386,gold,metal)
        end
        for i=-5,4 do
            local z = 54+18*i
            piece("Lozenge",0,.053,z,7,.05,7,ink,marble,math.pi/4)
            piece("Heart",0,.065,z,5.5,.05,5.5,gold,metal,math.pi/4)
            piece("Eye",0,.074,z,4,.05,4,silk,marble,math.pi/4)
        end
        for i=0,11 do
            local a = math.pi*i/6
            for j,r in {29,34} do
                piece("Seal",r*math.sin(a),.072,6+r*math.cos(a),r*.511,.05,if j==1 then 3 else 1,
                    if j==1 then ink else gold,metal,a)
            end
        end
        for _,side in {-1,1} do
            -- Paired standards outside the fighting square. Leave the tablet clear.
            for j=0,1 do
                local x,h = side*(58+13*j),32-8*j
                piece("Silk",x,47-h/2,-178,10,h,1,silk,Enum.Material.Fabric)
                piece("Hem",x,49-h,-177,10,1,1,gold,metal)
                piece("Knot",x,39,-177,5,5,1,gold,metal,0,math.pi/4)
                piece("Tassel",x,44-h,-178,1,7,1,gold,metal)
            end
            piece("Lintel",side*53,48,-176,108,1,2,gold,metal)
            piece("Eave",side*105,54,-186,46,4,19,ink,slate,0,side*.22)
            piece("Tip",side*105,52,-176,46,1,1,gold,metal,0,side*.22)
            -- Lift the eye on either side of the lower gate roof.
            local x = side*160
            local rise = 43+((home.X+side*17)%13)
            piece("Stele",x,rise/2,-225,13,rise,13,ink,slate)
            piece("Script",x,rise/2,-218,4,rise-8,1,gold,metal)
            for j=0,1 do
                local y = rise+16*j
                piece("Light",x,y+5,-225,12,10,12,"dfae74",Enum.Material.Neon)
                piece("Rim",x,y+10,-225,30-6*j,1,28-6*j,gold,metal)
                piece("Roof",x,y+12,-225,33-6*j,3,30-6*j,ink,slate)
                piece("Tier",x,y+15,-225,21-6*j,3,18-6*j,ink,slate)
            end
            piece("Finial",x,rise+35,-225,3,11,3,gold,metal)
            for j=0,1 do
                local x,z,h = side*(120+j*26),-185-j*24,25+10*j+(home.X+j*13+side*5)%14
                piece("Foot",x,4,z,24,10,22,ink,slate,.5,.17)
                piece("Pine",x,h/2,z,4,h,4,"4a352b",Enum.Material.Wood,0,-side*.15)
                for k=0,2 do
                    local offset = if k==1 then -4 else 8
                    piece("Bough",x+side*offset,h-k*6,z,28+k*6,11,24,
                        if k==0 then "398077" else "154741",Enum.Material.Grass,k*.7,side*.13)
                end
            end
        end
    end
    local function enter(t)
        activeTown = t
        detail = Instance.new("Folder")
        if t==river then
            detail.Name = "RiverLife"
            for _,bank in {"NearEast","NearWest","EastBank","WestBank"} do
                for _,part in t.district[bank]:GetChildren() do
                    if not part.Name:match("^ServingHatch") then continue end
                    local state = {home=part.CFrame,open=false}
                    shutters[part] = state
                    local prompt = part.Service
                    state.connection = prompt.Triggered:Connect(function()
                        if state.motion then state.motion:Cancel() state.motion:Destroy() end
                        state.open = not state.open
                        prompt.ActionText = if state.open then "Lower shutter" else "Raise shutter"
                        state.motion = tweens:Create(part,TweenInfo.new(.55),
                            {CFrame=state.home+Vector3.new(0,if state.open then 5 else 0,0)})
                        state.motion:Play()
                    end)
                    local x,z = part.Position.X-11,part.Position.Z
                    local sign = if z>100 then -1 else 1
                    local box = residents.box
                    residents.add(walkers,detail,"Keeper",1000+math.floor(x+800)+z*10,10,{
                        box(Vector3.new(x,0,z+sign*3),4,8),
                        box(Vector3.new(x-7,0,z+sign*24),6,2),
                        box(Vector3.new(x+10,0,z+sign*24),6,2)},z+sign*24,2)
                end
            end
            detail.Parent = workspace
            notice("Canal shops   /   Raise shutters at the counters")
            return
        end
        detail.Name = "PeakLife"
        for _,part in t.district:GetChildren() do
            if part.Name:match("^Lantern") then lanterns[part] = part.CFrame end
        end
        local home = t.floor.Position+Vector3.new(0,6,0)
        if t==towns[1] then
            herbStudy(t.floor,home,detail,dutyLinks)
            table.insert(dutyLinks,t.floor:GetAttributeChangedSignal("Apothecary"):Connect(refreshJournal))
        end
        frameCourt(detail,home,t.district.Trade.Value)
        for _,side in {-1,1} do
            for j=0,2 do
                for k,key in {"RestBench",t.district.Trade.Value,"RibbonPillar"} do
                    local prop = workspace.Exhibits[key]:Clone()
                    for _,p in prop:GetDescendants() do
                        if p:IsA("BasePart") then
                            p.CanTouch = false
                        end
                    end
                    prop:ScaleTo(1.4)
                    prop:PivotTo(CFrame.new(home+Vector3.new(side*(187+93*j+15*(k-2)),0,331))*CFrame.Angles(0,math.pi,0))
                    prop.Parent = detail
                end
            end
            local function area(x,z,w,d)
                return residents.box(home+Vector3.new(side*x,0,z),w,d)
            end
            local function add(n,role,seconds,zones,gate,width)
                local seed = math.floor(home.X)*20+n+(if side>0 then 8 else 0)
                residents.add(walkers,detail,role,seed,seconds,zones,gate and (home.Z+gate),width)
                if t==towns[1] and side==-1 and n<=2 then
                    follow(walkers[#walkers],n,home,t.floor)
                end
            end
            local lodges = {area(187,303,14,29),area(280,303,14,29),area(373,303,14,29)}
            for n=1,3 do add(n,"Disciple",31+n,lodges,245,44) end
            for n=4,5 do
                add(n,"Guard",25+n,{area(204,148,46,40),area(204,18,46,70),area(204,-126,46,44)})
            end
            for n=6,7 do
                add(n,"Disciple",13+n,{area(310,-239,52,10),area(310,-158,48,42),area(310,-94,56,30)})
            end
            local leader = if home.X==1400 and side==1 then "Master" else "Elder"
            add(8,leader,14,{area(45,-202,36,18),area(49,-251,30,20),area(20,-261,18,12)})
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
    -- Four low banks per occupied district. Avoid placing particles at the camera.
    local wind=windField(workspace)
    -- One local, unshadowed key for the nearest exhibit. The arrival
    -- point is ten studs in front of its pivot. Keep the sky and lake intact.
    local socket
    local function exhibitLight(body,hour)
        local target
        local displays = body and active and (hour>=20 or hour<5) and workspace:FindFirstChild("Exhibits")
        if displays then
            local eye = body.Position
            local nearest = 16
            for _,model in displays:GetChildren() do
                local pivot = model.PrimaryPart
                if not pivot then continue end
                local distance = (pivot.Position-eye).Magnitude
                if distance < nearest then
                    nearest,target = distance,pivot
                end
            end
        end
        if socket then
            if target and socket.Parent==target then return end
            socket:Destroy()
            socket = nil
        end
        if not target then return end
        socket = Instance.new("Attachment")
        socket.Name = "ExhibitKey"
        socket.Archivable = false
        socket.Position = target.CFrame:VectorToObjectSpace(Vector3.new(-2,7,5))
        local key = Instance.new("PointLight")
        key.Color = Color3.fromRGB(255,222,176)
        key.Range,key.Brightness,key.Shadows = 18,1.8,false
        key.Parent = socket
        socket.Parent = target
    end
    local litFestival
    local lamps = {}
    local function gateLights(body)
        local festival
        local hour = lighting.ClockTime
        exhibitLight(body,hour)
        if body and active and (hour>=17 or hour<7) and (body.Position-Vector3.new(0,8,47)).Magnitude<115 then
            local gate = workspace:FindFirstChild("Assembly")
            festival = gate and gate:FindFirstChild("Festival")
        end
        if litFestival==festival then return end
        for _,light in lamps do light:Destroy() end
        table.clear(lamps)
        litFestival = festival
        if not festival then return end
        for _,part in festival:GetChildren() do
            if part.Name:match("^Silk%d") and math.abs(part.Position.X)==13 then
                local glow = Instance.new("PointLight")
                glow.Color = Color3.fromRGB(255,153,67)
                glow.Range,glow.Brightness,glow.Shadows = 21,2.6,false
                glow.Parent = part
                table.insert(lamps,glow)
            end
        end
    end
    local function haze(body)
        gateLights(body)
        if not body then wind(nil) return end
        local eye=body.Position
        local base=if atLake then 258 elseif activeTown and activeTown~=river then activeTown.floor.Position.Y+6
            elseif activeTown==river or math.abs(eye.X)<330 and math.abs(eye.Z)<760 then 0
            else math.floor(eye.Y/64)*64
        wind(eye,base)
    end
    local skyElapsed = 0
    local ranks = {}
    local function clearRanks()
        for _,actor in ranks do
            if actor.root then actor.root.Parent:Destroy() end
        end
        table.clear(ranks)
    end
    local elapsed = 0
    local heartbeat = game:GetService("RunService").Heartbeat:Connect(function(dt)
        elapsed += dt
        skyElapsed += dt
        cloudsStep(dt)
        local camera = workspace.CurrentCamera
        if sparring then spar() end
        if camera and (#walkers>0 or #ranks>0) then
            residents.step(if #ranks>0 then ranks else walkers,camera.CFrame,workspace:GetServerTimeNow())
        end
        if elapsed < (if activeTown or #ranks>0 then 1/20 else .25) then return end
        elapsed = 0
        local body = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        local selected
        if body then
            local offset = body.Position-Vector3.new(-640,0,0)
            if math.abs(offset.X)<185 and math.abs(offset.Z)<265 and math.abs(offset.Y)<100 then selected=river end
            for _,t in towns do
                local p = body.Position-t.floor.Position
                if (math.abs(p.X)<460 and math.abs(p.Z)<430 and math.abs(p.Y)<200)
                    or (t==towns[1] and p.X>=-700 and p.X<0 and math.abs(p.Z)<60 and math.abs(p.Y)<80) then
                    selected=t break
                end
            end
        end
        if view==Enum.KeyCode.G and assembly.Parent==court then
            selected = nil
            if #ranks==0 then
                for _,side in {-1,1} do
                    for i=1,6 do
                        local a = Vector3.new(1400+side*(38+i*6),176,-4197)
                        local box = residents.box
                        residents.add(ranks,assembly,"Disciple",20+side*i,6,{
                            box(a,2,4),box(a-Vector3.new(0,0,8),2,4),box(a-Vector3.new(0,0,16),2,4)})
                    end
                end
            end
        elseif #ranks>0 then clearRanks() end
        if selected ~= activeTown then
            clearTown()
            if selected then enter(selected) end
        end
        if skyElapsed>=.25 then
            skyElapsed = 0
            if active and preview==0 then skyLight() end
            flow.weather(active)
            haze(body)
        end
        if not selected then return end
        local now = os.clock()
        if now>untilTime then
            banner.Visible = started ~= nil
            if started then banner.Text = string.format("East hall   /   %.1f s",now-started) end
        end
        local clock = workspace:GetServerTimeNow()
        for part,frame in lanterns do
            if (body.Position-frame.Position).Magnitude<210 then
                part.CFrame = frame*CFrame.new(0,5.5,0)*CFrame.Angles(0,0,.12*math.sin(clock*1.7+frame.X))*CFrame.new(0,-5.5,0)
            end
        end
    end)
    table.insert(services,player.CharacterRemoving:Connect(function() clearTown() haze(nil) end))
    script.Destroying:Connect(function()
        heartbeat:Disconnect()
        for _,connection in services do connection:Disconnect() end
        clearTown()
        clearActivity()
        for _,marker in markers do marker:Destroy() end
        clearRanks()
        if sparring then stopWake(sparring) end
        flow.onPalm=nil
        setLayer(nil)
        flow.close()
        haze(nil)
        residents.close()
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
    local motion = {gap=0,far=0,burst=0,created=0}
    if residents then residents.profile = motion end
    local over33 = 0
    run.PreRender:Connect(function(dt)
        local bin = math.clamp(math.ceil(dt*2000),1,#bins)
        bins[bin] += 1
        elapsed += dt
        frames += 1
        peak = math.max(peak,dt)
        if dt > 1/30 then over33 += 1 end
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
            if residents then
                print(string.format("Motion over33ms=%d farSteps=%d maxGapMs=%.1f maxStepMs=%.2f rigs=%d",
                    over33,motion.far,motion.gap*1000,motion.burst*1000,motion.created))
            end
            print(string.format("Kit client %.1fs frames=%d p50Ms=%.1f p95Ms=%.1f over50ms=%d maxMs=%.1f instances=%d heapKB=%.0f processMB=%.1f",
                elapsed,frames,percentile(.5),percentile(.95),slow,peak*1000,
                stats.InstanceCount,gcinfo(),stats:GetTotalMemoryUsageMb()))
        else
            print("Kit client excluded. Focus the viewport for a full window.")
        end
        motion.gap,motion.far,motion.burst,motion.created,over33 = 0,0,0,0,0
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
        if not focused or handled or testing or browsing() then return end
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
