"""Generate the editable place, including scenery visible before Play."""
from bench.place_origin import add_origin
import json
import math
import random
import subprocess
import sys
from pathlib import Path

rng = random.Random(36)
out = Path("dist")
out.mkdir(exist_ok=True)
world = {"$className": "Workspace", "$properties": {"StreamingEnabled": False}}
folders = {}
for name in ("Stations", "Trail", "Grove", "Clouds", "Shrines", "Valley"):
    world[name] = folders[name] = {"$className": "Folder"}
ink, gold, cinnabar, paper = "242637", "e5ad54", "ad3930", "fff0cf"
stone, pine, wood = "807675", "215659", "552d2a"


def rgb(color):
    return [x / 255 for x in bytes.fromhex(color)]


def part(group, name, pos, size, color, material="Slate", yaw=0, solid=False,
         shape="Block", kind="Part", **extra):
    folder = folders[group]
    key = name or group + str(len(folder))
    assert key not in folder
    c, s = math.cos(yaw), math.sin(yaw)
    props = dict(Anchored=True, CanCollide=solid, Size=size, Material=material,
                 Color=rgb(color), CFrame=[*pos, c, 0, s, 0, 1, 0, -s, 0, c], **extra)
    if kind == "Part":
        props["Shape"] = shape
    folder[key] = {"$className": kind, "$properties": props}
    return folder[key]


def shrine(pos, bell=False):
    x, y, z = pos
    for sign in (-1, 1):
        for height, width, h, col in [(4, 1, 8, cinnabar), (0.5, 1.6, 1, ink), (7, 1.2, .4, gold)]:
            part("Shrines", "", (x+sign*5, y+height, z), (width,h,width), col, "Wood")
        for i in range(4):
            part("Shrines", "", (x+sign*(6+i*.9), y+8+i*i*.14, z), (1, .65, 5), ink)
        part("Shrines", "", (x+sign*4, y+6, z), (1,1.6,1), "ff9955", "Neon")
    for i in range(4):
        part("Shrines", "", (x, y+8+i*.53, z), (13-i, .62, 5-i), ink)
    part("Shrines", "", (x, y+7.4, z), (15,.44,1.5), gold)
    if bell:
        for i, w in enumerate([4,3.4,3.2,3,2.5,1.6]):
            part("Shrines", "BellRim" if i==0 else "", (x,y+2+i*.88,z), (w,1,w), gold if i in (0,3) else "816044", "Metal", .78)


def tree(x, y, z, scale, red=False):
    part("Grove", "", (x,y+4*scale,z), (scale,8*scale,scale), wood, "Wood")
    for j in range(4):
        w = (9-j*1.7)*scale
        col = ("c34231" if red else pine) if j%2 else ("86262b" if red else "12383c")
        part("Grove", "", (x+math.sin(j)*scale, y+(5+j*1.7)*scale, z), (w,2*scale,w*.84),
             col, "Grass", rng.random()*3)


# Coordinates denote walkable surfaces. Each approach overlaps the landing.
sites = [(0,0,0), (0,8,-48), (-42,16,-90), (6,16,-125), (6,28,-184)]
for i,(x,y,z) in enumerate(sites):
    part("Trail", "Court"+str(i), (x,y-1,z), (30,2,26), stone, solid=True)
    part("Grove", "", (x,y-38,z), (29,72,26), "393f4e", yaw=.14)
    for side in (-1,1):
        tree(x+side*12,y,z+6,1.35,i%2==0)
        part("Trail","",(x+side*10,y+.05,z),(.22,.12,25),gold)
    for j in range(4):
        part("Trail","",(x,y+.04,z+6-j*4),(9,.1,3.8),"b4a696","Marble")
for i, ((x,y,z),(u,v,w)) in enumerate(zip(sites,sites[1:])):
    length = math.hypot(u-x,w-z)
    count = math.ceil(length/2.5)
    angle = math.atan2(u-x,w-z)
    for j in range(count):
        f = (j+.5)/count
        px, py, pz = x+f*(u-x),y+min(1,max(0,(f-.19)/.62))*(v-y),z+f*(w-z)
        bridge = i==2
        part("Trail",f"Step{i}_{j}",(px,py-.53,pz),(9,1,length/count+.12),
             wood if bridge else ("978982" if j%2 else stone), "Wood" if bridge else "Slate", angle, True)
        if .23<f<.77:
            for sign in (-1,1):
                a,b = px+sign*4.5*math.cos(angle),pz-sign*4.5*math.sin(angle)
                if bridge:
                    part("Trail","",(a,py+2,b),(.33,.42,3),cinnabar,"Wood",angle)
                if j%3==0:
                    part("Trail","",(a,py+1,b),(.65,2.4,.65),cinnabar,"Wood",angle)
                    part("Trail","",(a,py+2.45,b),(.65,.55,.65),gold,"Neon")
shrine((0,8,-54))
shrine(sites[-1],True)
part("Trail","Landing",(0,.15,7),(6,.3,6),stone,solid=True,kind="SpawnLocation",Neutral=True,Duration=0)
for name,i,dx,dz in [("Take",0,0,0),("Fork",1,0,0),("Carry",1,-7,0),("Spend",1,7,0),
                     ("Pines",2,0,0),("Falls",3,0,0),("Summit",4,0,6),("Bell",4,0,0),("Return",4,8,4)]:
    x,y,z = sites[i]
    x,z = x+dx,z+dz
    invisible = name in ("Summit","Fork","Bell")
    part("Stations",name,(x,y+3,z),(1.6,2,1.6),paper if name!="Spend" else "ff673b","Neon",
         Transparency=1 if invisible else .16)
    if name in ("Pines", "Falls"):
        lamp = folders["Stations"][name]["$properties"]
        lamp.update(Material="Wood", Color=rgb("483431"), Transparency=0)
    if not invisible:
        for offset,width,h,col in [(1,.75,2,ink),(2,2,.28,gold),(4,2.4,.42,cinnabar),(4.35,1.5,.32,ink)]:
            part("Shrines","",(x,y+offset,z),(width,h,width),col)
# Off-trail silhouettes and mist. Scenery never obstructs the route.
for side in (-1,1):
    for i in range(32):
        x = side*(rng.uniform(68,134) if side<0 else rng.uniform(180,235))
        z, y = rng.uniform(-270,35), rng.uniform(-8,73)
        w = rng.uniform(12,33)
        part("Clouds","",(x,y-68,z),(w,136,w),"414d60" if i%2 else "526373",yaw=rng.random())
        tree(x,y,z,1.7,i%7==0)
for i in range(9):
    part("Clouds","",(28+i*1.4,6,-125+i),(1.5,79,2),"bceae4","Glass",Transparency=.32)
part("Clouds","Mist",(0,-14,-100),(680,1,680),"c3d6d5","SmoothPlastic")
part("Clouds","Moon",(-32,71,-295),(54,54,54),"ffe2af","Neon",shape="Ball")
# East bank, one continuous court between the grove and the duel square.
part("Valley","Crossing",(23,-.5,0),(20,1,10),wood,"Wood",solid=True)
part("Valley","Bank",(95,-6,-15),(130,12,144),"586951","Grass",solid=True)
part("Valley","Road",(92,.02,0),(124,.04,9),"af997c")
for x in (17,24,30):
    for z in (-5,5):
        part("Valley","",(x,.9,z),(.7,1.8,.7),cinnabar)
        part("Valley","",(x,2,z),(.8,.6,.8),gold,"Neon")
shrine((43,0,0))
for x,z in [(61,-12),(87,-12),(127,-70)]:
    for i in (-1,1):
        for j in (-1,1):
            part("Valley","",(x+8*i,5,z+5*j),(1,10,1),cinnabar,"Wood")
        part("Valley","",(x+i*6,7,z+6),(1,2,1),"ff8652","Neon")
    for k in range(5):
        part("Valley","",(x,10+k*.8,z),(24-2*k,.86,16-3*k),ink if k else gold)
    part("Valley","",(x,1,z+5),(14,2,2),wood,"Wood",solid=True)
part("Valley","Market",(61,3,-7),(3,2,1),gold,"Metal")
part("Valley","Vein",(145,2,-13),(4,4,4),"66eac0","Neon",.7)
for i in range(9):
    part("Valley","",(144+7*math.cos(i),2,-18-4*math.sin(i)),(2,4+i%5,2),pine if i%2 else "65d9ae",yaw=i)
part("Valley","Arena",(95,.05,29),(48,.1,48),ink,"Marble",solid=True)
for i in (-1,1):
    for x,z,w,h in [(95+i*23,29,.4,46),(95,29+i*23,46,.4)]:
        part("Valley","",(x,.13,z),(w,.08,h),gold)
for i,(x,z) in enumerate([(54,-39),(87,-59),(120,-38),(145,-50)]):
    part("Valley",f"Wisp{i}",(x,3,z),(3,3,3),"ff724f","Neon",shape="Ball")
    for j in range(8):
        a=j*math.pi/4
        part("Valley","",(x+3*math.sin(a),.1,z+3*math.cos(a)),(2,.1,4),cinnabar,yaw=a)
for i in range(14):
    tree(36+9*i,0,-80+3*(i%3),1.6,i%3!=0)
for x,z in [(42,20),(55,27),(139,23),(150,33),(104,-38),(40,-52)]:
    tree(x,0,z,2.1,True)
tree_data = {"$className":"DataModel","Workspace":world,
    "Lighting":{"$className":"Lighting","$properties":{"Technology":"Voxel","LightingStyle":"Soft",
        "ClockTime":17.6,"Brightness":2.1,
        "OutdoorAmbient":rgb("838198"),"FogColor":rgb("cec1b8"),"FogStart":60,"FogEnd":410}},
    "ReplicatedStorage":{"$className":"ReplicatedStorage","Dao":{"$path":"../src/Dao.luau"},"Pulse":{"$className":"RemoteEvent"},"Trial":{"$path":"../src/Trial.luau"}},
    "ServerScriptService":{"$className":"ServerScriptService","Cultivation":{"$path":"../src/Cultivation.server.luau"},"Pilgrimage":{"$path":"../src/Pilgrimage.server.luau"}},
    "StarterPlayer":{"$className":"StarterPlayer","StarterPlayerScripts":{"$className":"StarterPlayerScripts",
        "Disciple":{"$path":"../src/Disciple.client.luau"},"Wayfinder":{"$path":"../src/Wayfinder.client.luau"}}}}
add_origin(tree_data, "Jinglianshan")
project = out/"mountain.project.json"
project.write_text(json.dumps({"name":"Jinglianshan","tree":tree_data}))
subprocess.run([sys.argv[1] if len(sys.argv)>1 else "rojo","build",str(project),"-o",str(out/"Jinglianshan.rbxlx")],check=True)
