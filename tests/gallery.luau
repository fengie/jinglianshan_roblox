-- Drive the real gallery handlers with local doubles. No rendering or replication claims.
-- INVENTORY
local live, turns = 0, 0
local workspace = {}
for _,name in names do
    workspace[name] = {Clone = function()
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
    function b.Activated:Connect(callback) actions[b.Text] = callback buttons[b.Text] = b end
    return b
end
local button, browse = newButton("Walk"), newButton("Inspect")
local label, title, view, panel = {}, {}, {}, {}
local CFrame, UDim2, Color3 = {}, {new = function(...) return {...} end}, {fromHex = function() end}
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
print("288 gallery jumps, wrap, turn, resume, every model, exit and walk lock passed")
