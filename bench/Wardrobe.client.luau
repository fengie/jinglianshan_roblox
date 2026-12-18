local player=game.Players.LocalPlayer
local storage=game:GetService("ReplicatedStorage")
local style=require(storage:WaitForChild("Attire"))
local remote=storage:WaitForChild("CharacterSheet")
local gui=Instance.new("ScreenGui")
gui.Name="DiscipleRecord"
gui.DisplayOrder=7
gui.ResetOnSpawn=false
gui.Parent=player:WaitForChild("PlayerGui")
local function color(hex) return Color3.fromHex(hex) end
local ink,jade,gold,paper=color("14252D"),color("29444B"),color("E3B875"),color("F6E9D0")
local function box(parent,kind,name,x,y,w,h,bg,label,size)
    local b=Instance.new(kind)
    b.Name=name
    b.Position=UDim2.fromOffset(x,y)
    b.Size=UDim2.fromOffset(w,h)
    b.BorderSizePixel=0
    if bg then
        b.BackgroundColor3=bg
        Instance.new("UICorner",b).CornerRadius=UDim.new(0,6)
    else b.BackgroundTransparency=1 end
    if label then
        b.Font=Enum.Font.GothamMedium
        b.TextColor3=if bg==gold then ink else paper
        b.TextSize=size or 15
        b.Text=label
    end
    b.Parent=parent
    return b
end
local function button(parent,name,x,y,w,label,bg)
    return box(parent,"TextButton",name,x,y,w,36,bg or jade,label)
end
local open=button(gui,"Character",10,12,139,"N   Character")
local panel=box(gui,"Frame","Sheet",0,0,590,410,ink)
panel.Active=true
panel.Visible=false
panel.AnchorPoint=Vector2.new(.5,.5)
panel.Position=UDim2.fromScale(.5,.5)
local scale=Instance.new("UIScale",panel)
local function resize()
    local v=gui.AbsoluteSize
    scale.Scale=math.min(1,(v.X-12)/590,(v.Y-12)/410)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
resize()
box(panel,"TextLabel","Title",14,9,203,33,nil,"DISCIPLE   /   KUNLUN",16).TextColor3=gold
local status=box(panel,"TextLabel","Status",220,9,350,33,nil,"Loading",14)
local view=box(panel,"ViewportFrame","Portrait",18,50,198,242,color("44575C"))
view.Ambient=color("C3BEB3")
view.LightColor=color("FFE0B0")
view.LightDirection=Vector3.new(-1,-1,1)
local camera=Instance.new("Camera",view)
camera.FieldOfView=35
view.CurrentCamera=camera
local turn=button(panel,"Turn",18,300,198,"Turn portrait")
local stats=box(panel,"TextLabel","Stats",18,343,198,58,nil,"",14)
local values={}
local angle,draft,record=0,style.default,nil
local function rotate()
    camera.CFrame=CFrame.lookAt(Vector3.new(11*math.sin(angle),.55,-11*math.cos(angle)),Vector3.new(0,-.23,0))
end
turn.Activated:Connect(function() angle+=math.pi/4 rotate() end)
local function draw()
    local old=view:FindFirstChild("Preview")
    if old then old:Destroy() end
    local rig=Instance.new("Model")
    rig.Name="Preview"
    local function part(name,x,y,w,h)
        local p=Instance.new("Part")
        p.Name=name
        p.Size=Vector3.new(w,h,1)
        p.CFrame=CFrame.new(x,y,0)
        p.Anchored=true
        p.Parent=rig
        return p
    end
    local head=part("Head",0,1.5,1,1)
    local mesh=Instance.new("SpecialMesh",head)
    mesh.MeshType=Enum.MeshType.Head
    mesh.Scale=Vector3.new(1.25,1.25,1.25)
    Instance.new("Decal",head).Texture="rbxasset://textures/face.png"
    part("Torso",0,0,2,2)
    for _,side in {"Left","Right"} do
        local sign=if side=="Left" then -1 else 1
        part(side.." Arm",sign*1.5,0,1,2)
        part(side.." Leg",sign*.5,-2,1,2)
    end
    style.dress(rig,draft,true)
    rig.Parent=view
    for i,row in style.options do values[i].Text=row[draft:byte(i)-47] end
    rotate()
end
for i,row in style.options do
    local y=52+(i-1)*48
    box(panel,"TextLabel","Label"..i,229,y,82,36,nil,row[1],14)
    values[i]=box(panel,"TextLabel","Choice"..i,355,y,175,36,nil,"",16)
    for _,d in {-1,1} do
        local forward=d==1
        button(panel,(if forward then "Next" else "Prev")..i,if forward then 533 else 313,y,38,if forward then ">" else "<").Activated:Connect(function()
            local index=(draft:byte(i)-49+d)%(#row-1)+1
            draft=draft:sub(1,i-1)..index..draft:sub(i+1)
            draw()
        end)
    end
end
local reroll=button(panel,"Mix",238,300,158,"Try a blend")
local reset=button(panel,"Reset",405,300,166,"Undo changes")
local close=button(panel,"Close",238,354,115,"Close")
local apply=button(panel,"Apply",361,354,210,"Apply and save",gold)
local function undo()
    draft=if record and record.look~="" then record.look else style.default
    angle=0
    draw()
end
reset.Activated:Connect(undo)
reroll.Activated:Connect(function()
    draft=""
    for _,row in style.options do draft..=math.random(1,#row-1) end
    draw()
end)
local function toggle()
    panel.Visible=not panel.Visible
    if panel.Visible then undo() else
        local rig=view:FindFirstChild("Preview")
        if rig then rig:Destroy() end
    end
end
open.Activated:Connect(toggle)
close.Activated:Connect(toggle)
game:GetService("UserInputService").InputBegan:Connect(function(input,handled)
    if not handled and input.KeyCode==Enum.KeyCode.N then toggle() end
end)
local messages={Conflict="Newer save elsewhere. Rejoin to reload.",Unavailable="Cannot load. Rejoin to retry.",
    Incompatible="Unknown record. Saving disabled.",Retrying="Save delayed. Retrying automatically.",
    New="New character",Saving="Saving changes...",Saved="Saved",Loading="Loading",["Session only"]="Preview session only"}
local nextApply=0
apply.Activated:Connect(function()
    if not apply.Active or os.clock()<nextApply then return end
    nextApply=os.clock()+1.1
    remote:FireServer(draft)
end)
apply.Active=false
remote.OnClientEvent:Connect(function(state,data)
    local first=not record
    record=data
    status.Text=messages[state] or state
    apply.Active=data~=nil and state~="Conflict"
    apply.Text=if not apply.Active then "Preview only" elseif state=="Session only" then "Wear for session" else "Apply and save"
    open.Text=if state=="Conflict" or state=="Retrying" or not data then "N   Check save" elseif state=="New" then "N   Create" else "N   Character"
    if data then
        stats.Text=string.format("Contribution   %d     /     Herbs   %d\nDuties   %d     /     Practice   %d",data.points,data.herbs,data.completed,data.practice)
        if first and panel.Visible then undo() end
    end
end)
remote:FireServer()
