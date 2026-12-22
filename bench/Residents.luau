local Schedule = require(script.Parent:WaitForChild("Schedule"))
-- Cosmetic residents. One cached Roblox rig, one clock, no server simulation.
local residents = {}
local prototype
local closed = false
local outfits = {"227475","953f32","394972","83566a","4e6856","c08041"}
local skin = {"b97950","efc199","d79a69"}

local function prepare()
    local description = Instance.new("HumanoidDescription")
    local ok,rig = pcall(function()
        return game.Players:CreateHumanoidModelFromDescriptionAsync(description,Enum.HumanoidRigType.R6)
    end)
    description:Destroy()
    if not ok then return end
    if closed then rig:Destroy() return end
    for _,item in rig:GetDescendants() do
        if item:IsA("LuaSourceContainer") or item:IsA("Attachment") or item:IsA("BodyColors") or item:IsA("Animator") then
            item:Destroy()
        elseif item:IsA("BasePart") then
            item.CanCollide,item.CanTouch,item.CanQuery,item.CastShadow = false,false,false,false
            item.Anchored = item.Name=="HumanoidRootPart"
        end
    end
    rig.Name = "Disciple"
    rig.Humanoid.EvaluateStateMachine = false
    rig.Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
    prototype = rig
end

local loading
local function warm()
    if loading or prototype or closed then return end
    loading = true
    task.spawn(function()
        prepare()
        loading = false
    end)
end
warm()

-- Swap this factory for the character creator. Keep route selection independent.
function residents.character(seed)
    local rig = prototype:Clone()
    for _,part in rig:GetChildren() do
        if not part:IsA("BasePart") then continue end
        if part.Name=="Head" then
            part.Color = Color3.fromHex(skin[seed%#skin+1])
        else
            part.Material = Enum.Material.Fabric
            part.Color = Color3.fromHex(if part.Name:find("Leg") then "252a42" else outfits[seed%#outfits+1])
        end
    end
    local function trim(base,name,size,offset,tint)
        local part = Instance.new("Part")
        part.Name,part.Size,part.Color = name,size,Color3.fromHex(tint)
        part.CanCollide,part.CanQuery,part.CanTouch,part.CastShadow = false,false,false,false
        part.Massless = true
        part.CFrame = base.CFrame*CFrame.new(offset)
        local weld = Instance.new("WeldConstraint")
        weld.Part0,weld.Part1,weld.Parent = part,base,part
        part.Parent = rig
    end
    trim(rig.Head,"Hair",Vector3.new(1.24,.46,1.24),Vector3.new(0,.43,.06),"211e2c")
    trim(rig.Head,"Knot",Vector3.new(.56,.54,.56),Vector3.new(0,.8,seed%2*.42),"302a37")
    trim(rig.Torso,"Sash",Vector3.new(2.04,.3,1.06),Vector3.new(0,-.65,0),if seed%2==0 then "e4ad58" else "e6e0cb")
    return rig
end

function residents.add(list,folder,role,seed,seconds,zones,gateZ,gateWidth)
    warm()
    local actor = Schedule.new(role,seed,seconds,zones,gateZ,gateWidth)
    actor.folder,actor.nextUpdate = folder,0
    table.insert(list,actor)
end
residents.box = Schedule.box

function residents.assign(actor,view,origin)
    if not actor.duty or actor.duty.identity~=view.identity then
        if actor.root then actor.root.Parent:Destroy() end
        actor.root,actor.prompt,actor.last,actor.position=nil,nil,nil,nil
        actor.lag,actor.rejoin,actor.dead=0,0,false
        actor.counter,actor.fighter,actor.recover=nil,nil,nil
        actor.role=if view.identity:match("^Rites") then "Keeper" else "Disciple"
        actor.seed=actor.seedBase or actor.seed
        actor.seedBase=actor.seed
        actor.seed+=tonumber(view.identity:match("%d+$"))*100+(if actor.role=="Keeper" then 37 else 0)
    end
    Schedule.assign(actor,view,origin)
end

local function respond(actor,kind,face)
    local now = workspace:GetServerTimeNow()
    Schedule.interrupt(actor,kind,now,face)
end

local function bind(rig)
    local joints = {}
    for _,key in {"Right Shoulder","Left Shoulder","Right Hip","Left Hip","Neck"} do
        local joint = rig.Torso[key]
        table.insert(joints,{joint,CFrame.new(joint.C0.Position),joint.C0.Rotation})
    end
    return joints
end

-- Bezier panels follow the animated R6 sockets. Keep this costume local to the court.
local function traveller(rig,actor)
    local function panel(base, start, finish, widths, tint, bow)
        local a,b = Instance.new("Attachment"),Instance.new("Attachment")
        a.Position,b.Position = start,finish
        a.Axis,b.Axis = Vector3.new(0,-1,0),Vector3.new(0,-1,0)
        a.Parent,b.Parent = base,base
        local cloth = Instance.new("Beam")
        cloth.Attachment0,cloth.Attachment1 = a,b
        cloth.Width0,cloth.Width1 = widths.X,widths.Y
        cloth.CurveSize0,cloth.CurveSize1 = bow,bow
        cloth.Color = ColorSequence.new(Color3.fromHex(tint))
        cloth.Transparency = NumberSequence.new(0)
        cloth.FaceCamera,cloth.Segments,cloth.LightInfluence = true,8,.8
        cloth.Parent = base
        return b,cloth
    end
    local gold = "efbb64"
    local cinnabar = actor.seedBase%20 == 1
    -- Two shallow enamel settings attached to the torso, independent of mesh permissions.
    local function setting(y,r)
        for layer,tint in {gold,"0e605d","8dfadd"} do
            local bead = Instance.new("Part")
            bead.Name = "SunLoomClasp"
            bead.Shape = Enum.PartType.Ball
            bead.Color = Color3.fromHex(tint)
            bead.Material = if layer==1 then Enum.Material.Metal else Enum.Material.SmoothPlastic
            local size = r*(1.33-.33*layer)
            bead.Size = Vector3.new(size,size,.12)
            bead.CanCollide,bead.CanTouch,bead.CanQuery,bead.Massless = false,false,false,true
            bead.CFrame = rig.Torso.CFrame*CFrame.new(0,y,-.59-.046*layer)
            local weld = Instance.new("WeldConstraint")
            weld.Part0,weld.Part1,weld.Parent = rig.Torso,bead,bead
            bead.Parent = rig
        end
    end
    setting(.57,.41)
    setting(-.62,.32)
    actor.ties = {}
    actor.tieHeading = nil
    for _,side in {-1,1} do
        local arm = rig[if side<0 then "Left Arm" else "Right Arm"]
        -- Three tapered vanes follow the shoulder through the full swing.
        for k=0,2 do
            local plume,vane = panel(arm,Vector3.new(-side*.41,1.02-.17*k,.13),
                Vector3.new(side*(.91-.09*k),.74-.23*k,.41),
                Vector2.new(.52,.025),({"198985","135363","173351"})[k+1],0)
            plume.Axis = Vector3.new(side,-.9,.15).Unit
            -- Explicit attachment axes bow the feather out over the joint.
            vane.Attachment0.Axis = Vector3.new(side,.85,0).Unit
            vane.CurveSize0,vane.CurveSize1 = .52,.48
        end
        panel(arm,Vector3.new(0,.53,0),Vector3.new(.14*side,-1.28,.48),Vector2.new(.74,1.19),
            if cinnabar then "90372e" else "414973",.55)
        panel(rig.Torso,Vector3.new(side*.52,1,-.58),Vector3.new(-side*.23,-.6,-.57),
            Vector2.new(.19,.11),"fff0c4",.38)
        local leg = rig[if side<0 then "Left Leg" else "Right Leg"]
        panel(leg,Vector3.new(0,1.22,.51),Vector3.new(side*.21,-.76,.72),Vector2.new(.98,1.19),
            if cinnabar then "712b32" else "283358",.67)
        local tail = panel(rig.Head,Vector3.new(0,.83,.38),Vector3.new(side*.34,-2.4,1.24),
            Vector2.new(.29,.035),if side==1 then gold else "241c32",1.55)
        table.insert(actor.ties,{tail,tail.Position,side})
    end
end

-- Duty rigs can greet independently. Never deform a shared client mesh.
local portraits = {}
-- Rest coordinates of the Sun Loom head. Leave the eyes, lip and hair ribbons alone.
local function complexion(p,c)
    if c==0x514869 then
        local sheen=math.exp(-((p[2]-1220)/460)^2)
        return 0x302941+math.round(52*sheen)*0x010101
    end
    if c==0x20bbac or c==0x075460 then
        local t=math.clamp((-p[2]-25)/260,0,1)
        local scale=if c==0x20bbac then 1 else .59
        return math.round(scale*(21+80*t*t))*65536
            +math.round(scale*(60+169*t))*256+math.round(scale*(83+126*t))
    end
    if c~=0xffc9a5 and c~=0xf9ad88 and c~=0xe99779 and c~=0xad5b53 and c~=0xf2a084 then
        return c
    end
    local a=math.atan2(math.abs(p[1]),p[3])
    local side=(1-math.cos(a))*.5
    local function spot(x,y,w,h)
        return math.exp(-((a-x)/w)^2-((p[2]-y)/h)^2)
    end
    local cheek=spot(.65,-510,.4,345)
    local lid=spot(.49,-90,.41,255)
    local jaw=spot(.6,-1500,1.1,430)
    local glow=spot(0,580,.89,520)
    local red=255-82*side-10*lid-6*jaw
    local green=201-110*side-41*cheek-27*lid-22*jaw+9*glow
    local blue=165-82*side-15*cheek-9*lid-11*jaw+10*glow
    return math.round(red)*65536+math.round(green)*256+math.round(blue)
end

local function makePortrait(state)
    local assets = game:GetService("AssetService")
    local data = game:GetService("HttpService"):JSONDecode(game.ReplicatedStorage.Portrait.Value)
    local mesh = assert(assets:CreateEditableMesh(), "mesh budget exhausted")
    state.mesh = mesh
    local vertices, colors = {}, {}
    for i, p in data[1] do
        vertices[i] = mesh:AddVertex(Vector3.new(-p[1],p[2],-p[3])*.00034)
    end
    local function corner(i,base)
        local c = complexion(data[1][i],base)
        if not colors[c] then
            colors[c] = mesh:AddColor(Color3.fromRGB(bit32.rshift(c,16),bit32.rshift(c,8)%256,c%256),1)
        end
        return colors[c]
    end
    local brows = {}
    for _, tri in data[2] do
        if tri[4]==0x352f4c then
            for k=1,3 do brows[tri[k]]=true end
        end
        local x,y,z = corner(tri[1],tri[4]),corner(tri[2],tri[4]),corner(tri[3],tri[4])
        local a,b,d = vertices[tri[1]],vertices[tri[2]],vertices[tri[3]]
        -- Thin hair and eyelid ribbons are visible from either side.
        mesh:SetFaceColors(mesh:AddTriangle(a,b,d),{x,y,z})
        mesh:SetFaceColors(mesh:AddTriangle(d,b,a),{z,y,x})
    end
    -- Two long tapered ribbons on each side. Their upper rows and the
    -- separate short sheen strips stay pinned above the bending section.
    state.tips = {}
    for _,start in {838,881,1268,1311} do
        for j=12,20 do
            local i=start+j
            local t=(math.floor(j/2)-5)/5
            local side=math.sign(data[1][i][1])
            local sway=Vector3.new(-side*.025,.009,-.074)*(t*t)
            table.insert(state.tips,{vertices[i],mesh:GetPosition(vertices[i]),sway})
        end
    end
    state.rows = {}
    local function offset(row,k)
        return Vector3.new(-row[k],row[k+1],-row[k+2])*.00034
    end
    for _,row in data[3] do
        local id = vertices[row[1]]
        local brow=brows[row[1]]
        local response=if brow then (if data[1][row[1]][1]>0 then 1.6 else 1.05) else 0
        table.insert(state.rows,{id,mesh:GetPosition(id),offset(row,2),offset(row,5),response})
    end
    local part = assets:CreateMeshPartAsync(Content.fromObject(mesh))
    part.Name,part.Color,part.Massless = "Portrait",Color3.new(1,1,1),true
    part.CanCollide,part.CanTouch,part.CanQuery = false,false,false
    return part
end

local function dress(rig,face)
    face.CFrame = rig.Head.CFrame*CFrame.new(0,.1,0)
    local weld = Instance.new("WeldConstraint")
    weld.Part0,weld.Part1,weld.Parent = rig.Head,face,face
    face.Parent = rig
    for _,item in rig.Head:GetChildren() do
        if item:IsA("Decal") then item.Transparency=1 end
    end
    rig.Head.Transparency,rig.Hair.Transparency,rig.Knot.Transparency = 1,1,1
end

local function fitPortrait(rig,actor)
    if closed or #portraits>=2 then return end
    local state = {blink=0,smile=0,notice=0,hair=0}
    table.insert(portraits,state)
    local function release()
        local i = table.find(portraits,state)
        if i then table.remove(portraits,i) end
        if actor.expression==state then actor.expression=nil end
        if state.mesh then state.mesh:Destroy() state.mesh=nil end
    end
    state.release = release
    task.spawn(function()
        local ok,result = pcall(makePortrait,state)
        if not ok or closed or not rig.Parent or not rig:FindFirstChild("Head") then
            if ok then result:Destroy() else warn("Gallery portrait unavailable",result) end
            release()
            return
        end
        dress(rig,result)
        actor.expression = state
        rig.Destroying:Once(release)
    end)
end

local function create(actor)
    local rig = residents.character(actor.seed)
    if actor.duty and actor.folder.Name=="PeakLife" then traveller(rig,actor) end
    local torso = rig.Torso
    actor.joints = bind(rig)
    actor.root = rig.HumanoidRootPart
    rig:SetAttribute("Role",actor.role)
    rig:SetAttribute("ResidentId",actor.seed)
    if actor.role=="Master" then
        torso.Color = Color3.fromHex("f3e6cd")
        rig.Sash.Color = Color3.fromHex("cf992e")
    end
    if actor.folder.Name~="Assembly" then
        local prompt = Instance.new("ProximityPrompt")
        prompt.Name = "ResidentGreeting"
        prompt.ActionText = "Greet"
        prompt.KeyboardKeyCode = Enum.KeyCode.R
        prompt.MaxActivationDistance = 10
        prompt.Parent = actor.root
        actor.prompt = prompt
        -- Connections belong to the rig and disconnect with its district.
        prompt.Triggered:Connect(function(player)
            local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            if not root then return end
            local flat = (root.Position-actor.root.Position)*Vector3.new(1,0,1)
            respond(actor,"Greet",if flat.Magnitude>.01 then flat.Unit else nil)
        end)
        local health = rig.Humanoid.Health
        rig.Humanoid.HealthChanged:Connect(function(value)
            if value<health and value>0 then respond(actor,"Hit") end
            if value<=0 then actor.dead=true prompt.Enabled=false end
            health = value
        end)
    end
    rig.Parent = actor.folder
    if actor.duty and actor.folder.Name=="PeakLife" then fitPortrait(rig,actor) end
    -- R6 can restore torso collision on insertion even with its state machine off.
    for _,part in rig:GetChildren() do
        if part:IsA("BasePart") then
            part.CanCollide,part.CanTouch,part.CanQuery = false,false,false
        end
    end
end

local function form(kick,phase)
    local arms,wave,leg,bow
    local load = math.clamp((phase+1)*2,0,1)*math.clamp(-phase*4,0,1)
    local hit = math.clamp(phase*4+1,0,1)*math.clamp((1-phase)*1.4,0,1)
    arms = 1.15-(kick and .25 or .75)*hit
    wave = if kick then 0 else 1.25*hit-1.05*load
    leg = if kick then 1.48*hit+.8*load else 0
    bow = .18*load+(kick and .24 or -.28)*hit
    return arms,wave,leg,bow
end

local function poseRig(joints,blend,stride,look,arms,wave,leg,bow,courtesy,freeSleeve)
    for i,j in joints do
        local pitch = if i==1 then stride+wave+arms elseif i==2 then arms-stride
            elseif i==3 then leg-stride elseif i==4 then stride else bow
        local inward = if i==1 then -.48 elseif i==2 then .61 else 0
        local target = j[2]*CFrame.Angles(pitch,if i==5 then look else 0,inward*(if i==1 then freeSleeve or 0 else courtesy or 0))*j[3]
        j[1].C0 = if blend<1 then j[1].C0:Lerp(target,blend) else target
    end
end

function residents.study(kick)
    if not prototype then warm() return end
    local rig = residents.character(4)
    local joints = bind(rig)
    -- R6 can pivot around the head. Frame from the root even with a pivot offset.
    rig:PivotTo(rig.HumanoidRootPart.CFrame:ToObjectSpace(rig:GetPivot()))
    local world = Instance.new("WorldModel")
    rig.Parent = world
    local strike = .8
    local pad = Instance.new("Part")
    pad.Shape = Enum.PartType.Cylinder
    pad.Size = Vector3.new(.22,1.55,1.55)
    pad.Anchored = true
    pad.Color = Color3.fromHex("bc5037")
    pad.Parent = world
    -- Place the face at the forward edge of the extended hand or foot.
    poseRig(joints,1,0,0,form(kick,0))
    local m = joints[if kick then 3 else 1][1]
    local limb = m.Part0.CFrame*m.C0*m.C1:Inverse()
    local tip = limb*Vector3.new(0,-m.Part1.Size.Y/2,0)
    local rest = CFrame.new(tip.X,tip.Y,tip.Z-.16)*CFrame.Angles(0,math.pi/2,0)
    return world,function(t)
        poseRig(joints,1,0,0,form(kick,(t-strike)/.6))
        local age = math.max(0,t-strike)
        pad.CFrame = rest + Vector3.new(0,0,-.38*math.sin(14*age)*math.exp(-7*age))
        return strike
    end
end

function residents.step(list,view,clock)
    if not prototype then return end
    local profile = residents.profile
    local started = profile and os.clock()
    local made = false
    local eye,forward = view.Position,view.LookVector
    for _,actor in list do
        if actor.dead then continue end
        if not actor.root then
            if made then continue end
            create(actor)
            made = true
        elseif clock<actor.nextUpdate then
            -- Refresh immediately on camera turns or when an interruption resets the deadline.
            if not actor.hidden or (actor.point-eye):Dot(forward)<-12 then continue end
        end
        local point,heading,pack,walking = Schedule.sample(actor,clock,true)
        if actor.action~=pack then
            actor.action = pack
            if actor.prompt then actor.prompt.ObjectText = actor.role.." / "..pack.name end
        end
        local pose = if walking then "Walk" else pack.pose
        local delta = point-eye
        local distance = delta.Magnitude
        local near = distance<160
        local wasVisible = actor.tickAt and not actor.hidden
        actor.hidden = not near and delta:Dot(forward)<-12
        actor.point = point
        local gap = clock-(actor.tickAt or clock)
        if profile and wasVisible and not actor.hidden and not near and walking and actor.walking then
            profile.far += 1
            profile.gap = math.max(profile.gap,gap)
        end
        local dt = math.min(.2,gap)
        actor.tickAt = clock
        -- Follow the cached leg every visible frame up to 60 Hz. Never replay missed ticks.
        actor.nextUpdate = if actor.hidden then clock+.2
            else math.clamp(actor.nextUpdate,clock-1/120,clock)+1/60
        local t = clock+actor.seed
        local stride = if walking then math.sin(t*9)*.54 else 0
        local pos = point+Vector3.new(0,3+math.abs(stride)*.2,0)
        if walking or actor.walking or actor.heading~=heading or actor.position~=pos or actor.turning then
            local facing = CFrame.lookAt(pos,pos+heading)
            if actor.last then
                facing = CFrame.new(pos)*actor.last:Lerp(facing.Rotation,1-math.exp(-10*dt))
            end
            actor.last,actor.heading,actor.position = facing.Rotation,heading,pos
            actor.turning = facing.LookVector:Dot(heading)<.9999
            actor.root.CFrame = facing
        end
        if actor.ties and not actor.hidden then
            local headingNow = actor.root.CFrame.LookVector
            -- Exact damped response over this sample. Re-seed after visibility gaps.
            if not wasVisible or gap>.2 or not actor.tieHeading then
                actor.tip,actor.tipSpeed,actor.trail = 0,0,0
            else
                local turn = actor.tieHeading:Cross(headingNow).Y
                local c = actor.tipSpeed+9*actor.tip+turn*5
                local decay = math.exp(-9*dt)
                actor.tipSpeed = (c*(1-9*dt)-9*actor.tip)*decay
                actor.tip = math.clamp((actor.tip+c*dt)*decay,-.82,.82)
                actor.trail += ((if walking then 1 else 0)-actor.trail)*(1-math.exp(-6*dt))
            end
            actor.tieHeading = headingNow
            for _,tie in actor.ties do
                local flutter = .09*math.sin(clock*2+tie[3])
                tie[1].Position = tie[2]+Vector3.new(actor.tip+flutter,.29*actor.trail,.56*actor.trail)
            end
        end
        actor.walking = walking
        -- Only the visible runner and its short guard recovery need the root cadence.
        -- Leave contact poses, deadlines and ordinary crowd budgets alone.
        local leg = actor.advance
        local follow = leg and not actor.hidden and (walking or
            (pose=="Brace" and not leg.back and clock<leg.start+leg.distance/leg.speed+.2))
        -- A 220-stud patrol still reads as a walking silhouette. Carry fractional
        -- time across frames so a late frame doesn't postpone every later pose.
        local strideView = walking and not actor.hidden and distance<=232
        local due = actor.nextPose or 0
        if follow or actor.pose~=pose or clock+.000001>=due or (strideView and not actor.strideView) then
            actor.pose = pose
            actor.nextPose = if strideView then math.clamp(due,clock-1/60,clock)+1/30
                else clock+(if actor.hidden then .2 elseif near then .035 else .075)
            local wave = if near and pose=="Wave" then 2+.44*math.sin(t*4) else 0
            local bow = if near and pose=="Bow" then -.32+.24*math.sin(t*3) else 0
            local look = if near and pose=="Look" then .65*math.sin(t*2) else 0
            local arms,leg = 0,0
            -- One clock drives the demonstration, live guard and recovery.
            local cue = actor.counter
            if pose=="Form" or pose=="Palm" or pose=="Kick" or (pose=="Brace" and cue) then
                local kick,phase
                if pose=="Form" then
                    kick,phase = t%4>=2,(t%2-.8)/.6
                elseif pose=="Brace" then
                    kick,phase = cue.move.pose=="Kick",(clock-cue.at)/cue.move.wind
                else
                    kick,phase = pose=="Kick",1-(actor.recover-clock)/.24
                end
                arms,wave,leg,bow = form(kick,phase)
            elseif pose=="Brace" then
                arms = 1.15
            elseif pose=="Balance" then
                arms,leg = 1.2,.85+.12*math.sin(t*3)
            elseif pose=="Offer" then
                arms = 1.05+.25*math.sin(t*2)
            elseif pose=="Still" then
                bow = -.2
            end
            local blend = if follow and wasVisible then 1-math.exp(-14*dt) else 1
            local state = actor.expression
            if state then
                local hair=if near then Schedule.hair(actor,clock) else 0
                if state.hair~=hair then
                    for _,tip in state.tips do
                        state.mesh:SetPosition(tip[1],tip[2]+tip[3]*hair)
                    end
                    state.hair=hair
                end
                local blink,smile,notice = Schedule.expression(actor,clock)
                if not near then blink,smile,notice = 0,0,0 end
                if state.blink~=blink or state.smile~=smile or state.notice~=notice then
                    for _,row in state.rows do
                        state.mesh:SetPosition(row[1],row[2]+row[3]*blink+row[4]*(smile+row[5]*notice))
                    end
                    state.blink,state.smile,state.notice = blink,smile,notice
                end
            end
            local courtesy,freeSleeve = 0,0
            if near and pose=="Bow" and actor.ties and clock<actor.rejoin then
                local nod,lift,free = Schedule.courtesy(actor,clock)
                bow,arms,wave = -.49*nod,.83*lift,.66*free-.83*lift
                courtesy,freeSleeve = lift,free
            elseif near and actor.ties and not walking and pose=="Still" then
                -- R6 has no elbow. Keep the sash-side arm forward of the robe.
                arms = .34+.028*math.sin(t*1.8)
                wave = .075-arms
                courtesy = .19
            end
            poseRig(actor.joints,blend,stride,look,arms,wave,leg,bow,courtesy,freeSleeve)
        end
        actor.strideView = strideView
    end
    if profile then
        profile.burst = math.max(profile.burst,os.clock()-started)
        if made then profile.created += 1 end
    end
end

function residents.close()
    closed = true
    for i=#portraits,1,-1 do portraits[i].release() end
    if prototype then prototype:Destroy() prototype=nil end
end
return residents
