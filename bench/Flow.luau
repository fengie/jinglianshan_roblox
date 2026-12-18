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
-- The second press commits immediately. Releasing the first is mandatory.
local function press(taps,key,now)
    local pair=taps.key==key and taps.up and now-taps.at<=.27
    taps.key,taps.at,taps.up=key,now,false
    if pair then taps.key=nil end
    return pair
end
-- Commit two thirds of the step in 120 ms, then catch the body.
local duration=.30
local function distance(t)
    t=math.clamp(t,0,duration)
    if t<.12 then return 400*t end
    return 48+24*(1-((duration-t)/.18)^3)
end
-- Clips return additive R6 joint rotations in radians at normalized progress.
local dashClips={
    forward=function(progress)
        local a=math.sin(math.pi*progress)^.55
        return {waist={-.55*a,0,0},rightShoulder={-.72*a,0,-.16*a},
            leftShoulder={.62*a,0,.16*a},rightHip={.56*a,0,0},leftHip={-.42*a,0,0}}
    end,
    side=function(progress,side)
        local a=math.sin(math.pi*progress)^.55
        local lead=if side>0 then "right" else "left"
        local follow=if side>0 then "left" else "right"
        return {waist={.16*a,.34*a*side,-.52*a*side},
            [lead.."Shoulder"]={-.48*a,0,-.64*a*side},
            [follow.."Shoulder"]={.50*a,0,.22*a*side},
            [lead.."Hip"]={-.52*a,0,.25*a*side},[follow.."Hip"]={.45*a,0,0}}
    end,
    back=function(progress)
        local a=math.sin(math.pi*progress)^.55
        return {waist={.48*a,0,0},rightShoulder={-.76*a,0,-.31*a},
            leftShoulder={-.76*a,0,.31*a},rightHip={-.55*a,0,0},leftHip={-.35*a,0,0}}
    end,
}
-- A cloud fades out before recycling upstream. Never reverse the wind.
function Flow.edgeFade(progress)
    return math.clamp(1-math.min(progress,1-progress)*6,0,1)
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

function Flow.start(blocked,dashSkin)
    local links={}
    local function listen(signal,callback)
        table.insert(links,signal:Connect(callback))
    end
    local avatar,root,human,trail,shoulder,waist,fall,air
    local pose,landing,swing
    local joints
    local tails={}
    local function restore()
        if pose then
            for joint,pair in pose do
                if joint.Parent and joint.Transform==pair[2] then joint.Transform=pair[1] end
            end
            table.clear(pose)
        end
    end
    local bend
    local input=game:GetService("UserInputService")
    local directions={
        [Enum.KeyCode.W]=Vector2.new(0,1),[Enum.KeyCode.S]=Vector2.new(0,-1),
        [Enum.KeyCode.A]=Vector2.new(-1,0),[Enum.KeyCode.D]=Vector2.new(1,0),
    }
    local taps,ready={},0
    local dash,rush,query,wake
    local function cancel()
        if not dash then return end
        wake.Enabled=false
        trail.Enabled=false
        rush:Stop()
        dash=nil
        if root.Parent and not root.Anchored and not human.Sit and human.Health>0 then
            local v=root.AssemblyLinearVelocity
            local walk=human.MoveDirection*human.WalkSpeed
            root.AssemblyLinearVelocity=Vector3.new(walk.X,v.Y,walk.Z)
        end
    end
    local state=Enum.HumanoidStateType
    local allowed={[state.Running]=true,[state.Landed]=true,[state.Jumping]=true,[state.Freefall]=true}
    local airborne,airDashUsed=false,false
    local function inAir()
        local motion=human:GetState()
        return motion==state.Jumping or motion==state.Freefall or human.FloorMaterial==Enum.Material.Air
    end
    local function updateAirDash()
        if inAir() then
            airborne=true
        elseif airborne and human.Health>0 and not human.Sit and not human.PlatformStand and not root.Anchored then
            local support=workspace:Raycast(root.Position,-Vector3.yAxis*4,query)
            if support and support.Normal.Y>=.65 and support.Material~=Enum.Material.Water then
                airborne,airDashUsed=false,false
            end
        end
    end
    local function canMove()
        return root and root.Parent and not root.Anchored and human.Health>0
            and not human.Sit and not human.PlatformStand and not blocked()
            and not input:GetFocusedTextBox() and allowed[human:GetState()]
    end
    local function puff(scale)
        if human.FloorMaterial==Enum.Material.Air then return end
        local hit=workspace:Raycast(root.Position,-Vector3.yAxis*6,query)
        if hit and hit.Material~=Enum.Material.Water then
            Flow.contact(hit.Position+hit.Normal*.24,if hit.Instance==workspace.Terrain then workspace.Terrain:GetMaterialColor(hit.Material) else hit.Instance.Color,scale,false)
            return hit.Distance
        end
    end
    local held,extra,climb=false,true,0
    local function wall()
        local dir=human.MoveDirection
        if dir.Magnitude<.5 then return nil end
        local hit=workspace:Raycast(root.Position,dir.Unit*3,query)
        if hit and math.abs(hit.Normal.Y)<.12 and hit.Normal:Dot(dir)<-.65
            and hit.Instance.Anchored then return hit end
        return nil
    end
    local function leap()
        if not canMove() or gui.MenuIsOpen then return end
        held=true
        if not extra or human.FloorMaterial~=Enum.Material.Air or human:GetState()~=state.Freefall then return end
        if not dash and climb<.65 and wall() then return end
        extra=false
        local dir=human.MoveDirection
        local v=root.AssemblyLinearVelocity
        local planar=if dash or dir.Magnitude<.1 then Vector3.new(v.X,0,v.Z) else dir.Unit*28
        root.AssemblyLinearVelocity=planar+Vector3.yAxis*56
        Flow.contact(root.Position-Vector3.yAxis*2,Color3.fromHex("74e7df"),.72,true)
    end
    local function ascend(dt)
        if not held or climb>=.65 or not canMove() or gui.MenuIsOpen
            or human.FloorMaterial~=Enum.Material.Air or dt>.1 then return end
        local hit=wall()
        if not hit then return end
        if climb==0 then Flow.contact(hit.Position,Color3.fromHex("ffe2a0"),.6,true) end
        climb+=dt
        root.AssemblyLinearVelocity=Vector3.yAxis*44-hit.Normal*5
        pose=pose or {}
        bend(waist,-.24,0,0)
        bend(shoulder,1.8+.6*math.sin(climb*21),0,0)
    end
    listen(input.WindowFocusReleased,function() held=false taps.key=nil cancel() end)
    listen(input.InputEnded,function(key)
        if key.KeyCode==Enum.KeyCode.Space then held=false end
        if taps.key==key.KeyCode then taps.up=true end
    end)
    listen(input.InputBegan,function(key,handled)
        local k=key.KeyCode
        if k==Enum.KeyCode.Space then leap() return end
        local axis=directions[k]
        if not axis then return end
        local now=os.clock()
        if handled or dash or swing or not canMove() or now<ready then taps.key=nil return end
        updateAirDash()
        local airStart=inAir()
        if airStart and airDashUsed then taps.key=nil return end
        if not press(taps,k,now) then return end
        local camera=workspace.CurrentCamera
        if not camera then return end
        local right=camera.CFrame.RightVector*Vector3.new(1,0,1)
        if right.Magnitude<.01 then return end
        right=right.Unit
        local dir=right*axis.X+Vector3.yAxis:Cross(right)*axis.Y
        local direction=if axis.Y>0 then "forward" elseif axis.Y<0 then "back" else "side"
        local clip=dashSkin and dashSkin[direction] or dashClips[direction]
        ready=now+.55
        if airStart then airDashUsed=true end
        dash={t=0,dir=dir,last=root.Position,clip=clip,side=axis.X}
        landing=nil
        rush:Play()
        Flow.contact(root.Position,Color3.fromHex("74e7df"),.82,true)
        dash.gap=puff(.5)
        if not dash.gap and human:GetState()~=state.Jumping and math.abs(root.AssemblyLinearVelocity.Y)<5 then
            local ground=workspace:Raycast(root.Position,-Vector3.yAxis*3.2,query)
            if ground and ground.Normal.Y>.95 and ground.Normal.Y<.999 then dash.gap=ground.Distance end
        end
    end)
    local function plant(blockedStep)
        cancel()
        if human.FloorMaterial~=Enum.Material.Air then
            landing={os.clock(),if blockedStep then 1 else .78}
            puff(landing[2])
        else
            Flow.contact(root.Position,Color3.fromHex("ffe2a0"),.55,true)
        end
    end
    local function step(dt)
        if not canMove() or (root.Position-dash.last).Magnitude>math.max(16,(dash.advance or 0)+9) or dt>.10 then cancel() return end
        if dt<=0 then return end
        local t=dash.t
        local dir=dash.dir
        local delta=distance(t+dt)-distance(t)
        if dash.stop or delta<.01 or t>=duration then plant(dash.stop) return end
        local vy=root.AssemblyLinearVelocity.Y
        if human.Jump or human:GetState()==state.Jumping then dash.gap=nil end
        dash.deck=nil
        local dy=0
        if dash.gap then
            -- A brief loss of foot contact on a descent is not a jump.
            local floor=workspace:Raycast(root.Position+dir*delta+Vector3.yAxis*4,-Vector3.yAxis*14,query)
            local rise=if floor then dash.gap+4-floor.Distance else math.huge
            if floor and floor.Normal.Y>.95 and math.abs(rise)<.18*delta+.45
                and (math.abs(rise)<.5 or floor.Normal.Y<.999 or dash.slope) then
                dy=rise
                if dash.slope or floor.Normal.Y<.999 then dash.deck=floor end
                dash.slope=floor.Normal.Y<.999
            else
                dash.gap=nil
            end
        end
        local frame=CFrame.lookAt(root.Position,root.Position+dir)
        local sweep=dir*(delta+1.65)+Vector3.yAxis*dy
        local hit=workspace:Blockcast(frame,Vector3.new(2.7,3.7,1.7),sweep,query)
        if hit and hit.Normal.Y<.65 and not (dash.deck and hit.Instance==dash.deck.Instance and dy>0) then
            delta=math.min(delta,hit.Distance*(delta+1.65)/sweep.Magnitude-1.65)
            if delta<.05 then plant(true) return end
            dash.stop=true
        end
        dash.last=root.Position
        dash.advance=delta
        dash.t+=dt
        if dash.gap and not dash.stop then
            vy=dy/dt
        elseif human.FloorMaterial==Enum.Material.Air then
            -- Keep the climb and catch descent only during this burst.
            local y=root.Position.Y
            dash.height=math.max(dash.height or y,y)
            vy=math.max(vy,workspace.Gravity*dt*.5+math.min(4,(dash.height-y)/dt))
        end
        root.AssemblyLinearVelocity=dir*(delta/dt)+Vector3.yAxis*vy
        trail.Enabled=t<.18 and not gui.ReducedMotionEnabled
        wake.Enabled=trail.Enabled
        local progress=math.clamp((t+dt*.5)/duration,0,1)
        for name,angles in dash.clip(progress,dash.side) do
            bend(joints[name],angles[1],angles[2],angles[3])
        end
    end
    -- The solver can lag a fast ascent or descent by a frame.
    -- Reuse the swept support plane only inside the actual sloping deck.
    listen(run.PostSimulation,function()
        local floor=dash and dash.deck
        if not floor or dash.stop or human.Jump or human:GetState()==state.Jumping then return end
        local deck=floor.Instance
        if not deck.Parent or not deck.Anchored or not deck:IsA("Part") or deck.Shape~=Enum.PartType.Block then return end
        local p=root.Position
        local gap=(p-floor.Position):Dot(floor.Normal)/floor.Normal.Y
        local drop=gap-dash.gap
        if math.abs(drop)<=.12 or math.abs(drop)>math.min(3,dash.advance*.18+.45) then return end
        if drop<0 and workspace:Blockcast(CFrame.new(p+Vector3.yAxis*1.5),
            Vector3.new(2.7,1.4,1.7),Vector3.yAxis*(-drop),query) then return end
        local foot=deck.CFrame:PointToObjectSpace(p-Vector3.yAxis*gap)
        if math.abs(foot.X)<deck.Size.X*.5 and math.abs(foot.Z)<deck.Size.Z*.5 then
            root.CFrame-=Vector3.yAxis*drop
            local v=root.AssemblyLinearVelocity
            root.AssemblyLinearVelocity=v-Vector3.yAxis*(v:Dot(floor.Normal)/floor.Normal.Y)
        end
    end)
    local function clear()
        cancel()
        held,extra,climb=false,true,0
        airborne,airDashUsed=false,false
        taps.key,ready=nil,0
        query,rush,wake=nil,nil,nil
        restore()
        if air then air:Disconnect() air=nil end
        if trail then
            for _,tip in tails do tip:Destroy() end
            table.clear(tails)
            trail:Destroy()
        end
        avatar,root,human,trail,shoulder,waist,pose,fall,swing,landing=nil,nil,nil,nil,nil,nil,nil,nil,nil,nil
        joints=nil
    end
    local function attach(char)
        clear()
        avatar=char
        local h=char:WaitForChild("Humanoid",8)
        local r=char:WaitForChild("HumanoidRootPart",8)
        if avatar~=char or not h or not r or not char.Parent then return end
        human,root=h,r
        local hand=char:FindFirstChild("Right Arm") or root
        shoulder=char:FindFirstChild("Right Shoulder",true)
        waist=char:FindFirstChild("RootJoint",true)
        joints={
            waist=waist,rightShoulder=shoulder,leftShoulder=char:FindFirstChild("Left Shoulder",true),
            rightHip=char:FindFirstChild("Right Hip",true),leftHip=char:FindFirstChild("Left Hip",true),
        }
        trail=Instance.new("Trail")
        trail.Attachment0=Instance.new("Attachment",hand)
        trail.Attachment1=Instance.new("Attachment",hand)
        trail.Attachment0.Position=Vector3.new(0,-hand.Size.Y*.5,0)
        trail.Attachment1.Position=trail.Attachment0.Position-Vector3.yAxis*.9
        tails={trail.Attachment0,trail.Attachment1}
        trail.Lifetime,trail.Enabled,trail.LightEmission=.15,false,.8
        trail.Transparency=NumberSequence.new(.18,1)
        trail.Color=ColorSequence.new(Color3.fromHex("fff2bd"),Color3.fromHex("41dfca"))
        query=RaycastParams.new()
        query.FilterDescendantsInstances={char}
        query.RespectCanCollide=true
        query.CollisionGroup=r.CollisionGroup
        -- One tapering body echo, independent of the swinging hand.
        wake=trail:Clone()
        wake.Name="Flicker"
        local edge=Instance.new("Attachment",r)
        local hem=Instance.new("Attachment",r)
        hem.Position=Vector3.new(0,-1.15,0)
        table.insert(tails,hem)
        edge.Position=Vector3.new(0,1.35,0)
        wake.Attachment0,wake.Attachment1=hem,edge
        wake.Lifetime=.095
        wake.WidthScale=NumberSequence.new(1,0)
        wake.Transparency=NumberSequence.new(.42,1)
        wake.Parent=r
        table.insert(tails,edge)
        table.insert(tails,wake)
        rush=Instance.new("Sound")
        rush.SoundId="rbxasset://sounds/action_falling.ogg"
        rush.Volume,rush.PlaybackSpeed=.48,1.35
        rush.Parent=r
        table.insert(tails,rush)
        trail.Parent=hand
        air=h.StateChanged:Connect(function(_,state)
            if state==Enum.HumanoidStateType.Landed then extra,climb=true,0 end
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
            if not swing and not dash then trail.Enabled=false end
        end)
    end
    function Flow.practice()
        if not root or not trail or swing or dash or human.Health<=0 or human.Sit then return end
        swing={os.clock(),false}
    end
    bend=function(joint,x,y,z)
        if joint and (joint:IsA("Motor6D") or joint:IsA("AnimationConstraint")) then
            local prev=joint.Transform
            joint.Transform=prev*CFrame.Angles(x,y,z)
            pose[joint]={prev,joint.Transform}
        end
    end
    listen(run.PreAnimation,function() if pose and next(pose) then restore() end end)
    listen(run.PreSimulation,function(dt)
        if not root or not trail then return end
        updateAirDash()
        if dash then
            if fall then
                fall.top=math.max(fall.top,root.Position.Y)
                fall.last=root.Position
            end
            pose=pose or {}
            step(dt)
            return
        end
        if fall then
            local p=root.Position
            if (p-fall.last).Magnitude>16 then fall=nil
            else fall.top,fall.last=math.max(p.Y,fall.top),p end
            if not swing then
                local fast=fall~=nil and root.AssemblyLinearVelocity.Magnitude>43 and not gui.ReducedMotionEnabled
                if fast~=trail.Enabled then trail.Enabled=fast end
            end
        end
        if held and not swing then ascend(dt) end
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
                if Flow.onPalm then Flow.onPalm(root) end
            end
            if t>=.67 then swing=nil end
        end
        bend(waist,dip*.48+a*.17,0,a*.52)
        bend(shoulder,0,0,a*1.7+dip*.4)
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
    local function carry(mesh,item,phase)
        local span=item.span
        mesh.Offset=item.origin+Vector3.new((phase-.5)*span,0,0)
        local motion=tween:Create(mesh,TweenInfo.new(span*(1-phase)/item.speed,
            Enum.EasingStyle.Linear,Enum.EasingDirection.In,if phase==0 then -1 else 0),
            {Offset=item.origin+Vector3.new(span*.5,0,0)})
        item.motion=motion
        motion:Play()
    end
    function Flow.weather(folder,lit)
        if shafts.Enabled~=lit then shafts.Enabled,glow.Enabled=lit,lit end
        if gui.ReducedMotionEnabled then folder=nil end
        if layer~=folder then
            for mesh,item in drift do
                item.motion:Cancel()
                item.motion:Destroy()
                if mesh.Parent then
                    mesh.Offset=item.origin
                    mesh.Parent.Transparency=item.alpha
                end
            end
            table.clear(drift)
            layer=folder
            workspace.GlobalWind=if folder then Vector3.new(12,0,3) else wind
            if not folder then return end
            for _,part in folder:GetChildren() do
                local mesh=part:FindFirstChild("Contour")
                if mesh and mesh:IsA("SpecialMesh") then
                    local pos=part.Position
                    local item={origin=mesh.Offset,alpha=part.Transparency,
                        span=math.clamp(mesh.Scale.X*2,100,320),speed=5+math.abs(pos.Z)%4}
                    drift[mesh]=item
                    carry(mesh,item,.2+.6*((pos.X*.013+pos.Z*.021)%1))
                end
            end
        end
        -- Shared weather clock only. Native tweens do the visible translation.
        for mesh,item in drift do
            if not mesh.Parent then continue end
            if item.motion.PlaybackState==Enum.PlaybackState.Completed then
                item.motion:Destroy()
                carry(mesh,item,0)
            end
            local phase=.5+(mesh.Offset.X-item.origin.X)/item.span
            local alpha=item.alpha+(1-item.alpha)*Flow.edgeFade(phase)
            if item.last~=alpha then mesh.Parent.Transparency=alpha item.last=alpha end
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
