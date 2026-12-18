"""Full-scale mortal architecture samples, +Z toward the river."""
from math import atan2, sin, cos, hypot
from variety import Scope
from mounts import palace_column, pendant
from kit import node, pose, RGB

AXIS = -640
IVORY, RED, INK, BLUE = "e2d7bd", "992e20", "273443", "13606e"
GOLD, OCHRE, DARK = "ffc965", "da7925", "532326"


def block(parent, name, x, y, z, w, h, d, tint, *, solid, shadow=False,
          material="SmoothPlastic", roll=0, pitch=0):
    frame = pose(AXIS+x,y,z)
    if roll:
        c,s = cos(roll),sin(roll)
        frame[3:] = [c,-s,0,s,c,0,0,0,1]
    if pitch:
        c,s = cos(pitch),sin(pitch)
        frame[3:] = [1,0,0,0,c,-s,0,s,c]
    item = node("Part", Anchored=True, CanQuery=solid, CanTouch=False, CanCollide=solid,
                CastShadow=shadow, Size=[w,h,d], Color=RGB(tint), CFrame=frame, Material=material)
    parent[name+str(len(parent))] = item
    return item


def slope(parent, name, z1, y1, z2, y2, width, x=0, color=IVORY, height=1, *, solid):
    # Place the upper face on the endpoint line, even on a steep approach.
    angle = atan2(y1-y2,z2-z1)
    block(parent,name,x,(y1+y2-height*cos(angle))/2,(z1+z2-height*sin(angle))/2,
          width,height,hypot(z2-z1,y2-y1),color,pitch=angle,solid=solid)


def lantern(parent,x,y,z,anchor):
    layers = pendant(y,anchor,DARK,GOLD,RED)
    for i in (4,2,1,3,0):  # Preserve existing instance paths.
        layer = layers[i]
        block(parent,layer.name,x,layer.y,z,*layer.size,layer.color,material=layer.material, solid=layer.solid)


def roof(parent,x,y,z,w,d,rise,tile,trim):
    # Stagger the pitches of the apron and crown. Turn up both gable ends.
    for side in (-1,1):
        for a,b,low,high in [(0,.54,1,.29),(.54,1,.29,0)]:
            pitch = side*atan2(rise*(low-high),(b-a)*d/2)
            block(parent,"Tile",x,y+rise*(low+high)/2,z+side*d*(a+b)/4,
                  w,1.6,hypot((b-a)*d/2,rise*(low-high))+.6,tile,pitch=pitch,shadow=True, solid=False)
        block(parent,"Fascia",x,y-.75,z+side*d/2,w,.9,1,trim, solid=False)
        for i in range(3):
            tilt = side*(.18+i*.22)
            dx = w/2+(i+.5)*w*.032
            dy = w*(.002,.011,.029)[i]
            block(parent,"Sweep",x+side*dx,y+dy,z,w*.038,1.6,d*(1-i*.09),
                  tile,roll=tilt,shadow=True, solid=False)
            block(parent,"Glaze",x+side*dx,y+dy-.7,z+d*(1-i*.09)/2,
                  w*.038,.74,1,trim,roll=tilt, solid=False)
    block(parent,"Ridge",x,y+rise+.55,z,w+3,1.5,2.5,trim, solid=False)


def palace(walkable=False):
    p = node("Folder")
    block(p,"Dais",0,6,-146,194,12,92,IVORY,solid=True)
    slope(p,"Ascent",-100,12,-64,0,52, solid=True)
    for i in range(24):
        block(p,"Tread",0,.5*i+.25,-64.75-1.5*i,52,.5,1.5,
              "d8cbb5" if i%2 else "c5bcae", solid=False)
    for x in (-26,26):
        slope(p,"Parapet",-100,15,-64,3,1.6,x,height=3, solid=True)
        for i in range(7):
            block(p,"StairPost",x,2+i*2,-64-i*6,2,5,2,IVORY, solid=False)
    for side in (-1,1):
        block(p,"Rail",side*61,14,-101,68,1.4,1,IVORY,solid=True)
        for i in range(9):
            block(p,"Baluster",side*(29+i*8),14,-101,1.6,5,1.6,IVORY, solid=False)
        block(p,"WingWall",side*110,10,-155,52,20,5,RED,solid=True)
        block(p,"WallCap",side*110,20,-155,54,2,8,INK, solid=False)
    if walkable:
        block(p,"Rear",0,28,-177,158,32,2,RED,solid=True,shadow=True)
        for j in range(-4,5):
            block(p,"Silk",j*14,28,-175,11,21,1,"be8e50" if j%2 else "d9b576", solid=False)
            block(p,"Seal",j*14,29,-174,6,6,.6,RED,roll=.785, solid=False)
        for j,w in enumerate((42,36,30)):
            block(p,"Throne",0,13+2*j,-168,w,2,10,(IVORY,RED,GOLD)[j],solid=True)
        block(p,"Carpet",0,12.04,-147,30,.08,53,"993527", solid=False)
        for side in (-1,1):
            block(p,"Side",side*78,28,-155,2,32,42,RED,solid=True,shadow=True)
            block(p,"Front",side*50,28,-133,57,32,2,RED,solid=True)
            for i in range(4):
                x = side*(21+i*14)
                block(p,"Pillar",x,27,-159,3,30,3,RED,solid=True,shadow=True)
                lantern(p,x,34,-166,41.5)
    else:
        block(p,"InnerHall",0,28,-155,158,32,46,RED,solid=True,shadow=True)
    for i in range(-5,6):
        if walkable and abs(i)<2: continue
        x=i*14
        block(p,"Door",x,25,-131,12,26,1.8,DARK, solid=False)
        block(p,"Paper",x,29,-129.9,10,13,.5,"efac56", solid=False)
        for k in (-3,0,3):
            block(p,"Lattice",x+k,29,-129.5,.45,13,.45,RED, solid=False)
        for y in (24,32):
            block(p,"Crossbar",x,y,-129.4,10,.42,.42,RED, solid=False)
    for i in range(-6,7):
        if walkable and i==0: continue
        x = i*14
        layers = palace_column(12,41.5,RED,IVORY,GOLD,BLUE)
        for j in (1,0,2,3,4):
            layer = layers[j]
            block(p,layer.name,x,layer.y,-117.25,*layer.size,layer.color,solid=layer.solid,shadow=j==1)
        if i%2:
            lantern(p,x+7,37,-114,41.5)
    block(p,"Lintel",0,44,-147,180,5,69,BLUE,solid=walkable)
    block(p,"GoldBand",0,45,-112,182,.55,1,GOLD, solid=False)
    roof(p,0,47,-147,186,80,16,OCHRE,GOLD)
    if walkable:
        for x in range(-63,64,21):
            block(p,"RoofTruss",x,60,-147,3,18,44,BLUE,shadow=True,material="Wood", solid=False)
    else:
        block(p,"Clerestory",0,62,-147,142,12,47,BLUE,shadow=True, solid=False)
    for i in range(-7,8):
        block(p,"UpperBay",9*i,64,-123,7,4,1,RED, solid=False)
        block(p,"Inlay",9*i,64,-122,2,2,1,GOLD,roll=.785, solid=False)
    roof(p,0,69,-147,153,63,20,OCHRE,GOLD)
    return p


def bridge():
    p = node("Folder")
    for a,b,c,d in [(60,0,96,8),(96,8,120,8),(120,8,156,0)]:
        slope(p,"Deck",a,b,c,d,32,height=2, solid=True)
        for x in (-15,15):
            slope(p,"Guard",a,b+3.2,c,d+3.2,1.35,x,"b1aca2",3.3, solid=True)
            slope(p,"Coping",a,b+3.65,c,d+3.65,1.65,x,IVORY,.5,solid=False)
            for i in range((c-a)//6):
                y = b+(d-b)*i*6/(c-a)
                block(p,"Newel",x,y+2,a+i*6,1.8,5,1.8,IVORY, solid=False)
                block(p,"Carving",x,y+4.8,a+i*6,1.6,1.6,1.6,"b9b29e",roll=.785, solid=False)
    for side in (-1,1):
        block(p,"Pier",0,-3,108+side*37,31,8,18,"6a7176", solid=False)
        for i in range(6):
            block(p,"Arch",0,4.5-i*i*.30,108+side*(3+i*6),31,4,6.2,"949087", solid=False)
    return p


def house_plan(region, bank, slot, revision=0):
    street = region.child("street",bank)
    house = street.child("house",slot,revision)
    h = street.cycle("eaves",slot,(28,32,36)) + house.pick("coursing",(-1,0,1))
    return (h,region.pick("plaster",("e3cfa8","eaddc8","dad3ba")),
            street.pick("tile",(INK,"343846","344546")),
            house.pick("paper",("df9952","efb96c","ecc997")),
            house.pick("pitch",(7,9,11)),house.pick("bays",(3,4,5)))


def peak_plan(region, slot, revision=0):
    ridge = region.child("ridge",slot//4)
    crag = ridge.child("peak",slot,revision)
    # Hold a saddle open behind the palace. Higher summits frame the sides.
    x = slot*78+39+crag.pick("offset",range(-8,9))
    relief = ridge.pick("relief",(0,12,24))
    base = 103 if abs(x)<60 else ridge.cycle("crest",slot,(135,195,255))
    return x,base+relief+crag.pick("rise",range(20)),crag.pick("span",range(88,121)),crag


def shop(p,x,h,plaster,paper):
    # Both banks stand directly on the existing quay or paving. The central
    # aisle runs all the way from the canal edge to the back of the shop.
    block(p,"Back",x,h/2,21,37,h,2,plaster,solid=True,shadow=True,material="Brick")
    block(p,"Ceiling",x,h,35,37,1,30,DARK,solid=True,shadow=True,material="WoodPlanks")
    for sign in (-1,1):
        block(p,"Gable",x+sign*17.5,h/2,36,2,h,28,plaster,solid=True,shadow=True,material="Brick")
        block(p,"Jamb",x+sign*13,6,49,8,12,2,RED,solid=True,material="Wood")
    block(p,"Valance",x,13,51,38,1.5,9,INK,pitch=.25,material="Slate", solid=False)
    block(p,"Bench",x-12,1.1,34,5,2.2,16,DARK,solid=True,material="WoodPlanks")
    block(p,"Counter",x+8,1.75,32,12,3.5,4,DARK,solid=True,material="Wood")
    hatch = block(p,"ServingHatch",x+8,7.5,32,12,8,.6,paper,material="WoodPlanks", solid=False)
    hatch["Service"] = node("ProximityPrompt",ActionText="Raise shutter",ObjectText="Canal shop",
                            MaxActivationDistance=15,RequiresLineOfSight=False)


def frontage(side,region,bank,revisions,walkable=False):
    p = node("Folder")
    for i in range(3):
        x = side*(67+39*i)
        h,plaster,tile,paper,rise,bays = house_plan(region,bank,i,revisions.get((bank,i),0))
        if walkable:
            shop(p,x,h,plaster,paper)
        else:
            block(p,"Plaster",x,h/2,35,37,h,30,plaster,solid=True,shadow=True)
        for y in ((21,) if walkable else (7,21)):
            block(p,"Shop",x,y,50,36,12,1,DARK, solid=False)
            for bay in range(bays):
                j = (bay+.5)*34/bays-17
                block(p,"Shutter",x+j,y+1,50.6,27/bays,7,1,paper, solid=False)
                block(p,"Bar",x+j,y+1,51.2,.6,8,.5,RED, solid=False)
            block(p,"Awning",x,y+6,51,38,1.5,9,INK,pitch=.25, solid=False)
        for k in (-17,17):
            block(p,"Timber",x+k,13,53,1.5,26,1.5,DARK,solid=True)
            lantern(p,x+k*.72,9,53,13-2*sin(.25)/cos(.25)-.75/cos(.25))
        roof(p,x,h,35,32,36,rise,tile,"59525a")
    return p


def study(seed,revisions=None,walkable=False):
    revisions = revisions or {}
    region = Scope(seed).child("region","RiverCourt")
    scene = node("Folder")
    floor = scene["Square"] = node("Folder")
    block(floor,"Paving",0,-2,-20,344,4,160,"adaba3",solid=True,material="Slate")
    block(floor,"Quay",0,-2,189,344,4,66,"a39a8d",solid=True,material="Slate")
    block(floor,"Canal",0,-6,108,344,1,96,"3f7778",solid=True,material="Glass")
    for x in (-15,15):
        block(floor,"Inlay",x,.025,-2,1,.05,124,"e7d2aa", solid=False)
    for z in range(-60,60,12):
        block(floor,"Joint",0,.01,z,340,.02,.16,"75797a", solid=False)
    for x in (-33,33):
        block(floor,"Beacon",x,6,164,1.5,12,1.5,RED,solid=True)
        block(floor,"Arm",x,12,164,9,.7,1,INK, solid=False)
        lantern(floor,x+3,8,164,11.65)
    scene["Hall"] = palace(walkable)
    scene["StoneBridge"] = bridge()
    scene["EastBank"] = frontage(1,region,"east",revisions,walkable)
    scene["WestBank"] = frontage(-1,region,"west",revisions,walkable)
    for side in (-1,1):
        near = frontage(side,region,"near-east" if side>0 else "near-west",revisions,walkable)
        for obj in near.values():
            if isinstance(obj,dict) and obj.get("$className")=="Part":
                frame = obj["$properties"]["CFrame"]
                frame[2] = 216-frame[2]
                # Reflect the pitch or yaw of the roof on the opposite bank.
                for index in (5,8,9,10):
                    frame[index] *= -1
        scene["NearEast" if side>0 else "NearWest"] = near
    ridge = scene["Ridge"] = node("Folder")
    block(floor,"Foothill",0,-7,-225,730,14,250,"526967",solid=True,material="Slate")
    for i in range(-4,4):
        x,y,w,crag = peak_plan(region,i,revisions.get(('ridge',i),0))
        block(ridge,"Skirt",x,8,-211,w*1.4,49,58,"415957",roll=.18*(-1)**i, solid=False)
        for j,scale in enumerate((1,.76,.58)):
            # A fractured crest with a wider shoulder and a low spur.
            height = y*scale*(1,.88,.65)[j]
            tilt = (.11,-.24,.35)[j]*crag.pick("lean",(-1,1))
            cx = x+(j-1)*w*.32
            depth = -238-abs(i)*6-j*9
            if walkable: depth -= 30 + (i%3)*26 + j*19
            for tier in range(3):
                width = w*(.85,.58,.33)[tier]
                block(ridge,"Crag",cx-tilt*height*tier*.24,height*(.17+tier*.29),
                      depth,width,height*.48,width*1.12 if walkable else 34,("74929f","4f707e","456875")[j],roll=tilt, solid=False)
            block(ridge,"Crown",cx-tilt*height*.52,height*.95,depth,w*.26,
                  w*.26,w*.3 if walkable else 32,("74929f","4f707e","456875")[j],roll=.78, solid=False)
            block(ridge,"Spur",cx+w*.23,height*.37,depth+16,w*.29,
                  height*.94,22,("658594","405f71","395a65")[j],roll=tilt-.28, solid=False)
    return scene
