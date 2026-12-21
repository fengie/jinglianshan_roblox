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
for _,hz in {20,30,60,144,240} do
    for phase=0,99 do
        local swing,count={0,false},0
        for i=0,hz do
            local t=(i+phase/100)/hz
            local pose,hit,trail
            pose,hit,trail,swing=palmFrame(swing,t,false)
            if hit then
                count+=1
                assert(pose==1 and trail and t>=.31 and t<=.36)
            end
            if not swing then
                assert(t>=.67 and pose==0 and not trail)
                break
            end
        end
        assert(count==1 and not swing)
    end
end
for _,t in {.16,.31,.40,.41,.67,.81} do
    for _,cancel in {true,false} do
        local pose,hit,trail,remaining=palmFrame({0,false},t,cancel)
        if cancel or t>=.41 then
            assert(pose==0 and not hit and not trail and not remaining)
        else
            assert(hit==(t>=.31) and trail and remaining)
        end
    end
end
local recovery,again,trace,active=palmFrame({0,true},.48,false)
assert(recovery>0 and recovery<1 and not again and not trace and active)
local actor,body={Parent=true},{Health=100,Sit=false}
local function free() return false end
assert(not palmBlocked(actor,body,free))
assert(palmBlocked(actor,body,function() return true end))
assert(palmBlocked({},body,free))
assert(palmBlocked(actor,{Health=0},free))
assert(palmBlocked(actor,{Health=100,Sit=true},free))
print("Palm contact, interruption and recovery passed at 500 frame offsets")
local b={time=0,left=3}
assert(not spend(b,0,151))
for i=1,128 do assert(spend(b,0,100)==(i<=3)) end
assert(not spend(b,.19,1) and spend(b,.21,1))
assert(spend(b,999,1) and b.left==2)
print("Landing thresholds, palm timing, camera cull, burst limit and recovery passed")

for _,yaw in {0,.75,1.57,3.14,4.4} do
    local front=vector.create(math.sin(yaw),0,-math.cos(yaw))
    local right=vector.create(math.cos(yaw),0,math.sin(yaw))
    for _,axis in {{1,0},{-1,0},{0,1},{0,-1}} do
        for _,pitch in {0,1.3,math.pi/2} do
            local look=front*math.cos(pitch)+vector.create(0,math.sin(pitch),0)
            local face,dir=dashBasis(look,right,axis[1],axis[2])
            assert(vector.dot(face,front)>.9999 and vector.dot(dir,right*axis[1]+front*axis[2])>.9999)
        end
    end
end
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
for count=0,1000 do
    local slots,rate=cloudBudget(count)
    assert(slots<=32 and slots<=count and slots*rate<=16.001)
    if count>0 then assert(slots>0 and rate>0) end
end
print("Camera-relative dash, wind coverage and cloud emission budget passed")

for _,side in {-1,1} do
    for i=0,6 do
        local x,y,z,w=bankProfile(true,side*(61+20*i),9+i*10,-284+i*2,37+i*5)
        assert(x*side>=69 and x*side<=130 and y>=32 and y<=72)
        assert(z>=-112 and z<=-90 and w>=55 and w<=73)
    end
end
local x,y,z,w=bankProfile(false,0,15,-145,980)
assert(x==0 and y==15 and z==-145 and w==110)
