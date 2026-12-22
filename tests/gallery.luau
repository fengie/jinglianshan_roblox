-- Drive the real gallery handlers with local doubles. No rendering or replication claims.
-- INVENTORY
local live, turns = 0, 0
local workspace = {}
local rack = workspace
function workspace:FindFirstChild(name) return self[name] end
for _,name in names do
    workspace[name] = {Archivable = true, IsA = function(_,kind) return kind=="Model" end, Clone = function()
        live += 1
        assert(live == 1)
        return {Name = name, PivotTo = function() end, Destroy = function() live -= 1 end}
    end}
end
local Instance = {new = function() return {} end}
local actions, buttons = {}, {}
local function newButton(text)
    local b = {Text = text, Visible = true, Activated = {}}
    function b:Clone() return newButton(self.Text) end
    function b.Activated:Connect(callback) local key = b.Name or b.Text actions[key] = callback buttons[key] = b end
    return b
end
local button, browse = newButton("Walk"), newButton("Inspect")
local label, title, view, panel = {Text="PASS"}, {}, {}, {Visible=false}
local resize
panel.AbsoluteSize = {X=580,Y=670}
function panel:GetPropertyChangedSignal()
    return {Connect=function(_,fn) resize=fn end}
end
local CFrame, UDim2, Color3 = {}, {new = function(...) return {...} end}, {fromHex = function(color) return color end}
local index, angle, preview, busy = 1, 0, nil, false
local function frame() turns += 1 end
local function clearView() end
-- HANDLERS
local first = {Market="TeaCounter", Garden="StoneSeat", Craft="DyeVat", River="FruitCart", Road="Waystone", Shrine="ShrineRoof", Village="LatticeWall", Farm="RicePaddy"}
assert(#names == 64)
for group,expected in first do
    local tab = buttons[group]
    assert(tab.Position[3] == 1 and tab.Size[4] >= 44)
    assert(tab.Position[4] < buttons.Back.Position[4] - buttons.Back.Size[4])
    for _,width in {384, 640, 1024} do
        local w = tab.Size[1]*width + tab.Size[2]
        local x = tab.Position[1]*width
        assert(w >= 44 and x-w/2 >= 0 and x+w/2 <= width)
        for other in first do
            if other ~= group then
                assert(math.abs(x-buttons[other].Position[1]*width) > w)
            end
        end
    end
    for i = 1,#names do
        index = i
        actions[group]()
        assert(preview.Name == expected and string.find(title.Text, group))
        assert(panel.Visible and not button.Visible and not browse.Visible)
    end
end
local reached = {}
for g,group in groups do
    actions[group]()
    for slot=1,8 do
        local key = "Choice"..slot
        local name = names[(g-1)*8+slot]
        local cell = buttons[key]
        assert(cell.Text:gsub(" ","")==name and cell.Size[4]>=44)
        assert(cell.Position[4] == (if slot<=4 then -152 else -104))
        assert(cell.Position[1] == ((slot-1)%4+.5)/4)
        actions[key]()
        assert(preview.Name==name and cell.BackgroundColor3=="b1e2cf")
        assert(not reached[name])
        reached[name]=true
    end
end
actions.Shrine()
local saved = workspace.StonePagoda
workspace.StonePagoda = nil
actions.Choice6()
assert(title.Text:find("StonePagoda unavailable") and preview.Name=="ShrineRoof" and live==1)
workspace.StonePagoda = saved
actions.Choice6()
assert(preview.Name=="StonePagoda" and title.Text:find("46 / 64"))
actions.Back()
label.Text = "FAIL / walk"
saved.Archivable = false
actions.Inspect()
assert(browse.Text:find("StonePagoda unavailable") and not panel.Visible and live==0)
saved.Archivable = true
actions.Inspect()
assert(label.Text=="FAIL / walk" and browse.Text=="Inspect" and preview.Name=="StonePagoda")
for _,size in {{X=640,Y=310},{X=300,Y=480}} do
    panel.AbsoluteSize = size
    resize()
    local last = buttons.Choice8
    assert(last.Position[4]==(if size.X==300 then -152 else -104) and last.Size[1]*size.X+last.Size[2]>=44)
    assert(size.Y+view.Size[4]>=100 and title.Position[4]==view.Size[4]+52)
    assert((buttons.Choice1.Position[4]==-104)==(size.X==640))
    assert(preview.Name=="StonePagoda" and live==1)
end
-- Exercise the actual bounds across switches in both directions.
local trials = 0
for _,width in {520,420,460,503,504,599,600,640,800,1024,300,375,383,384} do
    for _,height in {240,280,303,304,351,352,399,400,419,420,540} do
        if width < 420 and height < 352 then continue end
        panel.AbsoluteSize = {X=width,Y=height}
        resize()
        local function pixels(pair)
            return pair[1]*width+pair[2], pair[3]*height+pair[4]
        end
        local vw,vh = pixels(view.Size)
        assert(vw>=110 and vh>=100, string.format("%dx%d preview %dx%d",width,height,vw,vh))
        local boxes = {{0,4,vw,4+vh}}
        local function check(b,minWidth,minHeight)
            local x,y = pixels(b.Position)
            local w,h = pixels(b.Size)
            local left,top,right = x-w/2,y-h,x+w/2
            assert(w>=minWidth and h>=minHeight and left>=0 and top>=0 and right<=width and y<=height)
            for _,box in boxes do
                assert(right<=box[1] or y<=box[2] or left>=box[3] or top>=box[4])
            end
            table.insert(boxes,{left,top,right,y})
        end
        check(title,110,if width<384 and height<400 then 20 else 48)
        for _,b in buttons do
            if b.Parent == panel then check(b,44,44) end
        end
        assert(#boxes==22 and preview.Name=="StonePagoda" and live==1)
        trials += 1
    end
end
print("Gallery layouts",trials)
actions.Market()
actions.Prev()
assert(preview.Name == "WindBell")
local before, start = turns, angle
actions.Turn()
assert(turns == before+1 and angle > start)
actions.Back()
assert(live == 0 and not panel.Visible and browse.Visible and button.Visible and label.Visible)
actions.Inspect()
assert(preview.Name == "WindBell")
for _,name in names do
    actions.Next()
    assert(preview.Name == name)
end
actions.Back()
busy = true
actions.Inspect()
assert(live == 0 and not panel.Visible)
print("64 direct selections, missing prop and reopen recovery, 512 gallery jumps, wrap, turn, resume, every model, exit and walk lock passed")

-- MAIN GALLERY
-- Exercise the shipped browser separately from the walk check above.
local function signal()
    return {Connect=function(self, fn) self.fire=fn end}
end
local strip = {}
local function text(_,label) return {Text=label,Activated=signal(),Destroy=function(self) self.dead=true end} end
local function pretty(key) return key end
local function accent() end
local screen={AbsoluteSize={X=1296,Y=804}, GetPropertyChangedSignal=signal}
local changed,query=signal(),""
local search=setmetatable({GetPropertyChangedSignal=function(_,key)
    assert(key=="Text")
    return changed
end,ReleaseFocus=function() end},{
    __index=function(_,key) if key=="Text" then return query end end,
    __newindex=function(self,key,value)
        if key~="Text" then rawset(self,key,value) return end
        if value~=query then query=value changed.fire() end
    end,
})
local Instance = {new=function() end}
local open, prev, nextItem, turn, close, home, go = text(),text(),text(),text(),text(),text(),text()
local rail, panel, method, title, camera = {},{UIScale={}},{},{},{}
local preview = {AbsoluteSize={X=340,Y=170}, GetPropertyChangedSignal=signal}
local player = {CharacterRemoving=signal(), SetAttribute=function(self,k,v) self[k]=v end}
local views = {GetAttribute=function() return true end, GetAttributeChangedSignal=signal}
local prompts = {Enabled=true}
player.Character={}
local visit = {OnClientEvent=signal(),calls=0,FireServer=function(self,key,id,origin)
    assert(origin and origin==player.Character)
    self.key,self.id=key,id
    self.calls+=1
end}
local taskTimeout
local task={delay=function(_,callback) taskTimeout=callback end}
local Enum = {ScrollingDirection={Y=1,X=2}}
local function xy(x,y) return {X=x,Y=y} end
local UDim2, Vector2 = {fromOffset=xy},{new=xy}
local function identity(a) return a end
local point = setmetatable({Magnitude=1},{__add=identity,__mul=identity})
point.Unit, point.Position = point, point
local function position() return point end
local CFrame = {identity=point,new=position,Angles=position,lookAt=position}
local Vector3 = {new=function(x,y,z)
    return setmetatable({X=x,Y=y,Z=z,Unit=point},getmetatable(point))
end}
local Color3 = {fromRGB=vector.create}
local rows, live, count = {},0,0
local catalogue = {GetChildren=function() return rows end}
local function addRow(name,value) table.insert(rows,{Name=name,Value=value}) end
local function find(self,key) return self[key] end
local tower = {}
local function towerFrame(y)
    return setmetatable({Position=point,Y=y},{__add=function(self,v) return towerFrame(self.Y+v.Y) end})
end
local kit, props = {FindFirstChild=find},{FindFirstChild=find}
local function addItem(name,kind)
    count += 1
    local rack = if kind then kit else props
    local item = {Name=name,IsA=function(_,class) return class=="Model" end,
        PrimaryPart=true,Archivable=true,FindFirstChild=find,Kind=kind and {Value=kind}}
    rack[name]=item
    function item:Clone()
        if not self.Archivable or self.nilCopy then return nil end
        live += 1
        local copy={Name=name,PrimaryPart=not self.incomplete,FindFirstChild=find,
            PivotTo=function(self) assert(self.PrimaryPart) end,
            GetBoundingBox=function() return point,point end,
            Destroy=function(self) assert(not self.dead) self.dead=true live -= 1 end}
        if name=="SteamTower" then
            for key,y in tower do copy[key]={CFrame=towerFrame(y),Position=Vector3.new(0,y,0)} end
        end
        return copy
    end
end
-- ROWS
Enum.CoreGuiType={Chat=1}
local core={enabled=true}
function core:GetCoreGuiEnabled(k) assert(k==1) return self.enabled end
function core:SetCoreGuiEnabled(k,v) assert(k==1) self.enabled=v end
local plays,voices=0,0
local guiService = {ReducedMotionEnabled=false}
local game = {GetService=function(_,name) assert(name=="GuiService") return guiService end}
Enum.PartType = {Ball="Ball"}
local vapour = {}
function Instance.new(kind)
    if kind=="Part" then
        local wisp={Destroy=function(self) assert(vapour[self]) vapour[self]=nil end}
        vapour[wisp]=true
        return wisp
    end
    if kind~="Sound" then return end
    voices+=1
    return {IsLoaded=true,Stop=function() end,Destroy=function() voices-=1 end,
        Play=function() plays+=1 end}
end
local tick,ready,sample
local heartbeat = {Connect=function(_,fn)
    assert(not tick)
    tick=fn
    return {Disconnect=function() tick=nil end}
end}
local residents = {study=function(kick)
    if not ready then return end
    live+=1
    return {Destroy=function() live-=1 end},function(t) sample={kick,t} return .8 end
end}
local function bindPreview()
    return function(target,offset) camera.CFrame = CFrame.lookAt(target+offset,target) end, function() end
end
-- CONTROLS
local function compareLight()
    local copy,view,yaw,pose,calls = model,camera.CFrame,angle,sample,visit.calls
    assert(light.Text=="Soft light" and preview.Ambient==vector.create(171,176,188))
    local original=preview.LightDirection
    for _,key in {{1,"West light"},{-1,"East light"}} do
        light.Activated.fire()
        assert(light.Text==key[2] and preview.LightDirection.X==key[1])
        assert(preview.LightDirection.Y==-.25 and preview.LightDirection.Z==-.18)
        assert(preview.Ambient==vector.create(85,93,112))
    end
    light.Activated.fire()
    local restored=preview.LightDirection
    assert(restored.X==original.X and restored.Y==original.Y and restored.Z==original.Z)
    assert(preview.Ambient==vector.create(171,176,188) and light.Text=="Soft light")
    assert(copy==model and view==camera.CFrame and yaw==angle and pose==sample and calls==visit.calls)
end
open.Activated.fire()
local first = model
local second = sections[1].names[2]
local source = props[second] or kit[second]
for _,fault in {"nilCopy","incomplete","Archivable","PrimaryPart"} do
    local old=source[fault]
    source[fault]=not old
    nextItem.Activated.fire()
    assert(model==first and slot==1 and live==1 and method.Text:find("unavailable"))
    source[fault]=old
end
nextItem.Activated.fire()
assert(model.Name==second and first.dead)
prev.Activated.fire()
source.Archivable=false
nextItem.Activated.fire()
go.Activated.fire()
assert(panel.Visible and model.Name==first.Name and not prompts.Enabled)
local previous=visit.id
search.Text="Steam Tower"
matches[1].Activated.fire()
assert(model.Name==first.Name and visit.id==previous)
search.Text=""
local oldTimeout=taskTimeout
home.Activated.fire()
assert(visit.calls==1)
visit.OnClientEvent.fire(previous,"Stand up to travel")
assert(panel.Visible and method.Text=="Stand up to travel" and live==1)
home.Activated.fire()
assert(visit.key=="Home" and visit.id~=previous)
visit.OnClientEvent.fire(previous,true)
oldTimeout()
assert(panel.Visible and method.Text=="Travelling...")
taskTimeout()
assert(panel.Visible and method.Text:find("unconfirmed"))
close.Activated.fire()
open.Activated.fire()
visit.OnClientEvent.fire(visit.id,true)
assert(panel.Visible)
go.Activated.fire()
local interrupted=visit.id
player.CharacterRemoving.fire()
player.Character={}
open.Activated.fire()
go.Activated.fire()
visit.OnClientEvent.fire(interrupted,true)
assert(panel.Visible and visit.id~=interrupted)
visit.OnClientEvent.fire(visit.id,true)
assert(visit.key==first.Name and live==0 and prompts.Enabled and views.Enabled)
source.Archivable=true
local key=first.Name
local rack=if props[key] then props else kit
local original=rack[key]
rack[key]=nil
visit.key=nil
prompts.Enabled=false
open.Activated.fire()
go.Activated.fire()
assert(not model and not visit.key and panel.Visible and not go.Visible)
rack[key]=original
close.Activated.fire()
assert(not prompts.Enabled and not player.BrowsingGallery)
open.Activated.fire()
assert(model.Name==key and go.Visible)
tabs[2].Activated.fire()
assert(model.Name==key and not tick)
ready=true
tabs[2].Activated.fire()
tick(.4)
assert(not sample[1] and sample[2]==.4)
go.Activated.fire()
assert(not tick and not visit.key)
nextItem.Activated.fire()
turn.Activated.fire()
assert(math.abs(sample[2]-.55)<.001)
compareLight()
prev.Activated.fire()
assert(sample[2]<.001)
chips[2].Activated.fire()
assert(sample[1] and tick and live==1 and not core.enabled)
tick(.78)
tick(.04)
assert(plays==0 and voices==1)
chips[3].Activated.fire()
tick(1.95)
tick(.05)
tick(.04)
assert(plays==1)
tick(1.98)
assert(plays==1)
prev.Activated.fire()
assert(plays==1 and not tick)
go.Activated.fire()
player.CharacterRemoving.fire()
assert(not tick and live==0 and core.enabled and voices==0)
core.enabled=false
open.Activated.fire()
assert(tick and sample[1])
tabs[1].Activated.fire()
assert(not tick and go.Text=="Visit exhibit")
local seen, patches=0,0
local kept=model
search.Text=".*"
assert(#matches==1 and matches[1].Text=="No match · Clear" and model==kept)
matches[1].Activated.fire()
assert(search.Text=="" and tabs[1].Visible and model==kept)
search.Text="sTeAm  ToWeR"
local stale=matches[1]
search.Text="spice"
stale.Activated.fire()
assert(stale.dead and model==kept)
matches[1].Activated.fire()
assert(model.Name=="SpiceBins" and sections[selected].name=="Food & Water")
assert(method.Text:find("scoop"))
local found=0
for i,row in sections do
    for j,name in row.names do
        search.Text=name:lower()
        assert(#matches>0 and not tabs[1].Visible)
        local hit
        for _,b in matches do if b.Text==name then hit=b end end
        assert(hit,name)
        hit.Activated.fire()
        assert(selected==i and slot==j and #matches==0 and tabs[i].Visible,name)
        if row~=motion then assert(model.Name==name) end
        found+=1
    end
end
assert(found==count+#motion.names)
search.Text="fruit"
close.Activated.fire()
open.Activated.fire()
assert(search.Text=="" and #matches==0 and tabs[1].Visible)
print("Find a piece passed",found)
for i,row in sections do
    if row==motion then continue end
    tabs[i].Activated.fire()
    local firstChoice=chips[1]
    for j,name in row.names do
        chips[j].Activated.fire()
        assert(chips[1]==firstChoice)
        turn.Activated.fire()
        assert(model.Name==name)
        assert(vent.Visible==(name=="SteamTower"))
        if name=="HerbRack" then assert(method.Text:find("sprigs")) end
        if name=="BookShelf" then assert(method.Text:find("books")) end
        if name=="SteamTower" then assert(method.Text:find("lid knock twice")) end
        if row.name=="Rain Court" then assert(method.Text:find("Visit either bay")) end
        if vent.Visible then
            local closed,grip=model.Lid0.CFrame,model.Handle0.CFrame
            vent.Activated.fire()
            tick(.16)
            assert(model.Lid0.CFrame.Y>6.8 and math.abs(model.Handle0.CFrame.Y-model.Lid0.CFrame.Y-.32)<.001)
            assert(model.Lid0.CFrame.Y==model.Lid1.CFrame.Y and model.Handle0.CFrame.Y==model.Handle1.CFrame.Y)
            tick(.50)
            local clouds=0
            for wisp in vapour do
                assert(wisp.Parent==preview and wisp.Transparency<1 and not wisp.CanCollide)
                clouds+=1
            end
            assert(clouds==6)
            local high = ventHeight
            turn.Activated.fire()
            assert(ventHeight==high and high>tower.Lid0+plumeHeight)
            compareLight()
            tick(1.31)
            assert(not tick and not next(vapour) and model.Lid0.CFrame==closed and model.Handle0.CFrame==grip)
            for key,y in tower do assert(model[key].CFrame.Y==y) end
            guiService.ReducedMotionEnabled=true
            vent.Activated.fire()
            assert(not tick and model.Lid0.CFrame.Y>closed.Y and vent.Text=="Clear steam")
            vent.Activated.fire()
            assert(not next(vapour) and model.Lid0.CFrame==closed)
            guiService.ReducedMotionEnabled=false
            vent.Activated.fire()
            nextItem.Activated.fire()
            assert(not tick and not next(vapour) and not vent.Visible)
            prev.Activated.fire()
            assert(model.Name==name and vent.Visible and not tick)
            local lid=tower.Lid1
            tower.Lid1=nil
            choose(i,j)
            assert(not vent.Visible and not method.Text:find("knock"))
            tower.Lid1=lid
            choose(i,j)
            assert(vent.Visible and method.Text:find("knock"))
        end
        local originalModel,originalAngle=model,angle
        compareLight()
        for _,size in {xy(1296,804),xy(320,568),xy(519,700),xy(520,700),xy(568,320)} do
            screen.AbsoluteSize=size
            resize()
            local vertical=size.X<520 and size.Y>size.X
            assert(search.Position.Y+search.Size.Y<=rail.Position.Y)
            assert(search.Position.X+search.Size.X<=(if vertical then strip else title).Position.X)
            assert(title.Position.X+title.Size.X<=light.Position.X)
            assert(light.Position.X+light.Size.X<=close.Position.X)
            assert(close.Position.X+close.Size.X<=panel.Size.X)
            assert(light.Position.Y+light.Size.Y<=preview.Position.Y)
            local axis=if vertical then "Y" else "X"
            local visible=0
            for k,b in chips do
                -- CanvasPosition is in displayed pixels, unlike button offsets.
                local start=b.Position[axis]-strip.CanvasPosition[axis]/panel.UIScale.Scale
                local finish=start+b.Size[axis]
                if finish>0 and start<strip.Size[axis] then
                    assert(start>=0 and finish<=strip.Size[axis],"partial button "..k.." at "..size.X)
                    visible+=1
                else
                    assert(k~=j,"lost selection")
                end
            end
            assert(visible==math.min(#chips,if vertical then 5 else 3))
            assert(model==originalModel and angle==originalAngle and slot==j)
        end
        if kit[name] and kit[name].Kind.Value=="Patch" then
            patches+=1
            assert(live==3)
            local right=kit[row.names[j%#row.names+1]]
            right.Archivable=false
            chips[j].Activated.fire()
            assert(live==1 and model.Name==name)
            right.Archivable=true
            chips[j].Activated.fire()
            assert(live==3)
        else
            assert(live==1)
        end
        seen+=1
    end
end
player.CharacterRemoving.fire()
assert(live==0 and not prompts.Enabled and views.Enabled and not player.BrowsingGallery)
assert(seen==count and patches>0 and voices==0 and not core.enabled)
print("Main gallery recovery passed",seen,patches)
