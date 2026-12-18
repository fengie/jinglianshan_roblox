local Enum = {Material={},MeshType={}}
local Vector3 = {new=function(x,y,z) return {X=x,Y=y,Z=z} end}
local Color3 = {fromHex=function(c) assert(c) return c end}
local origin = setmetatable({X=0},{__add=function(_,p) return p end})
local CFrame = {new=function(p) return setmetatable(p,{__mul=function(v) return v end}) end,Angles=function() end}
local items = {}
local Instance = {new=function(kind)
    local p={kind=kind}
    table.insert(items,p)
    return p
end}
-- FRAME
for _,entry in {{1400,"TempleGong"},{120,"BronzeUrn"},{2680,"TeaCounter"},{760,"SpiceBins"},{2040,"WaterTrough"}} do
    table.clear(items)
    origin.X=entry[1]
    frameCourt(items,origin,entry[2])
    assert(#items<=160)
    local layers={}
    for _,p in items do
        if p.kind~="Part" then continue end
        assert(p.Parent==items and p.Anchored and p.CanCollide==p.CanQuery and not p.CanTouch and not p.CastShadow)
        local solids={Rim=true,Lintel=true,Foot=true,Pine=true,Stele=true,Roof=true,Tier=true,Light=true,Finial=true,Eave=true}
        assert(p.CanCollide==(solids[p.Name]==true),p.Name)
        local a,s=p.CFrame,p.Size
        if a.Y+s.Y/2>.1 and a.Y-s.Y/2<36 then
            assert(a.Z+math.sqrt(s.X*s.X+s.Z*s.Z)/2<=-160 and math.abs(a.X)-s.X/2>=36,p.Name)
        end
        if p.Name=="Fillet" and a.Z+s.Z/2>54 and a.Z-s.Z/2<-186 then layers.near=true end
        if p.Name=="Silk" and a.Z<-160 then layers["gate"..math.sign(a.X)]=true end
        if p.Name=="Finial" and a.Z<-200 and a.Y>65 then layers["far"..math.sign(a.X)]=true end
    end
    assert(layers.near and layers["gate1"] and layers["gate-1"] and layers["far1"] and layers["far-1"])
end
print("Five court compositions, clearance and local instance cap passed")
