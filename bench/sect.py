"""Shared full-scale precinct and isolated vista study. Coordinates are relative to the court axis in the workshop."""
from math import cos, sin, pi, atan2, hypot
from clouds import shape, bank
from kit import node, pose
from variety import Scope
from mounts import timber

AXIS = 1400
JADE, GOLD, TILE, WALL = "54fbe1", "ffd472", "123347", "f5e0c1"


def stroke(group, name, x, y, z, w, h, d, color, tilt=0, glow=False):
    return shape(group, name, (AXIS+x,y,z), (w,h,d), color, roll=tilt, glow=glow)


def solid(piece):
    piece["$properties"].update(CanCollide=True, CanQuery=True, CastShadow=True)
    return piece


def summit(group, x, y, z, width, walkable=False):
    # Unequal stone ribs descend through the cloud shelf.
    for i,(offset,top,lean) in enumerate([(0,0,0),(-.29,-7,.12),(.32,-15,-.14),
                                          (-.51,-39,.17),(.55,-52,-.16)]):
        height = y+top+62
        tone = ("315462","436878","224756","507381","2c5960")[i]
        stroke(group,"Cliff",x+width*offset+sin(lean)*height/2,
               y+top-height*cos(lean)/2,z+i*2,width*(.58 if not i else .31),
               height,width*.49,tone,lean)
    for dy,scale,tint in [(0,.83,"4d6968"),(4,.94,GOLD),(6,1,WALL)]:
        slab = stroke(group,"Court",x,y+dy,z,width*scale,2 if dy else 8,width*.72,tint)
        if walkable and dy == 6:
            solid(slab)["$properties"]["Material"] = "Marble"
    if walkable:
        # Rear buttresses and a ledge on each flank give the spire depth from the bridges.
        for side in (-1,1):
            for j in range(3):
                h = (y+48)*(.82-j*.15)
                rock = stroke(group,"Buttress",x+side*width*(.18+j*.13),h/2-48,
                              z+width*(-.33+j*.28),width*.38,h,width*.46,
                              ("33515d","43656b","567879")[j],side*(.08+j*.07))
                rock["$properties"]["Material"] = "Slate"
    for side in (-1,1):
        stream = stroke(group,"Falls",x+side*width*.28,y-44,z+width*.36,
                        width*.035,98,1,"a6edef")
        stream["$properties"]["Transparency"] = .23


def hall(group, x, y, z, width, tiers, walkable=False):
    for i in range(tiers):
        w = width*(1-i*.16)
        h = w*.24
        if walkable and i == 0:
            h = max(14,h)
            solid(stroke(group,"Rear",x,y+h/2,z-w*.21,w*.72,h,1.4,"872e26"))
            face = z-w*.21+1
            stroke(group,"Screen",x,y+h*.5,face,w*.57,h*.68,.5,"c49358")
            if w>40:
                for k in (-2,-1,0,1,2):
                    stroke(group,"Mullion",x+k*w*.105,y+h*.5,face+.5,.55,h*.7,.6,"542428")
                stroke(group,"Frieze",x,y+h*.69,face+.6,w*.58,.65,.65,"542428")
            if w>70:
                for k in range(12):
                    a = k*pi/6
                    stroke(group,"Sun",x+6*cos(a),y+10+6*sin(a),face+1,3.3,.55,.5,GOLD,a+pi/2)
                for level,width in enumerate((15,12,9)):
                    solid(stroke(group,"Altar",x,y+.7+level*1.4,face+4,width,1.4,4,
                                 ("653020",GOLD,TILE)[level]))
            for side in (-1,1):
                for depth in (-.16,.04,.24):
                    px,pz = x+side*w*.31,z+w*depth
                    for layer in timber(y,y+h-.065*w/2,w,GOLD,town=False):
                        piece = stroke(group,layer.name,px,layer.y,pz,*layer.size,layer.color)
                        if layer.solid:
                            solid(piece)
                stroke(group,"Lamp",x+side*w*.235,y+h-.065*w/2-1.5,z+w*.25,1.5,3,1.5,"ffae55",glow=True)
            stroke(group,"Runner",x,y+.04,z+w*.06,w*.31,.08,w*.51,"a6372d")
        else:
            core = stroke(group,"Hall",x,y+h/2,z,w*.68,h,w*.42,"a2382a")
            if walkable:
                solid(core)
            stroke(group,"Screen",x,y+h*.48,z+w*.215,w*.59,h*.76,1,"ffbb59",glow=not walkable)
            for j in (-3,-1,1,3):
                stroke(group,"Pillar",x+j*w*.1,y+h/2,z+w*.24,w*.035,h,w*.04,"6f2724")
        y += h
        roof = stroke(group,"Eave",x,y,z,w,.065*w,w*.58,TILE)
        if walkable:
            solid(roof)
        stroke(group,"Lip",x,y-.026*w,z+w*.296,w,.018*w,1,GOLD)
        for side in (-1,1):
            for off,rise,angle in [(.55,.024,.37),(.65,.09,.79)]:
                wing = stroke(group,"Wing",x+side*w*off,y+w*rise,z,w*.15,w*.052,w*.59,
                              TILE,side*angle)
                if walkable:
                    solid(wing)
            slope = stroke(group,"Slope",x+side*w*.21,y+w*.1,z,w*.49,w*.068,w*.49,
                           "1b5b64",-side*.36)
            if walkable:
                solid(slope)
        if walkable:
            solid(stroke(group,"Attic",x,y+w*.095,z,w*.51,w*.158,w*.46,"1a4851"))
        y += w*.17
        stroke(group,"Crest",x,y,z,w*.53,w*.034,w*.24,GOLD)
    stroke(group,"Finial",x,y+w*.12,z,w*.036,w*.24,w*.04,GOLD)


def crossing(group, a, b, *, clear_width=9, walkable=False):
    x,y,z = a
    dx,dy,dz = (v-u for u,v in zip(a,b))
    length = hypot(dx,dy,dz)
    yaw, pitch = atan2(-dz,dx), atan2(dy,hypot(dx,dz))
    c,s,u,v = cos(yaw),sin(yaw),cos(pitch),sin(pitch)
    rail = (clear_width+1)/2
    for dy2,side,tint in [(0,0,WALL),(3,-rail,GOLD),(3,rail,GOLD)]:
        p = stroke(group,"Span",x+dx/2+s*side,y+dy/2+dy2,z+dz/2+c*side,
                   length,1 if side else 2,1 if side else clear_width+2,tint)
        if walkable:
            solid(p)
            p["$properties"]["CFrame"][1] -= 1
            p["$properties"]["Size"] = (length+2, 3 if side else 2, 1 if side else clear_width+2)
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


def precinct(seed=7319, walkable=False):
    if walkable:
        from towns import grounds
        return grounds(seed)
    scene = node("Folder")
    scene["Formation"] = array()
    scene["Assembly"] = assembly(Scope(seed).child("court","high"),176,-22)
    sky = scene["Sea"] = node("Folder")
    for x,y,z,w in [(-235,91,82,237),(220,82,55,282),(0,57,116,346),
                    (-109,65,197,225),(138,46,219,258),(-96,119,-85,228),(165,126,-96,278)]:
        bank(sky,AXIS+x,y,z,w,54,"d6edf0" if z<100 else "a7cfd7")
    main = scene["HighCourt"] = node("Folder")
    summit(main,0,169,-53,161,walkable)
    hall(main,0,176,-76,85,3,walkable)
    for side in (-1,1):
        hall(main,side*58,176,-20,29,1,walkable)
        wing = scene["West" if side<0 else "East"] = node("Folder")
        y = 135 if side<0 else 147
        summit(wing,side*208,y,0,82,walkable)
        hall(wing,side*208,y+7,0,46,2,walkable)
        summit(wing,side*112,101,149,69,walkable)
        hall(wing,side*112,108,143,32,2,walkable)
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
