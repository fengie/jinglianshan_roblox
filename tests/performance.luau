-- Drive the actual Studio-only probes through a simulated hour.
local function signal()
    return {Connect=function(self,fn) assert(not self.fire) self.fire=fn end}
end
local studio=false
local run={Heartbeat=signal(),PreRender=signal(),IsStudio=function() return studio end}
local services={RunService=run,Stats={InstanceCount=99,DataSendKbps=17,
    GetTotalMemoryUsageMb=function() return 128 end},Players={GetPlayers=function() return {1,2} end}}
local game={GetService=function(_,name) return services[name] end}
local count,report=0,nil
local function start()
    local print=function(line) report=line count+=1 end
    -- SAMPLE
end
start()
assert(not run.Heartbeat.fire and not run.PreRender.fire)
studio=true
start()
local step=run.Heartbeat.fire or run.PreRender.fire
for window=1,120 do
    -- Binary fractions sum to exactly 30 seconds. Alternate smooth and stalled.
    local slow=window%2==1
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
