-- Drive the real gallery handlers with local doubles. No rendering or replication claims.
-- INVENTORY
local live, turns = 0, 0
local workspace = {}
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
-- HANDLERS
local first = {Market="TeaCounter", Garden="StoneSeat", Craft="DyeVat", River="FruitCart", Road="Waystone", Shrine="ShrineRoof"}
assert(#names == 48)
for group,expected in first do
    local tab = buttons[group]
    assert(tab.Position[3] == 1 and tab.Size[4] >= 44)
    assert(tab.Position[4] < buttons.Back.Position[4] - buttons.Back.Size[4])
    for _,width in {300, 640, 1024} do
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
assert(preview.Name=="StonePagoda" and title.Text:find("46 / 48"))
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
    assert(last.Position[4]==-104 and last.Size[1]*size.X+last.Size[2]>=44)
    assert(size.Y+view.Size[4]>=100 and title.Position[4]==view.Size[4]+52)
    assert((buttons.Choice1.Position[4]==-104)==(size.X==640))
    assert(preview.Name=="StonePagoda" and live==1)
end
actions.Market()
actions.Prev()
assert(preview.Name == "RibbonPillar")
local before, start = turns, angle
actions.Turn()
assert(turns == before+1 and angle > start)
actions.Back()
assert(live == 0 and not panel.Visible and browse.Visible and button.Visible and label.Visible)
actions.Inspect()
assert(preview.Name == "RibbonPillar")
for _,name in names do
    actions.Next()
    assert(preview.Name == name)
end
actions.Back()
busy = true
actions.Inspect()
assert(live == 0 and not panel.Visible)
print("48 direct selections, missing prop and reopen recovery, 288 gallery jumps, wrap, turn, resume, every model, exit and walk lock passed")
