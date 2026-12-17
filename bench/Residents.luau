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

function residents.route(list,folder,seed,a,b,c)
    warm()
    table.insert(list,{folder=folder,seed=seed,points={a,b,c},nextUpdate=0})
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
    rig.Parent = actor.folder
    -- R6 can restore torso collision on insertion even with its state machine off.
    for _,part in rig:GetChildren() do
        if part:IsA("BasePart") then
            part.CanCollide,part.CanTouch,part.CanQuery = false,false,false
        end
    end
end

-- Travel out and back via the door. Vary the wait, destination and gesture.
local function sample(actor,clock)
    local seed = actor.seed
    local speed = 7+seed%6
    local a,b,c = unpack(actor.points)
    local first,last = (b-a).Magnitude/speed,(c-b).Magnitude/speed
    local rest = 3+seed%5
    local period = 2*(first+last)+rest+5
    local t = clock+seed*7.33
    local cycle = math.floor(t/period)
    t %= period
    local fraction = if (cycle+seed)%3==0 then .63 else 1
    local length = first+last*fraction
    local back = t>=length+rest
    if back then t -= length+rest end
    local d = if back then math.max(0,length-t) else math.min(t,length)
    local from,to = a,b
    if d>first then
        from,to = b,c
        d = (d-first)/last
    else
        d /= first
    end
    local walking = t<length
    local heading = (to-from).Unit*(if back then -1 else 1)
    local pose = if walking then 0 else 1+(cycle+seed)%3
    return from:Lerp(to,d),heading,pose
end

function residents.step(list,viewer,clock)
    if not prototype then return end
    for _,actor in list do
        if clock<actor.nextUpdate then continue end
        if not actor.root then create(actor) end
        local point,heading,pose = sample(actor,clock)
        local near = (viewer-point).Magnitude<160
        actor.nextUpdate = clock+(if near then .045 else .21)
        local t = clock+actor.seed
        local stride = if pose==0 then math.sin(t*9)*.54 else 0
        local pos = point+Vector3.new(0,3+math.abs(stride)*.2,0)
        local facing = CFrame.lookAt(pos,pos+heading)
        if actor.last then facing = CFrame.new(pos)*actor.last:Lerp(facing.Rotation,if near then .36 else .8) end
        actor.last = facing.Rotation
        actor.root.CFrame = facing
        if near or actor.posed then
            actor.posed = near
            local wave = if near and pose==1 then 2+.44*math.sin(t*4) else 0
            local bow = if near and pose==2 then -.32+.24*math.sin(t*3) else 0
            local look = if near and pose==3 then .65*math.sin(t*2) else 0
            if not near then stride=0 end
            for i,j in actor.joints do
                local pitch = if i==1 then stride+wave elseif i==2 or i==3 then -stride elseif i==4 then stride else bow
                j[1].C0 = j[2]*CFrame.Angles(pitch,if i==5 then look else 0,0)*j[3]
            end
        end
    end
end

function residents.close()
    closed = true
    if prototype then prototype:Destroy() prototype=nil end
end
return residents
