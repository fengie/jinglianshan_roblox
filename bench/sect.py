"""Distant sect study. Coordinates are relative to the court axis in the workshop."""
from math import cos, sin, pi, atan2, hypot
from clouds import shape, bank
from kit import node, pose
from variety import Scope

AXIS = 1400
JADE, GOLD, TILE, WALL = "54fbe1", "ffd472", "123347", "f5e0c1"


def stroke(group, name, x, y, z, w, h, d, color, tilt=0, glow=False):
    return shape(group, name, (AXIS+x,y,z), (w,h,d), color, roll=tilt, glow=glow)


def summit(group, x, y, z, width):
    # Unequal stone ribs descend through the cloud shelf.
    for i,(offset,top,lean) in enumerate([(0,0,0),(-.29,-7,.12),(.32,-15,-.14),
                                          (-.51,-39,.17),(.55,-52,-.16)]):
        height = y+top+62
        tone = ("315462","436878","224756","507381","2c5960")[i]
        stroke(group,"Cliff",x+width*offset+sin(lean)*height/2,
               y+top-height*cos(lean)/2,z+i*2,width*(.58 if not i else .31),
               height,width*.49,tone,lean)
    for dy,scale,tint in [(0,.83,"4d6968"),(4,.94,GOLD),(6,1,WALL)]:
        stroke(group,"Court",x,y+dy,z,width*scale,2 if dy else 8,width*.72,tint)
    for side in (-1,1):
        stream = stroke(group,"Falls",x+side*width*.28,y-44,z+width*.36,
                        width*.035,98,1,"a6edef")
        stream["$properties"]["Transparency"] = .23


def hall(group, x, y, z, width, tiers):
    for i in range(tiers):
        w = width*(1-i*.16)
        h = w*.24
        stroke(group,"Hall",x,y+h/2,z,w*.68,h,w*.42,"a2382a")
        stroke(group,"Screen",x,y+h*.48,z+w*.215,w*.59,h*.76,1,"ffbb59",glow=True)
        for j in (-3,-1,1,3):
            stroke(group,"Pillar",x+j*w*.1,y+h/2,z+w*.24,w*.035,h,w*.04,"6f2724")
        y += h
        stroke(group,"Eave",x,y,z,w,.065*w,w*.58,TILE)
        stroke(group,"Lip",x,y-.026*w,z+w*.296,w,.018*w,1,GOLD)
        for side in (-1,1):
            for off,rise,angle in [(.55,.024,.37),(.65,.09,.79)]:
                stroke(group,"Wing",x+side*w*off,y+w*rise,z,w*.15,w*.052,w*.59,
                       TILE,side*angle)
            stroke(group,"Slope",x+side*w*.21,y+w*.1,z,w*.49,w*.068,w*.49,
                   "1b5b64",-side*.36)
        y += w*.17
        stroke(group,"Crest",x,y,z,w*.53,w*.034,w*.24,GOLD)
    stroke(group,"Finial",x,y+w*.12,z,w*.036,w*.24,w*.04,GOLD)


def crossing(group, a, b, *, clear_width=9):
    x,y,z = a
    dx,dy,dz = (v-u for u,v in zip(a,b))
    length = hypot(dx,dy,dz)
    yaw, pitch = atan2(-dz,dx), atan2(dy,hypot(dx,dz))
    c,s,u,v = cos(yaw),sin(yaw),cos(pitch),sin(pitch)
    rail = (clear_width+1)/2
    for dy2,side,tint in [(0,0,WALL),(3,-rail,GOLD),(3,rail,GOLD)]:
        p = stroke(group,"Span",x+dx/2+s*side,y+dy/2+dy2,z+dz/2+c*side,
                   length,1 if side else 2,1 if side else clear_width+2,tint)
        p["$properties"]["CFrame"][3:] = [c*u,-c*v,s,v,u,0,-s*u,s*v,c]


def array():
    lines = node("Folder")
    # A horizontal ward encloses the grounds. Twelve open diamonds mark its perimeter.
    for radius,count,tint in [(249,36,JADE),(239,36,GOLD)]:
        for i in range(count):
            a = 2*pi*i/count
            p = stroke(lines,"Orbit",radius*cos(a),247,radius*sin(a),
                       1.5,1.4,2*radius*sin(pi/count)/cos(pi/count)+.5,tint,glow=True)
            p["$properties"]["CFrame"][3:] = pose(0,0,0,-a)[3:]
    for i in range(12):
        a = i*pi/6
        x,z = 249*cos(a),249*sin(a)
        for side in (-1,1):
            for sign in (-1,1):
                stroke(lines,"Seal",x+side*3,247+sign*6,z,14,1.7,1.7,
                       GOLD,-side*sign*1.107,True)
        stroke(lines,"Ray",x,267,z,1,17 if i%3 else 34,1,JADE,glow=True)
    # Solar disk behind the high hall, seen through the two orbits from the pass.
    for i in range(32):
        a = i*pi/16
        stroke(lines,"Nimbus",87*cos(a),225+87*sin(a),-118,17.5,2,2,
               GOLD,a+pi/2,True)
        if i%2 == 0:
            stroke(lines,"Mark",99*cos(a),225+99*sin(a),-118,
                   22 if i%4==0 else 8,2,2,JADE,a,True)
    return lines


def assembly(scope, floor, z_front, aisle=32):
    """Two static delegations facing the hall. Keep their footprints seed independent."""
    group = node("Folder")
    for side in (-1,1):
        wing = scope.child("wing",side)
        for row in range(3):
            rank = wing.child("rank",row)
            cloth = wing.cycle("robe",row,("193649","365465","723535"))
            for col in range(5):
                x = side*(aisle/2+2+5*col)
                z = z_front+8*row
                h = rank.child("disciple",col).pick("height",(4.2,4.5,4.8))
                stroke(group,"Robe",x,floor+h/2,z,2.9,h,2.1,cloth)
                stroke(group,"Cap",x,floor+h+.8,z,1.6,1.6,1.6,"211c26")
    return group


def precinct(seed=7319):
    scene = node("Folder")
    scene["Formation"] = array()
    scene["Assembly"] = assembly(Scope(seed).child("court","high"),176,-22)
    sky = scene["Sea"] = node("Folder")
    for x,y,z,w in [(-235,91,82,237),(220,82,55,282),(0,57,116,346),
                    (-109,65,197,225),(138,46,219,258),(-96,119,-85,228),(165,126,-96,278)]:
        bank(sky,AXIS+x,y,z,w,54,"d6edf0" if z<100 else "a7cfd7")
    main = scene["HighCourt"] = node("Folder")
    summit(main,0,169,-53,161)
    hall(main,0,176,-76,85,3)
    for side in (-1,1):
        hall(main,side*58,176,-20,29,1)
        wing = scene["West" if side<0 else "East"] = node("Folder")
        y = 135 if side<0 else 147
        summit(wing,side*208,y,0,82)
        hall(wing,side*208,y+7,0,46,2)
        summit(wing,side*112,101,149,69)
        hall(wing,side*112,108,143,32,2)
        crossing(wing,(side*112,108,131),(side*53,176,-2),clear_width=24)
        crossing(wing,(side*173,y+7, 0),(side*66,176,-27))
        crossing(wing,(side*208,y+7,0),(side*112,108,149))
    # A full-size vista lost its rear half at low draw distance in Studio.
    # Scale geometry and camera together for this non-walkable workshop.
    for group in scene.values():
        if not isinstance(group, dict):
            continue
        for item in group.values():
            if not isinstance(item,dict) or item.get("$className") != "Part":
                continue
            props = item["$properties"]
            x,y,z = props["CFrame"][:3]
            props["CFrame"][:3] = [AXIS+(x-AXIS)*.4,y*.4,z*.4]
            if "Contour" in item:
                props = item["Contour"]["$properties"]
                props["Scale"] = [d*.4 for d in props["Scale"]]
            else:
                props["Size"] = [d*.4 for d in props["Size"]]
    return scene
