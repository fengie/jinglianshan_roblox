-- Client presentation only. No hit detection, rewards or remote traffic.
local Flow={}
local function weight(drop)
    if drop<5 then return 0 end
    return math.clamp(.32+(drop-5)/27,.32,1)
end
local function spend(b,now,distance)
    if distance>150 then return false end
    b.left=math.min(3,b.left+(now-b.time)*5)
    b.time=now
    if b.left<1 then return false end
    b.left-=1
    return true
end
local function form(t)
    -- Gather, snap through contact, recover.
    if t<.18 then return -math.sin(t/.18*1.57)*.5 end
    if t<.31 then return -.5+1.5*(t-.18)/.13 end
    return math.max(0,1-(t-.31)/.36)^2
end
-- Runtime
local run=game:GetService("RunService")
local gui=game:GetService("GuiService")
local player=game.Players.LocalPlayer
local tween=game:GetService("TweenService")
local scene=Instance.new("Folder")
scene.Name="LocalEffects"
scene.Parent=workspace
local budget={left=3,time=os.clock()}
local pool={}
local slot=0
local function emitter(part,texture)
    local e=Instance.new("ParticleEmitter")
    e.Enabled=false
    e.Texture="rbxasset://textures/particles/"..texture
    e.SpreadAngle=Vector2.new(180,180)
    e.Transparency=NumberSequence.new(.12,1)
    e.Parent=part
    return e
end
local function make()
    local p=Instance.new("Part")
    p.Name="Contact"
    p.Anchored,p.Transparency,p.CastShadow=true,1,false
    p.CanCollide,p.CanQuery,p.CanTouch=false,false,false
    p.Size=Vector3.one*.2
    p.Parent=scene
    local dust=emitter(p,"smoke_main.dds")
    dust.Lifetime=NumberRange.new(.35,.65)
    dust.Transparency=NumberSequence.new(.54,1)
    dust.RotSpeed=NumberRange.new(-95,95)
    dust.Drag=4
    dust.Acceleration=Vector3.new(3,3,0)
    local spark=emitter(p,"SquareParticle.png")
    spark.Lifetime=NumberRange.new(.13,.27)
    spark.Speed=NumberRange.new(12,27)
    spark.Orientation=Enum.ParticleOrientation.VelocityParallel
    spark.Size=NumberSequence.new(.27,0)
    spark.Squash=NumberSequence.new(1.6)
    spark.LightEmission=1
    spark.Acceleration=Vector3.new(0,-32,0)
    local wave=emitter(p,"explosion01_shockwave_main.dds")
    wave.Speed=NumberRange.new(0)
    wave.Lifetime=NumberRange.new(.24)
    wave.LightEmission=.9
    local light=Instance.new("PointLight")
    light.Shadows,light.Range,light.Brightness=false,11,0
    light.Parent=p
    local fade=tween:Create(light,TweenInfo.new(.18),{Brightness=0})
    local sound=Instance.new("Sound")
    sound.SoundId="rbxasset://sounds/action_jump_land.mp3"
    sound.RollOffMaxDistance=56
    sound.Parent=p
    return {p,dust,spark,wave,light,fade,sound}
end
function Flow.contact(pos,tint,strength,strike)
    local camera=workspace.CurrentCamera
    if not camera or not spend(budget,os.clock(),(camera.CFrame.Position-pos).Magnitude) then return end
    slot=slot%3+1
    pool[slot]=pool[slot] or make()
    local p,dust,spark,wave,light,fade,sound=unpack(pool[slot])
    p.Position=pos
    local reduced=gui.ReducedMotionEnabled
    if strike then
        spark.Color=ColorSequence.new(Color3.fromRGB(255,238,168),tint)
        wave.Color=ColorSequence.new(tint)
        wave.Size=NumberSequence.new(.6,7*strength)
        spark:Emit(if reduced then 3 else 12)
        if not reduced then
            wave:Emit(1)
            light.Color,light.Brightness=tint,2*strength
            fade:Play()
        end
    else
        dust.Color=ColorSequence.new(tint:Lerp(Color3.new(1,1,1),.22))
        dust.Size=NumberSequence.new(.6,1+strength*3)
        dust.Speed=NumberRange.new(5,10+strength*16)
        dust:Emit(if reduced then 2 else math.ceil(12*strength))
    end
    sound.Volume=.12+.35*strength
    sound.PlaybackSpeed=if strike then 1.45 else 1.05-strength*.38
    sound:Play()
end

function Flow.start()
    local links={}
    local function listen(signal,callback)
        table.insert(links,signal:Connect(callback))
    end
    local avatar,root,human,trail,shoulder,waist,fall,air
    local pose,landing,swing
    local tails={}
    local function restore()
        if pose then
            for joint,pair in pose do
                if joint.Parent and joint.Transform==pair[2] then joint.Transform=pair[1] end
            end
            table.clear(pose)
        end
    end
    local function clear()
        restore()
        if air then air:Disconnect() air=nil end
        if trail then
            for _,tip in tails do tip:Destroy() end
            table.clear(tails)
            trail:Destroy()
        end
        avatar,root,human,trail,shoulder,waist,pose,fall,swing,landing=nil,nil,nil,nil,nil,nil,nil,nil,nil,nil
    end
    local function attach(char)
        clear()
        avatar=char
        local h=char:WaitForChild("Humanoid",8)
        local r=char:WaitForChild("HumanoidRootPart",8)
        if avatar~=char or not h or not r or not char.Parent then return end
        human,root=h,r
        local hand=char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm") or root
        shoulder=char:FindFirstChild("RightShoulder",true) or char:FindFirstChild("Right Shoulder",true)
        waist=char:FindFirstChild("Waist",true) or char:FindFirstChild("RootJoint",true)
        trail=Instance.new("Trail")
        trail.Attachment0=Instance.new("Attachment",hand)
        trail.Attachment1=Instance.new("Attachment",hand)
        trail.Attachment0.Position=Vector3.new(0,-hand.Size.Y*.5,0)
        trail.Attachment1.Position=trail.Attachment0.Position-Vector3.yAxis*.9
        tails={trail.Attachment0,trail.Attachment1}
        trail.Lifetime,trail.Enabled,trail.LightEmission=.15,false,.8
        trail.Transparency=NumberSequence.new(.18,1)
        trail.Color=ColorSequence.new(Color3.fromHex("fff2bd"),Color3.fromHex("41dfca"))
        trail.Parent=hand
        air=h.StateChanged:Connect(function(_,state)
            if state==Enum.HumanoidStateType.Freefall then
                fall={top=r.Position.Y,last=r.Position}
            elseif state==Enum.HumanoidStateType.Landed and fall then
                local power=weight(fall.top-r.Position.Y)
                local valid=(fall.last-r.Position).Magnitude<16
                fall=nil
                if power==0 or not valid or h.Health<=0 then return end
                local params=RaycastParams.new()
                params.FilterDescendantsInstances={char}
                local hit=workspace:Raycast(r.Position,-Vector3.yAxis*8,params)
                if hit and hit.Material~=Enum.Material.Water then
                    landing={os.clock(),power}
                    Flow.contact(hit.Position+hit.Normal*.27,if hit.Instance==workspace.Terrain then workspace.Terrain:GetMaterialColor(hit.Material) else hit.Instance.Color,power,false)
                end
            else fall=nil end
            if not swing then trail.Enabled=false end
        end)
    end
    function Flow.practice()
        if not root or not trail or swing or human.Health<=0 or human.Sit then return end
        swing={os.clock(),false}
    end
    local function bend(joint,x,y,z)
        if joint and (joint:IsA("Motor6D") or joint:IsA("AnimationConstraint")) then
            local prev=joint.Transform
            joint.Transform=prev*CFrame.Angles(x,y,z)
            pose[joint]={prev,joint.Transform}
        end
    end
    listen(run.PreAnimation,function() if pose and next(pose) then restore() end end)
    listen(run.PreSimulation,function()
        if not root or not trail then return end
        if fall then
            local p=root.Position
            if (p-fall.last).Magnitude>16 then fall=nil
            else fall.top,fall.last=math.max(p.Y,fall.top),p end
            if not swing then
                local fast=fall~=nil and root.AssemblyLinearVelocity.Magnitude>43 and not gui.ReducedMotionEnabled
                if fast~=trail.Enabled then trail.Enabled=fast end
            end
        end
        if not swing and not landing then return end
        pose=pose or {}
        local now=os.clock()
        local dip=0
        if landing then
            dip=landing[2]*math.max(0,1-(now-landing[1])/.32)^2
            if dip==0 then landing=nil end
        end
        local a=0
        if swing then
            local t=now-swing[1]
            a=form(t)
            trail.Enabled=t>=.15 and t<.41 and not gui.ReducedMotionEnabled
            if t>=.31 and not swing[2] then
                swing[2]=true
                Flow.contact(root.Position+root.CFrame.LookVector*3,Color3.fromHex("6ffae1"),1,true)
            end
            if t>=.67 then swing=nil end
        end
        bend(waist,-dip*.54-a*.17,a*.68,0)
        if human.RigType==Enum.HumanoidRigType.R15 then
            bend(shoulder,a*1.72+dip*.4,0,a*.28)
        else bend(shoulder,0,0,a*1.7+dip*.4) end
    end)
    listen(player.CharacterRemoving,function(char) if char==avatar then clear() end end)
    listen(player.CharacterAdded,attach)
    if player.Character then task.spawn(attach,player.Character) end

    local wind=workspace.GlobalWind
    local shafts=Instance.new("SunRaysEffect")
    shafts.Name,shafts.Spread,shafts.Intensity="PeakRays",.79,.055
    shafts.Parent=game.Lighting
    local glow=Instance.new("BloomEffect")
    glow.Name,glow.Size,glow.Threshold,glow.Intensity="LanternBloom",23,1.45,.26
    glow.Parent=game.Lighting
    local drift={}
    local layer
    function Flow.weather(folder,lit)
        if shafts.Enabled~=lit then shafts.Enabled,glow.Enabled=lit,lit end
        if gui.ReducedMotionEnabled then folder=nil end
        if layer==folder then return end
        for mesh,item in drift do
            item[1]:Cancel()
            item[1]:Destroy()
            if mesh.Parent then mesh.Offset=item[2] end
        end
        table.clear(drift)
        layer=folder
        workspace.GlobalWind=if folder then Vector3.new(14,0,4) else wind
        if not folder then return end
        for _,part in folder:GetChildren() do
            local mesh=part:FindFirstChild("Contour")
            if mesh and mesh:IsA("SpecialMesh") then
                local size=math.clamp(mesh.Scale.X*.21,5,30)
                local motion=tween:Create(mesh,TweenInfo.new(8+math.abs(part.Position.Z)%7,
                    Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),
                    {Offset=mesh.Offset+Vector3.new(size,1.8,size*.26)})
                drift[mesh]={motion,mesh.Offset}
                motion:Play()
            end
        end
    end
    function Flow.close()
        for _,link in links do link:Disconnect() end
        clear()
        Flow.weather(nil,false)
        glow:Destroy()
        shafts:Destroy()
        scene:Destroy()
    end
end
return Flow
