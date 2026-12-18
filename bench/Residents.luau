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
        actor.alert,actor.resources,actor.alertUntil=nil,nil,nil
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

local function create(actor)
    local rig = residents.character(actor.seed)
    local torso = rig.Torso
    actor.joints = {}
    for _,key in {"Right Shoulder","Left Shoulder","Right Hip","Left Hip","Neck"} do
        local joint = torso[key]
        table.insert(actor.joints,{joint,CFrame.new(joint.C0.Position),joint.C0.Rotation})
    end
    actor.root = rig.HumanoidRootPart
    rig:SetAttribute("Role",actor.role)
    rig:SetAttribute("ResidentId",actor.seed)
    rig:SetAttribute("CombatRank",Schedule.rank(actor))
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
            if value<health and value>0 and not actor.alertUntil then respond(actor,"Hit") end
            if value<=0 then actor.dead=true prompt.Enabled=false end
            health = value
        end)
    end
    rig.Parent = actor.folder
    -- R6 can restore torso collision on insertion even with its state machine off.
    for _,part in rig:GetChildren() do
        if part:IsA("BasePart") then
            part.CanCollide,part.CanTouch,part.CanQuery = false,false,false
        end
    end
end

function residents.alert(target,lists,school,now,root,realm,clearLine)
    if target.dead or not target.root or now<(target.alertUntil or 0) then return end
    target.alertUntil=now+.6
    local rig=target.root.Parent
    local health=rig.Humanoid.Health
    rig.Humanoid.Health=math.max(0,health-(8+Schedule.playerRank(realm)*4))
    if rig.Humanoid.Health<=0 then target.dead=true end
    local candidates={}
    for _,list in lists do
        for _,actor in list do
            if actor.dead or not actor.root or actor.folder~=target.folder then continue end
            local difference=root.Position-actor.root.Position
            local flat=difference*Vector3.new(1,0,1)
            if flat.Magnitude<.01 or difference.Magnitude>24 or math.abs(difference.Y)>2 or not clearLine(root,actor) then continue end
            local point=actor.root.Position-Vector3.new(0,3,0)
            table.insert(candidates,{actor=actor,face=flat.Unit,range=flat.Magnitude,point=point})
        end
    end
    local defender,move,status=Schedule.alert(target,candidates,school,now,realm)
    if target.dead then
        if target.prompt then target.prompt.Enabled=false end
        status=target.role.." / Down   "..(status or "")
    end
    return defender,move,status
end

function residents.step(list,view,clock)
    if not prototype then return end
    local profile = residents.profile
    local started = profile and os.clock()
    local made = false
    local eye,forward = view.Position,view.LookVector
    for _,actor in list do
        if actor.alertUntil and clock>=actor.alertUntil then actor.alertUntil=nil end
        if actor.dead then continue end
        if not actor.root then
            if made then continue end
            create(actor)
            made = true
        elseif clock<actor.nextUpdate then
            -- Refresh immediately on camera turns or when an interruption resets the deadline.
            if not actor.hidden or (actor.point-eye):Dot(forward)<-12 then continue end
        end
        local point,heading,pack,walking = Schedule.sample(actor,clock)
        if actor.action~=pack then
            actor.action = pack
            if actor.prompt then actor.prompt.ObjectText = actor.role.." / "..pack.name end
        end
        local pose = if walking then "Walk" else pack.pose
        local delta = point-eye
        local near = delta.Magnitude<160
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
        actor.walking = walking
        if actor.pose~=pose or clock>=(actor.nextPose or 0) then
            actor.pose = pose
            actor.nextPose = clock+(if actor.hidden then .2 elseif near then .035 else .075)
            local wave = if near and pose=="Wave" then 2+.44*math.sin(t*4) else 0
            local bow = if near and pose=="Bow" then -.32+.24*math.sin(t*3) else 0
            local look = if near and pose=="Look" then .65*math.sin(t*2) else 0
            local arms,leg = 0,0
            if pose=="Palm" then
                wave,arms,bow=1.25,.4,-.28
            elseif pose=="Kick" then
                leg,arms,bow=1.48,.9,.24
            elseif pose=="Form" then
                arms,wave = .8+.6*math.sin(t*3),.75*math.cos(t*3)
            elseif pose=="Brace" then
                arms,bow = 1.65,-.4
            elseif pose=="Balance" then
                arms,leg = 1.2,.85+.12*math.sin(t*3)
            elseif pose=="Offer" then
                arms = 1.05+.25*math.sin(t*2)
            elseif pose=="Still" then
                bow = -.2
            end
            for i,j in actor.joints do
                local pitch = if i==1 then stride+wave+arms elseif i==2 then arms-stride
                    elseif i==3 then leg-stride elseif i==4 then stride else bow
                j[1].C0 = j[2]*CFrame.Angles(pitch,if i==5 then look else 0,0)*j[3]
            end
        end
    end
    if profile then
        profile.burst = math.max(profile.burst,os.clock()-started)
        if made then profile.created += 1 end
    end
end

function residents.close()
    closed = true
    if prototype then prototype:Destroy() prototype=nil end
end
return residents
