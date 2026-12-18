-- Local edit-mode test only. Build two independent R6 mannequins off-world.
assert(game.PlaceId==0 and game.GameId==0 and not game:GetService("RunService"):IsRunning())
local style=require(game.ReplicatedStorage.Attire)
local function mannequin(width)
    local rig=Instance.new("Model")
    local function limb(name,x,y,width,height)
        local p=Instance.new("Part")
        p.Name=name
        p.Size=Vector3.new(width,height,1)
        p.CFrame=CFrame.new(x,y,0)
        p.Parent=rig
        return p
    end
    Instance.new("Decal",limb("Head",0,1.5,width,1))
    limb("Torso",0,0,2,2)
    for _,sign in {-1,1} do
        local side=if sign<0 then "Left" else "Right"
        limb(side.." Arm",sign*1.5,0,1,2)
        limb(side.." Leg",sign*.5,-2,1,2)
    end
    return rig
end

local preview,worn=mannequin(1),mannequin(2)
local function check(code)
    local prior=worn:FindFirstChild("SectAttire")
    style.dress(preview,code,true)
    style.dress(worn,code,false)
    assert(not prior or not prior.Parent)
    assert(worn.Head.Transparency==1 and worn.Head.Decal.Transparency==1)
    assert(preview.Head.Size.X==1 and worn.Head.Size.X==2)
    local front=preview.SectAttire.Portrait:FindFirstChildOfClass("SpecialMesh")
    local face=worn.SectAttire.Portrait:FindFirstChildOfClass("SpecialMesh")
    assert(face.MeshType==Enum.MeshType.Head and face.Scale==front.Scale and face.Offset==front.Offset)
    assert(worn.Torso.Size==Vector3.new(2,2,1))
    local shown=preview.SectAttire:GetChildren()
    local pieces=worn.SectAttire:GetChildren()
    assert(#pieces==#shown and #pieces<=48)
    local panels={}
    for i,p in pieces do
        local q=shown[i]
        assert(p.Name==q.Name and p.Size==q.Size and p.Color==q.Color and p.CFrame==q.CFrame)
        assert(q.Anchored and not q:FindFirstChildOfClass("WeldConstraint"))
        assert(p.Massless and not (p.Anchored or p.CanCollide or p.CanTouch or p.CanQuery or p.CastShadow))
        local weld=p:FindFirstChildOfClass("WeldConstraint")
        assert(weld.Part1==p and weld.Part0.Parent==worn)
        if p.Name=="Sleeve" then
            assert(p.Shape==Enum.PartType.Cylinder and p.Material==Enum.Material.Plastic)
            -- R6 torso renders at half-width .71. Test the actual inner edge near the shoulder.
            local shoulder=p.CFrame:PointToWorldSpace(Vector3.new(.42,0,0))
            assert(math.abs(shoulder.X)-p.Size.Y*.5 < .71 and shoulder.Y>.8)
            assert(math.abs(shoulder.X)<math.abs(p.Position.X))
            assert(weld.Part0.Name==(if p.Position.X<0 then "Left Arm" else "Right Arm"))
        elseif p.Name=="Sash" or p.Name=="Hem" then
            assert(p.Material==Enum.Material.Plastic and p.Material==worn.Torso.Material)
        elseif p.Name=="Panel" then
            local leg=weld.Part0.Name
            assert(leg==(if p.Position.X<0 then "Left Leg" else "Right Leg"))
            assert(not panels[leg] and p.SurfaceGui.MaxDistance<=32)
            assert(not q:FindFirstChildOfClass("SurfaceGui"))
            panels[leg]=true
        end
    end
    assert(panels["Left Leg"] and panels["Right Leg"])
    local fall,echo=worn.SectAttire:FindFirstChild("Locks"),worn.SectAttire:FindFirstChild("Echo")
    if style.expand(code):sub(2,2)=="2" then
        assert(fall:IsA("WedgePart") and echo:IsA("WedgePart"))
        local function tip(part)
            assert(part.CFrame.ZVector.Y>.95)
            return part.CFrame:PointToWorldSpace(Vector3.new(0,-part.Size.Y/2,-part.Size.Z/2))
        end
        local a,b=tip(fall),tip(echo)
        assert(a.Y < -1 and b.Y-a.Y>.5 and a.X-b.X>1 and math.min(a.Z,b.Z)>.4)
    else
        assert(not fall and not echo)
    end
    return #worn:GetDescendants()
end

local initial=check(style.default)
assert(worn.SectAttire.Panel.Color==Color3.fromHex("922F36"))
check("21112")
local count=0
for i,row in style.options do
    for n=1,#row-1 do
        check(style.default:sub(1,i-1)..n..style.default:sub(i+1))
        count+=1
    end
end
assert(check(style.default)==initial)
preview:Destroy()
worn:Destroy()
assert(count==45 and initial<=102)
print("Wardrobe passed")
