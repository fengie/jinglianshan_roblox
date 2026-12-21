local active,live,created = true,0,0
local Instance,Color3,Vector3 = {},{fromRGB=vector.create},{new=vector.create}
function Instance.new(kind)
    if kind=="PointLight" then return {} end
    assert(kind=="Attachment" and live==0)
    live += 1
    created += 1
    return {Destroy=function() live -= 1 end}
end
local function pivot(x)
    return {Position=vector.create(x,0,0),CFrame={VectorToObjectSpace=function(_,v) return v end}}
end
local steam,spice = pivot(0),pivot(12)
local displays = {GetChildren=function() return {{},{PrimaryPart=steam},{PrimaryPart=spice}} end}
local workspace = {FindFirstChild=function(_,name) assert(name=="Exhibits") return displays end}
-- KEY
local visitor = {Position=vector.create(0,4,10)}
for _,hour in {12,17.55,6.42} do exhibitLight(visitor,hour) end
assert(created==0)
for tick=1,120 do exhibitLight(visitor,0) end
assert(created==1 and socket.Parent==steam and socket.Archivable==false)
visitor.Position=vector.create(12,4,10)
exhibitLight(visitor,23)
assert(created==2 and socket.Parent==spice)
for _,reason in {"day","leave","reset","disabled","unloaded"} do
    active=true
    exhibitLight(visitor,0)
    assert(live==1)
    local body=visitor
    if reason=="leave" then body={Position=vector.create(100,4,10)}
    elseif reason=="reset" then body=nil
    elseif reason=="disabled" then active=false
    elseif reason=="unloaded" then displays=nil end
    exhibitLight(body,if reason=="day" then 12 else 0)
    assert(live==0 and not socket,reason)
end
print("Exhibit light selection, reuse and recovery passed")
