-- Drive the actual Studio-only probes through a simulated hour.
local function signal()
    return {Connect=function(self,fn) assert(not self.fire) self.fire=fn end}
end
local studio=false
local run={Heartbeat=signal(),PreRender=signal(),IsStudio=function() return studio end}
local services={RunService=run,Stats={InstanceCount=99,DataSendKbps=17,
    GetTotalMemoryUsageMb=function() return 128 end},Players={GetPlayers=function() return {1,2} end,
        PlayerAdded=signal(),PlayerRemoving=signal()}}
local game={GetService=function(_,name) return services[name] end}
local count,report=0,nil
local residents,diagnostics,expectedSlow={},0,0
local input = {InputBegan=signal(),WindowFocused=signal(),WindowFocusReleased=signal()}
local Enum = {KeyCode={K="K",Y="Y",U="U",J="J"}}
Enum.AssetFetchStatus = {Success="ok",Failure="failed"}
local reads,mode = 0,"ok"
services.ContentProvider = {GetAssetFetchStatus=function(_,id)
    reads+=1
    if mode=="error" then error("private") end
    return if id=="private" then mode else "ok"
end}
local live=0
local Color3={fromRGB=function(r) return r end}
local Instance={new=function(kind)
    assert(kind=="SelectionBox")
    live+=1
    return {Destroy=function(self)
        assert(self.Parent and self.Adornee==self.Parent and self.Parent.Name~="HumanoidRootPart")
        self.Parent=nil
        live-=1
    end}
end}
local function parts()
    local list={{Name="HumanoidRootPart",IsA=function() return true end},{IsA=function() return false end}}
    for i=1,16 do table.insert(list,{Name="Part"..i,IsA=function(_,kind) return kind=="BasePart" end}) end
    return list
end
local player = {CharacterRemoving=signal(),Character={GetChildren=parts,GetAttribute=function() return false end}}
function player:GetAttribute(key) return self[key] end
local effects,rippleConnection,atLake = nil,nil,false
local motions = {}
local workspace = {FindFirstChild=function() return effects end}
local function inLake() return atLake end
local calls,warnings,fail = 0,0,nil
local function warn() warnings+=1 end
local function selectView(key)
    assert(key=="K")
    calls+=1
    if fail=="late" then return end
    atLake = not atLake
    if atLake then
        effects = {GetChildren=function() return table.create(6,{Name="Disciple"}) end}
        rippleConnection = {Connected=true}
        motions = table.create(6,true)
    else
        effects=nil
        if fail~="connection" then rippleConnection=nil end
        if fail~="motion" then table.clear(motions) end
    end
end
local elapsed, samples = 0, {}
local task = {wait=function(seconds)
    elapsed+=seconds
    if fail=="departure" and seconds==60 then
        services.Players.PlayerRemoving.fire()
        services.Players.PlayerAdded.fire()
    end
    if fail=="focus" then
        input.WindowFocusReleased.fire()
        input.WindowFocused.fire()
        fail=nil
    end
    -- Starting a second exercise while one is active must do nothing.
    input.InputBegan.fire({KeyCode="Y"},false)
    input.InputBegan.fire({KeyCode="U"},false)
    input.InputBegan.fire({KeyCode="J"},false)
    assert(live==0)
end}
local function start()
    local print=function(line)
        assert(not line:find("private"))
        if line:find("^Motion ") then
            diagnostics+=1
            assert(line:find("over33ms="..expectedSlow.." farSteps=0 maxGapMs=0.0 maxStepMs=0.00 rigs=0",1,true))
            return
        end
        report=line count+=1
        if line:find("^Lake .* cycle=") then table.insert(samples,elapsed) end
    end
    -- SAMPLE
end
start()
assert(not run.Heartbeat.fire and not run.PreRender.fire and not input.InputBegan.fire
    and not input.WindowFocused.fire and not input.WindowFocusReleased.fire
    and not services.Players.PlayerAdded.fire and not services.Players.PlayerRemoving.fire and not player.CharacterRemoving.fire)
studio=true
start()
local step=run.Heartbeat.fire or run.PreRender.fire
if run.PreRender.fire then
    local function window(excluded)
        local before,measured=count,diagnostics
        for _=1,1920 do step(1/64) end
        assert(count==before+1 and diagnostics==measured+(if excluded then 0 else 1))
        assert((report:find("Kit client excluded",1,true)~=nil)==excluded)
        assert(excluded==(report:find("frames=",1,true)==nil))
    end
    window(true) -- unknown on startup
    input.InputBegan.fire({KeyCode="K"},false)
    window(true)
    window(false)
    step(1/64)
    input.WindowFocusReleased.fire()
    input.WindowFocused.fire()
    for _=2,1920 do step(1/64) end
    assert(report:find("Kit client excluded",1,true))
    window(false)
    input.WindowFocusReleased.fire()
    window(true)
    window(true)
    input.WindowFocused.fire()
    window(true)
    window(false)
    count=0
    print("Unknown, mixed, inactive and restored client windows passed")
    local roster=services.Players
    roster.GetPlayers=function() return {player,{}, {Character=player.Character},{Character=player.Character}} end
    local function toggle() input.InputBegan.fire({KeyCode="J"},false) end
    input.InputBegan.fire({KeyCode="J"},true)
    assert(live==0)
    player.BrowsingGallery=true
    for _,code in {"Y","U","J"} do input.InputBegan.fire({KeyCode=code},false) end
    assert(live==0 and calls==0,"Studio probe escaped Browse")
    player.BrowsingGallery=nil
    for _,stop in {toggle,player.CharacterRemoving.fire,roster.PlayerRemoving.fire,roster.PlayerAdded.fire} do
        toggle()
        assert(live==30)
        input.InputBegan.fire({KeyCode="Y"},false)
        assert(calls==0)
        window(true)
        window(true)
        stop()
        assert(live==0)
        window(true)
        window(false)
    end
    for _=1,100 do toggle() toggle() end
    assert(live==0)
    window(true)
    window(false)
    count=0
    print("Body box limits, teardown and clean sample recovery passed")
    local original=player.Character
    local list=parts()
    for i=3,#list do
        list[i].IsA=function() return true end
        list[i].MeshId=if i==3 then "private" else "other"
    end
    player.Character={GetChildren=function() return list end}
    for _,state in {"failed","pending","error"} do
        mode=state
        local before=reads
        window(true)
        assert(reads==before+15)
        local expected=if mode=="failed" then "failed=1 unknown=0" elseif mode=="error" then "failed=0 unknown=15" else "failed=0 unknown=1"
        assert(report:find("Body meshes parts=15 meshes=15 "..expected,1,true),report)
        mode="ok"
        window(true)
        assert(report:find("Body meshes recovering",1,true))
        window(false)
    end
    toggle()
    assert(live==30 and report:find("Body snapshot peer",1,true))
    player.CharacterRemoving.fire()
    player.Character=nil
    window(true)
    assert(live==0)
    window(true)
    assert(report:find("no character",1,true))
    player.Character=original
    window(true)
    window(false)
    count=0
    print("Mesh failures, unknown status, replacement and clean boundaries passed")
end
if run.Heartbeat.fire then
    local roster=services.Players
    for _,events in {{roster.PlayerRemoving,roster.PlayerAdded},{roster.PlayerAdded},{roster.PlayerRemoving}} do
        step(1/16)
        for _,event in events do if event.fire then event.fire() end end
        for _=1,1916 do step(1/64) end
        assert(count==1 and report=="Kit server excluded. Players changed during window.",report)
        for _=1,1920 do step(1/64) end
        assert(count==2 and report:find("players=2 steps=1920 over50ms=0 maxMs=15.6",1,true))
        count=0
    end
    print("Server join, leave, replacement and clean recovery passed")
end
for window=1,120 do
    -- Binary fractions sum to exactly 30 seconds. Alternate smooth and stalled.
    local slow=window%2==1
    expectedSlow=if slow then 128 else 0
    for _=1,(slow and 1408 or 1920) do step(1/64) end
    assert(count==window-(slow and 1 or 0))
    if slow then for _=1,128 do step(1/16) end end
    assert(count==window and report:find("instances=99") and report:find("processMB=128.0",1,true))
    assert(report:find(slow and "over50ms=128 " or "over50ms=0 "))
    if run.PreRender.fire then
        assert(report:find(slow and "p50Ms=16.0 p95Ms=62.5" or "p50Ms=16.0 p95Ms=16.0",1,true))
    else
        assert(report:find("players=2") and report:find("sendKbps=17"))
    end
end
print("Studio-only probe, 120 windows and counter resets passed",report)

if run.PreRender.fire then
    local fire=input.InputBegan.fire
    fire({KeyCode="Y"},true)
    assert(calls==0)
    for _,fault in {"late","connection","motion"} do
        fail=fault
        calls=0
        fire({KeyCode="Y"},false)
        assert(calls==(if fault=="late" then 1 else 2))
        rippleConnection=nil
        table.clear(motions)
    end
    assert(warnings==3)
    fail="focus"
    calls,count=0,0
    fire({KeyCode="Y"},false)
    assert(warnings==4 and count==10 and calls==48 and not atLake and not effects)
    fail=nil
    calls,count=0,0
    elapsed,samples=0,{}
    fire({KeyCode="Y"},false)
    assert(report=="Lake recovery complete" and count==11 and warnings==4 and calls==48)
    assert(elapsed==282 and #samples==9)
    local active=table.clone(samples)
    fail="departure"
    fire({KeyCode="U"},false)
    assert(warnings==5 and report=="Lake idle started")
    fail="focus"
    calls,count=0,0
    fire({KeyCode="U"},false)
    assert(warnings==6 and count==10 and calls==0)
    fail=nil
    elapsed,samples,count=0,{},0
    fire({KeyCode="U"},false)
    assert(report=="Lake idle complete" and count==11 and warnings==6 and calls==0)
    assert(elapsed==282 and #samples==9)
    for i,t in active do assert(samples[i]==t) end
    print("Idle and active schedules matched at nine samples, departure and focus loss rejected")
    print("24 round trips, interrupted requests, retained motion and callback rejection, restart passed")
end
