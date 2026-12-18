-- Append choices only. Each saved digit indexes a stable list.
local A={default="2111122112",options={
    {"Skin","Ivory","Sand","Honey","Bronze","Umber","Ebony"},
    {"Hair","Topknot","Loose","Bound tail","Shaven"},
    {"Hair dye","Ink","Chestnut","Ash","Silver"},
    {"Robe","Pine","Cinnabar","Midnight","Rice paper","Wisteria","Slate"},
    {"Sash","Brass","Jade","Vermilion","Pearl","Charcoal"},
    {"Gaze","Resolute","Gentle","Narrow","Closed"},
    {"Eyes","Tea","Amber","Jade","Storm","Amethyst"},
    {"Mouth","Calm","Smirk","Stern","Smile"},
    {"Fringe","Parted","Swept","Wild","Bare"},
    {"Layers","Traveller","Scholar","Warden"},
}}
local colors={
    {"F2D5BA","E5BC98","C89163","A26949","784935","50332C"}, {},
    {"211F27","533632","66616A","DAD6C9"},
    {"24484A","753734","28334D","D5CBB8","604966","4E5961"},
    {"D4AA62","79AE9E","C56349","E9DCC4","302D37"}, {},
    {"5D3625","BA6F1C","23695F","3C5F86","7F4786"},
}
function A.expand(code)
    if type(code)=="string" and #code==5 then return code.."12112" end
    return code
end
function A.valid(code)
    code=A.expand(code)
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
    code=A.expand(code)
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
    local function cloth(base,name,size,x,y,z,c,angle,round,wedge)
        local p=Instance.new(if wedge then "WedgePart" else "Part")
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
        if wedge then p.CFrame*=CFrame.Angles(0,0,math.pi) end
        if base==head then p.Material=Enum.Material.SmoothPlastic end
        if not preview then
            local weld=Instance.new("WeldConstraint")
            weld.Part0,weld.Part1=base,p
            weld.Parent=p
        end
        p.Parent=outfit
    end
    local v=Vector3.new
    head.Color=skin
    -- One fixed face plane for classic and mesh heads. It turns with the existing neck.
    for _,d in head:GetChildren() do
        if d:IsA("Decal") then d.Transparency=1 end
    end
    local gaze,mouth,bangs,layers=code:byte(6)-48,code:byte(8)-48,code:byte(9)-48,code:byte(10)-48
    local ink=Color3.fromHex("211D25")
    cloth(head,"Face",v(1.06,.86,.26),0,-.035,-.504,skin)
    for _,sign in {-1,1} do
        local x=sign*.238
        local slant=sign*({16,-6,8,0})[gaze]
        cloth(head,"Brow",v(.31,.046,.025),x,.13,-.644,ink,slant)
        if gaze~=4 then
            local height=({.14,.184,.088})[gaze]
            cloth(head,"White",v(.246,height,.022),x,-.042,-.648,Color3.fromHex("FFF2DE"),slant*.5)
            cloth(head,"Iris",v(.109,height,.022),x*.9,-.043,-.664,dye(7),slant*.5)
            cloth(head,"Pupil",v(.05,height*.76,.022),x*.9,-.027,-.68,ink)
            cloth(head,"Lid",v(.291,.04,.027),x,height*.5-.035,-.689,ink,slant*.5)
        else
            cloth(head,"Lid",v(.26,.034,.025),x,-.04,-.65,ink,-sign*5)
        end
        cloth(head,"Mouth",v(.13,.029,.024),sign*.057,-.279+(if mouth==2 then sign*.014 else 0),-.648,
            ink,if mouth==2 then 14 else sign*({0,0,-10,16})[mouth])
    end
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
    if layers==2 then
        cloth(torso,"Stole",v(.32,2.52,.09),-.72,-.31,-.62,robe:Lerp(belt,.36))
        cloth(torso,"Pendant",v(.25,.25,.1),-.72,-1.41,-.7,belt,45)
        cloth(torso,"Mantle",v(2.22,2.9,.14),0,-.47,.65,robe)
    elseif layers==3 then
        for _,sign in {-1,1} do
            local arm=rig[if sign<0 then "Left Arm" else "Right Arm"]
            cloth(arm,"Guard",v(1.19,.46,1.23),0,.82,0,dark,sign*7)
            cloth(arm,"Braid",v(1.2,.08,1.24),0,.64,0,belt,sign*7)
        end
    else
        cloth(torso,"Wrap",v(2.16,.4,1.25),0,.91,0,robe:Lerp(dark,.47))
    end
    if cut~=4 then
        local sheen=hair:Lerp(Color3.fromHex("AB9E99"),.16)
        if bangs~=4 then
            for sign=-1,1,2 do
                cloth(head,"Temple",v(.195,if cut==2 then 1.32 else .81,.41),.56*sign,.023,-.47,hair,sign*7,false,true)
            end
            local locks=if bangs==1 then {{-.36,.41,-28},{-.19,.37,-18},{.32,.55,28},{.51,.4,14}}
                elseif bangs==2 then {{-.44,.36,7},{-.21,.51,33},{.015,.47,43},{.24,.36,43},{.43,.31,21}}
                else {{-.55,.55,-30},{-.29,.62,14},{-.075,.35,-8},{.13,.73,18},{.34,.44,6},{.54,.61,24}}
            for i,t in locks do
                cloth(head,"Fringe",v(.249,t[2],.33),t[1],.52-t[2]*.46,-.56,if i%3==0 then sheen else hair,t[3],false,true)
            end
        end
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
