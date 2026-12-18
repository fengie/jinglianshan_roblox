-- Append choices only. Each saved digit indexes a stable list.
local A={default="21112",options={
    {"Skin","Ivory","Sand","Honey","Bronze","Umber","Ebony"},
    {"Hair","Topknot","Loose","Bound tail","Shaven"},
    {"Hair dye","Ink","Chestnut","Ash","Silver"},
    {"Robe","Pine","Cinnabar","Midnight","Rice paper","Wisteria","Slate"},
    {"Sash","Brass","Jade","Vermilion","Pearl","Charcoal"},
}}
local colors={
    {"F2D5BA","E5BC98","C89163","A26949","784935","50332C"}, {},
    {"211F27","533632","66616A","DAD6C9"},
    {"24484A","753734","28334D","D5CBB8","604966","4E5961"},
    {"D4AA62","79AE9E","C56349","E9DCC4","302D37"},
}
function A.valid(code)
    if type(code)~="string" or #code~=#A.options then return false end
    for i,row in A.options do
        local v=code:byte(i)-48
        if v<1 or v>=#row then return false end
    end
    return true
end

-- Works on a bare R6 mannequin too. Clothes follow existing joints.
function A.dress(rig,code,preview)
    assert(A.valid(code))
    local head,torso=rig:FindFirstChild("Head"),rig:FindFirstChild("Torso")
    if not head or not torso then return end
    local old=rig:FindFirstChild("SectAttire")
    if old then old:Destroy() end
    for _,v in rig:GetChildren() do
        if v:IsA("Accessory") or v:IsA("Clothing") or v:IsA("ShirtGraphic")
            or v:IsA("CharacterMesh") or v:IsA("BodyColors") then v:Destroy() end
    end
    local outfit=Instance.new("Folder")
    outfit.Name="SectAttire"
    local function dye(i) return Color3.fromHex(colors[i][code:byte(i)-48]) end
    local skin,hair,robe,belt=dye(1),dye(3),dye(4),dye(5)
    local cut=code:byte(2)-48
    local dark=Color3.fromHex("252833")
    local function cloth(base,name,size,x,y,z,c,angle,round)
        local p=Instance.new("Part")
        p.Name=name
        p.Material=Enum.Material.Fabric
        p.Color=c
        p.CanCollide=false
        p.CanTouch=false
        p.CanQuery=false
        p.CastShadow=false
        p.Massless=true
        p.Anchored=preview==true
        p.Size=size
        if round then p.Shape=Enum.PartType.Ball end
        p.CFrame=base.CFrame*CFrame.new(x,y,z)*CFrame.Angles(0,0,math.rad(angle or 0))
        if not preview then
            local weld=Instance.new("WeldConstraint")
            weld.Part0,weld.Part1=base,p
            weld.Parent=p
        end
        p.Parent=outfit
    end
    local v=Vector3.new
    head.Color=skin
    torso.Color=robe
    cloth(torso,"Inner lapel",v(.21,1.13,.05),-.27,.51,-.52, dark,32)
    cloth(torso,"Cross collar",v(.22,1.82,.06),.07,.24,-.58,belt,-34)
    cloth(torso,"Sash",v(2.09,.32,1.21),0,-.59,0,belt)
    cloth(torso,"Knot",v(.32,.35,.16),.54,-.57,-.66,dark,45)
    for _,sign in {-1,1} do
        local side=if sign<0 then "Left" else "Right"
        local arm,leg=rig[side.." Arm"],rig[side.." Leg"]
        arm.Color=skin
        leg.Color=dark
        cloth(arm,"Sleeve",v(1.04,1.52,1.07),0,.24,0,robe)
        cloth(arm,"Cuff",v(1.07,.14,1.1),0,-.53,0,belt)
        cloth(leg,"Hem",v(.99,.88,1.08),0,.56,0,robe)
        cloth(leg,"Boot",v(1,.52,1.09),0,-.74,-.025,dark)
    end
    if cut~=4 then
        cloth(head,"Hair",v(1.35,.68,1.36),0,.36,.04,hair,0,true)
        cloth(head,"Nape",v(1.26,1.18,.72),0,.07,.37,hair,0,true)
        if cut==1 then
            cloth(head,"Knot",v(.68,.66,.68),0,.8,.17,hair,0,true)
            cloth(head,"Pin",v(1,.085,.09),0,.72,.19,belt,12)
        elseif cut==2 then
            cloth(head,"Locks",v(1.27,2.35,.45),0,-.68,.63,hair)
        else
            cloth(head,"Tie",v(.54,.25,.46),0,.31,.74,belt)
            cloth(head,"Tail",v(.46,1.83,.46),0,-.63,.82,hair,-8)
        end
    end
    outfit.Parent=rig
end
return A
