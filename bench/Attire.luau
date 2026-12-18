-- Append choices only. Each saved digit indexes a stable list.
local A={default="2212421421",options={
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
    {"24484A","922F36","28334D","D5CBB8","604966","4E5961"},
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
    local function cloth(base,name,size,x,y,z,c,angle,round,wedge,frame)
        local p=Instance.new(if wedge then "WedgePart" else "Part")
        p.Name=name
        p.Material=if name=='Boot' or name=='Wrap' then Enum.Material.Leather else Enum.Material.Plastic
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
        if frame then p.CFrame=base.CFrame*frame elseif wedge then p.CFrame*=CFrame.Angles(0,0,math.pi) end
        if base==head then p.Material=Enum.Material.SmoothPlastic end
        if not preview then
            local weld=Instance.new("WeldConstraint")
            weld.Part0,weld.Part1=base,p
            weld.Parent=p
        end
        p.Parent=outfit
        return p
    end
    local v=Vector3.new
    -- Keep R6 sizes and joints. Mesh offsets affect rendering only.
    local function shape(part,scale,offset,rounded)
        local mesh=part:FindFirstChildOfClass("SpecialMesh") or Instance.new("SpecialMesh")
        mesh.MeshType=if rounded then Enum.MeshType.Head else Enum.MeshType.Brick
        mesh.Scale,mesh.Offset=scale,offset
        mesh.Parent=part
    end
    head.Color=skin
    -- Normalize classic and mesh heads without resizing the physical rig.
    head.Transparency=1
    local face=cloth(head,"Portrait",v(1,1,1),0,0,0,skin)
    shape(face,v(1.14,1.15,1.14),v(0,0,0),true)
    for _,d in head:GetChildren() do
        if d:IsA("Decal") then d.Transparency=1 end
    end
    local gaze,mouth,bangs,layers=code:byte(6)-48,code:byte(8)-48,code:byte(9)-48,code:byte(10)-48
    local ink=Color3.fromHex("211D25")
    local trim=robe:Lerp(ink,.45)
    for _,sign in {-1,1} do
        local x=sign*.19
        local slant=sign*({13,-4,7,0})[gaze]
        cloth(head,"Brow",v(.19,.025,.022),x,.115,-.565,ink,slant)
        if gaze~=4 then
            local height=({.105,.13,.066})[gaze]
            cloth(head,"Iris",v(.083,height,.044),x,-.024,-.57,dye(7),0,true)
            cloth(head,"Lid",v(.177,.027,.027),x,height*.5-.024,-.588,ink,slant)
        else
            cloth(head,"Lid",v(.155,.025,.025),x,-.03,-.577,ink,-sign*6)
        end
        cloth(head,"Mouth",v(.129,.023,.022),sign*.059,-.226+(if mouth==2 then sign*.014 else 0),-.59,
            ink,if mouth==2 then 14 else sign*({0,0,-10,21})[mouth])
    end
    torso.Material=Enum.Material.Plastic
    torso.Color=robe
    shape(torso,v(.71,1,.84),v(0,0,0))
    cloth(torso,"Inner lapel",v(.11,.9,.042),-.23,.57,-.438,trim,31)
    cloth(torso,"Cross collar",v(.105,1.51,.05),.04,.3,-.47,belt,-31)
    cloth(torso,"Sash",v(1.47,.205,.97),0,-.365,0,belt)
    cloth(torso,"Jade",v(.17,.17,.09),.36,-.36,-.511,Color3.fromHex("87BAB0"),45)
    for _,sign in {-1,1} do
        local side=if sign<0 then "Left" else "Right"
        local arm,leg=rig[side.." Arm"],rig[side.." Leg"]
        arm.Color=skin
        leg.Color=trim
        local dx=-sign*.322
        shape(arm,v(.48,.62,.56),v(dx,-.36,0),true)
        shape(leg,v(.76,1,.78),v(-sign*.115,0,0))
        -- Short pitched shoulder into a long dark forearm. Keep the hand clear.
        local sleeve=cloth(arm,"Sleeve",v(1.08,.8,.82),dx-sign*.155,.44,0,robe,90+sign*9)
        sleeve.Shape=Enum.PartType.Cylinder
        cloth(arm,"Wrap",v(.566,.72,.63),dx,-.35,0,trim)
        cloth(arm,"Cuff",v(.64,.086,.7),dx,-.09,0,belt)
        cloth(leg,"Boot",v(.75,.41,.91),-sign*.112,-.795,-.04,dark)
        -- Independent panels follow each hip. A dark pleat shows between them.
        local panel=cloth(leg,"Panel",v(.76,1.92,1.04),sign*.016,.17,0,robe,sign*7)
        if not preview then
            local embroidery=Instance.new("SurfaceGui")
            embroidery.Face=Enum.NormalId.Front
            embroidery.CanvasSize=Vector2.new(100,250)
            embroidery.LightInfluence=1
            embroidery.MaxDistance=32
            local petals=Instance.new("TextLabel")
            petals.Size=UDim2.fromScale(1,1)
            petals.BackgroundTransparency=1
            petals.TextColor3=belt
            petals.TextTransparency=.57
            petals.TextSize=25
            petals.Text=if sign==1 then "   ✿\n✧\n   ✧\n ✿" else "✧\n    ✿\n✧\n   ✧"
            petals.Parent=embroidery
            embroidery.Parent=panel
        end
        cloth(leg,"Piping",v(.048,1.88,.035),-sign*.326,.126,-.53,belt,sign*7)
        cloth(leg,"Hem",v(.767,.07,1.05),sign*.126,-.716,0,belt,sign*7)
    end
    if layers==2 then
        cloth(torso,"Stole",v(.225,2.23,.075),-.55,-.24,-.562,robe:Lerp(belt,.36))
        cloth(torso,"Pendant",v(.165,.165,.08),-.55,-1.4,-.6,belt,45)
    elseif layers==3 then
        cloth(torso,"Guard",v(.68,.78,1.05),-.76,.625,0,dark,12,true)
        cloth(torso,"Braid",v(.081,1.43,.05),-.21,.285,-.526,belt,36)
    else
        cloth(torso,"Scarf",v(1.53,.49,1.24),0,.867,0,dark,0,true)
        for _,sign in {-1,1} do
            cloth(torso,"Fold",v(.255,1.02+sign*.21,.095),sign*.382,.454-sign*.105,-.56,dark,sign*5)
        end
    end
    if cut~=4 then
        local sheen=hair:Lerp(Color3.fromHex("AB9E99"),.16)
        if bangs~=4 then
            for sign=-1,1,2 do
                cloth(head,"Temple",v(.216,if cut==2 then 1.54 else .95,.44),.56*sign,-.17,-.421,hair,sign*9,true)
            end
            local locks=if bangs==1 then {{-.36,.41,-28},{-.19,.37,-18},{.32,.55,28},{.51,.4,14}}
                elseif bangs==2 then {{-.44,.36,7},{-.21,.51,33},{.015,.47,43},{.24,.36,43},{.43,.31,21}}
                else {{-.55,.55,-30},{-.29,.62,14},{-.075,.35,-8},{.13,.73,18},{.34,.44,6},{.54,.61,24}}
            for i,t in locks do
                cloth(head,"Fringe",v(.21,t[2]*1.35,.215),t[1],.545-t[2]*.54,-.554,if i%3==0 then sheen else hair,t[3],true)
            end
        end
        cloth(head,"Hair",v(1.47,.862,1.45),0,.362,.008,hair,0,true)
        cloth(head,"Nape",v(1.26,if cut==2 then 2.26 else 1.18,.72),0,if cut==2 then -.42 else .07,.37,hair,0,true)
        if cut==1 then
            cloth(head,"Knot",v(.68,.66,.68),0,.8,.17,hair,0,true)
            cloth(head,"Pin",v(1,.085,.09),0,.72,.19,belt,12)
        elseif cut==2 then
            -- Keep one long swept edge and one shorter return within the old two-piece budget.
            -- Local +Z is the wide root. The point falls on the outer edge.
            local function fall(name,side,width,length,angle,z,tint)
                local root=CFrame.new(side*.22,.24,z)*CFrame.Angles(0,0,math.rad(angle))
                local basis=CFrame.fromMatrix(Vector3.zero,-side*v(0,0,1),-side*v(1,0,0),v(0,1,0))
                cloth(head,name,v(.28,width,length),0,0,0,tint,0,false,true,root*CFrame.new(0,-length/2,0)*basis)
            end
            fall("Locks",1,.78,2.95,7,.66,hair)
            fall("Echo",-1,.69,2.19,3,.57,sheen)
            cloth(head,"Stone",v(.185,.17,.165),.25,.658,-.564,Color3.fromHex("A4D9CD"),0,true)
        else
            cloth(head,"Tie",v(.54,.25,.46),0,.31,.74,belt)
            cloth(head,"Tail",v(.46,1.83,.46),0,-.63,.82,hair,-8)
        end
    end
    outfit.Parent=rig
end
return A
