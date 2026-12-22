-- Drive real input handlers. Record orientation and distance without a renderer.
local function signal()
    return {Connect=function(self,callback) self.fire=callback end}
end
local input={InputChanged=signal(),InputEnded=signal(),WindowFocusReleased=signal()}
local game={GetService=function(_,key) assert(key=="UserInputService") return input end}
local reset={Activated=signal()}
local hint={}
local Instance={new=function(key) if key=="TextLabel" then return hint end assert(key=="TextButton") return reset end}
local Enum={UserInputType=setmetatable({},{__index=function(_,key) return key end}),Font={}}
local UDim2={new=type,fromOffset=type}
local Color3={fromHex=type}
local mt={}
local function xy(x,y)
    return setmetatable({X=x,Y=y,Magnitude=math.sqrt(x*x+y*y)},mt)
end
mt.__add=function(a,b) return xy(a.X+b.X,a.Y+b.Y) end
mt.__sub=function(a,b) return xy(a.X-b.X,a.Y-b.Y) end
mt.__mul=function(a,b) return xy(a.X*b,a.Y*b) end
mt.__div=function(a,b) return xy(a.X/b,a.Y/b) end
mt.__index=function(a) return a/a.Magnitude end
local Vector2={new=xy,zero=xy(0,0)}
local CFrame={}
local product={__mul=function(a,b)
    if b.yaw then a.yaw,a.pitch=b.yaw,b.pitch else a.distance=b.distance end
    return a
end}
function CFrame.new(target,_,distance)
    return setmetatable({target=target,distance=distance},product)
end
function CFrame.fromOrientation(pitch,yaw)
    return {pitch=pitch,yaw=yaw,RightVector=xy(1,0),UpVector=xy(0,1)}
end
local bind=(function()
-- CAMERA
end)()
local visibility=signal()
local panel={GetPropertyChangedSignal=function() return visibility end}
local camera={FieldOfView=35}
local view={CurrentCamera=camera,AbsoluteSize=xy(300,200),InputBegan=signal(),InputChanged=signal()}
local frame,clear
local function home()
    frame(xy(0,0),{X=0,Z=10,Magnitude=10,Unit={Y=0}})
end
frame,clear=bind(view,panel,home)
assert(hint.Visible and string.find(hint.Text,"Drag"))
home()
local function event(kind,x,y,z)
    return {UserInputType=kind,Position={X=x,Y=y,Z=z}}
end
local function move(x,y) input.InputChanged.fire(event("MouseMovement",x,y)) end
local start=camera.CFrame
move(30,10)
assert(camera.CFrame==start)
local left=event("MouseButton1",0,0)
view.InputBegan.fire(left)
move(31,14)
assert(camera.CFrame.yaw<0 and camera.CFrame.pitch<0)
assert(not hint.Visible)
move(32,10000)
assert(math.abs(camera.CFrame.pitch)<math.pi/2)
local yawBeforeRelease=camera.CFrame.yaw
input.InputEnded.fire(event("MouseButton1",32,10000))
assert(camera.CFrame.yaw==yawBeforeRelease)
view.InputBegan.fire(left)
input.InputEnded.fire(event("MouseButton1",24,0))
assert(camera.CFrame.yaw<yawBeforeRelease)
local released=camera.CFrame
move(30,12)
assert(camera.CFrame==released)
view.InputChanged.fire(event("MouseWheel",0,0,1))
assert(camera.CFrame.distance<10)
view.InputChanged.fire(event("MouseWheel",0,0,-2))
assert(camera.CFrame.distance>10)
view.InputBegan.fire(event("MouseButton2",0,0))
move(33,12)
assert(camera.CFrame.target.X<0 and camera.CFrame.target.Y>0)
input.WindowFocusReleased.fire()
local paused=camera.CFrame
move(40,12)
assert(camera.CFrame==paused)
reset.Activated.fire()
assert(camera.CFrame.distance==10 and camera.CFrame.target.Magnitude==0 and camera.CFrame.yaw==0 and camera.CFrame.pitch==0)
local a,b=event("Touch",10,10),event("Touch",40,10)
view.InputBegan.fire(a)
a.Position.X=20
input.InputChanged.fire(a)
local yaw=camera.CFrame.yaw
assert(yaw~=0)
view.InputBegan.fire(b)
b.Position.X=60
input.InputChanged.fire(b)
assert(camera.CFrame.distance==5 and camera.CFrame.target.X<0 and camera.CFrame.yaw==yaw)
input.InputEnded.fire(a)
b.Position.Y=20
input.InputChanged.fire(b)
assert(camera.CFrame.pitch~=0)
visibility.fire()
local closed=camera.CFrame
b.Position.Y=30
input.InputChanged.fire(b)
assert(camera.CFrame==closed)
clear()
home()
assert(camera.CFrame.distance==10 and camera.CFrame.target.Magnitude==0)
print("Preview gestures, cancellation and reset passed")
