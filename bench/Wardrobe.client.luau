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
-- Reserve the left cell beside Travel and time of day. Keep startup chat clear.
local open=button(gui,"Character",0,0,90,"N  Character")
open.AnchorPoint=Vector2.new(.5,1)
open.Position=UDim2.new(.5,-96,1,-78)
open.Size=UDim2.fromOffset(90,31)
open.TextSize=13
-- Use the workshop stacking order so its raised travel menu covers every cell.
-- The isolated wardrobe remains usable without the workshop.
task.defer(function()
    local workshop=player.PlayerGui:WaitForChild("WorkshopViews",15)
    if workshop and open.Parent==gui then open.Parent=workshop end
end)
local panel=box(gui,"Frame","Sheet",0,0,708,488,ink)
panel.Active=true
panel.Visible=false
panel.AnchorPoint=Vector2.new(.5,.5)
panel.Position=UDim2.fromScale(.5,.5)
local scale=Instance.new("UIScale",panel)
local function resize()
    local v=gui.AbsoluteSize
    scale.Scale=math.min(1,(v.X-12)/708,(v.Y-12)/488)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
resize()
box(panel,"TextLabel","Title",14,9,280,33,nil,"DISCIPLE   /   KUNLUN",16).TextColor3=gold
local status=box(panel,"TextLabel","Status",310,9,386,33,nil,"Loading",14)
local view=box(panel,"ViewportFrame","Portrait",18,50,282,320,color("57696C"))
view.Ambient=color("C3BEB3")
view.LightColor=color("FFE0B0")
view.LightDirection=Vector3.new(-1,-1,1)
local camera=Instance.new("Camera",view)
camera.FieldOfView=35
view.CurrentCamera=camera
local turn=button(panel,"Turn",18,380,136,"Turn portrait")
local stats=box(panel,"TextLabel","Stats",18,421,282,54,nil,"",14)
local zoom=button(panel,"Zoom",164,380,136,"Face detail")
local values,controls={},{}
local closeUp=false
local section=1
local angle,draft,record=0,style.default,nil
local rotate
local inspect,clearView=require(storage:WaitForChild("PreviewCamera"))(view,panel,function()
    angle,closeUp=0,false
    rotate()
end)
rotate=function()
    local radius=if closeUp then 4.6 else 11
    local target=Vector3.new(0,if closeUp then 1.23 else -.23,0)
    inspect(target,Vector3.new(radius*math.sin(angle),if closeUp then .14 else .8,-radius*math.cos(angle)))
    zoom.Text=if closeUp then "Full figure" else "Face detail"
end
zoom.Activated:Connect(function() clearView() closeUp=not closeUp rotate() end)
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
    local y=106+(i-1)%5*54
    local group=box(panel,"Frame","Row"..i,310,y,383,40,nil)
    controls[i]=group
    box(group,"TextLabel","Label"..i,0,0,82,36,nil,row[1],14)
    values[i]=box(group,"TextLabel","Choice"..i,135,0,194,36,nil,"",16)
    for _,d in {-1,1} do
        local forward=d==1
        button(group,(if forward then "Next" else "Prev")..i,if forward then 337 else 88,0,42,if forward then ">" else "<").Activated:Connect(function()
            local index=(draft:byte(i)-49+d)%(#row-1)+1
            draft=draft:sub(1,i-1)..index..draft:sub(i+1)
            if i==10 then closeUp=false end
            draw()
        end)
    end
end
local main=button(panel,"Main",318,50,178,"Hair and robes")
local features=button(panel,"Face",506,50,184,"Face and layers")
local function selectPage(n)
    section=n
    closeUp=n==2
    for i,group in controls do group.Visible=(i<=5)==(n==1) end
    for i,b in {main,features} do
        b.BackgroundColor3=if i==n then gold else jade
        b.TextColor3=if i==n then ink else paper
    end
    angle=0
    clearView()
    rotate()
end
main.Activated:Connect(function() selectPage(1) end)
features.Activated:Connect(function() selectPage(2) end)
local reroll=button(panel,"Mix",318,380,85,"Mix")
button(panel,"Preset",409,380,87,"Cinnabar").Activated:Connect(function()
    draft=style.default
    selectPage(1)
    draw()
end)
local reset=button(panel,"Reset",506,380,184,"Undo changes")
local close=button(panel,"Close",318,431,115,"Close")
local apply=button(panel,"Apply",442,431,248,"Apply and save",gold)
local function undo()
    draft=if record and record.look~="" then style.expand(record.look) else style.default
    selectPage(section)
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
    open.Visible=not panel.Visible
    if panel.Visible then section=1 undo() else
        local rig=view:FindFirstChild("Preview")
        if rig then rig:Destroy() end
    end
end
open.Activated:Connect(toggle)
close.Activated:Connect(toggle)
game:GetService("UserInputService").InputBegan:Connect(function(input,handled)
    if not handled and input.KeyCode==Enum.KeyCode.N and not player:GetAttribute("BrowsingGallery") then toggle() end
end)
local messages={Conflict="Newer save elsewhere. Rejoin to reload.",Unavailable="Cannot load. Rejoin to retry.",
    Incompatible="Unknown record. Saving disabled.",Retrying="Save delayed. Retrying automatically.",
    New="New character",Saving="Saving changes...",Saved="Saved",Loading="Loading",["Session only"]="Preview session only"}
local nextApply=0
apply.Activated:Connect(function()
    if not apply.Active or os.clock()<nextApply then return end
    local rig=player.Character
    if not rig or not rig:FindFirstChild("Torso") then
        status.Text="Preview only. Use R6 to wear."
        return
    end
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
    open.Text=if state=="Conflict" or state=="Retrying" or not data then "N  Check save" elseif state=="New" then "N  Create" else "N  Character"
    if data then
        stats.Text=string.format("Contribution   %d     /     Herbs   %d\nDuties   %d     /     Practice   %d",data.points,data.herbs,data.completed,data.practice)
        if first and panel.Visible then undo() end
    end
end)
remote:FireServer()
