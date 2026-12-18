-- FLOW RULES
local taps={}
assert(not press(taps,"W",0))
assert(not press(taps,"W",.04))
taps.up=true
assert(not press(taps,"A",.1))
taps.up=true
assert(not press(taps,"A",.38))
taps.up=true
assert(press(taps,"A",.58))
assert(not press(taps,"A",.63))
assert(math.abs(distance(.05)-20)<.001 and math.abs(distance(.12)-48)<.001)
assert(distance(.18)>61 and distance(.30)==72 and distance(1)==distance(.30))
for _,hz in {20,30,60,144,240} do
    local t,total,prev=0,0,401
    while t<duration do
        local nextT=t+1/hz
        local step=distance(nextT)-distance(t)
        assert(step>=0 and step*hz<=400.001)
        if t>.1 then assert(step*hz<=prev+.001) end
        prev=step*hz
        total+=step
        t=nextT
    end
    assert(math.abs(total-72)<.001 and prev<15)
end
print("Release, timing, direction change, braking and distance at five rates passed")

assert(weight(4.99)==0 and weight(5)>0 and weight(8)<weight(32) and weight(500)==1)
assert(form(0)==0 and form(.18)<-.49 and form(.31)==1 and form(.67)==0)
local b={time=0,left=3}
assert(not spend(b,0,151))
for i=1,128 do assert(spend(b,0,100)==(i<=3)) end
assert(not spend(b,.19,1) and spend(b,.21,1))
assert(spend(b,999,1) and b.left==2)
print("Landing thresholds, palm timing, camera cull, burst limit and recovery passed")

local forward=dashClips.forward(.5)
local back=dashClips.back(.5)
local left,right=dashClips.side(.5,-1),dashClips.side(.5,1)
assert(forward.waist[1]<0 and back.waist[1]>0)
assert(left.waist[3]==-right.waist[3] and left.waist[3]~=0)
assert(left.leftHip[1]==right.rightHip[1])

-- Include world coordinates and real-sized epoch times. Check coverage, not just movement.
for n=0,719 do
    local t=1797550000+n*.25
    local x,z=math.sin(n*.023)*3100,math.cos(n*.039)*4300
    local seen,enabled,points={},0,{}
    for i=1,12 do
        local a,h,b=windCell(i,t,x,z)
        local u,_,v=windCell(i,t+.25,x,z)
        local dx,dz=a-x,b-z
        assert(math.abs(dx)<242 and math.abs(dz)<205 and h>=3 and h<=29)
        assert((u-a>2 and u-a<4) or u-a< -459)
        assert((v-b>.3 and v-b<1.2) or v-b< -382)
        for _,p in points do assert((a-p[1])^2+(b-p[2])^2>82^2) end
        table.insert(points,{a,b})
        if dx^2+dz^2>62^2 then
            enabled+=1
            seen[math.sign(dx)*2+math.sign(dz)]=true
        end
    end
    assert(enabled>=9 and seen[-3] and seen[-1] and seen[1] and seen[3],n)
end
for _,span in {116,250,480} do
    local item={span=span,rate=14/span,phase=0,seed=1.2,lift=5}
    local lo,hi,wraps=1,1,0
    local prev,_,_,_,alpha=billow(0,item)
    assert(alpha==0)
    for i=1,2400 do
        local x,y,w,h,a=billow(i/24,item)
        assert(math.abs(y)<=5 and w>=.75 and w<=1.25 and h>.65 and h<1.35)
        assert(a>=0 and a<=1)
        if x<prev then
            assert(a<.01 and alpha<.01)
            wraps+=1
        else assert(math.abs(x-prev-14/24)<.001) end
        lo,hi=math.min(lo,w),math.max(hi,w)
        prev,alpha=x,a
    end
    assert(wraps>=2 and hi-lo>.35)
end
print("Wind spacing, coverage, continuous travel and hidden wrap passed for 720 samples")
