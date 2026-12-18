"""Independent scenery and gate ornaments for the workshop sightline."""
from math import cos, sin, pi
from kit import node, RGB, pose
from variety import Scope


def shape(group, label, pos, size, color, kind="Part", roll=0, glow=False, *, solid):
    frame = pose(*pos)
    if roll:
        c, s = cos(roll), sin(roll)
        frame[3:] = [c,-s,0,s,c,0,0,0,1]
    piece = node(kind, Anchored=True, CanCollide=solid, CanQuery=solid, CanTouch=False,
                 CastShadow=solid, Material="Neon" if glow else "SmoothPlastic",
                 Color=RGB(color), Size=size, CFrame=frame)
    group[label + str(len(group))] = piece
    return piece


def bank(group, x, y, z, width, depth, color):
    # Flattened, opaque lobes. Stagger the crests like a long brush stroke.
    for u, v, w, h in [(-.31,0,.43,.047),(-.12,.025,.36,.08),
                       (.07,.01,.46,.062),(.31,0,.46,.027)]:
        p = shape(group,"Vapor",(x+u*width,y+v*width,z+u*2),(1,1,1),color, solid=False)
        p["Contour"] = node("SpecialMesh",MeshType="Sphere",Scale=[w*width,h*width,depth])


def mountain_pass(seed):
    """Solid spires behind and beside the racks, with depth on both axes."""
    scene = node("Folder")
    ridge = Scope(seed).child("region","Pass")
    for i,(x,z,h,r) in enumerate([
        (-285,-115,154,63), (282,-155,105,54), (-275,-337,248,76),
        (314,-385,292,92), (-150,-505,180,78), (0,-560,248,92),
        (164,-493,137,58), (-88,-691,350,98), (152,-755,406,119)
    ]):
        spur = ridge.child("peak",i)
        for j in range(6):
            angle = j*2.4 + spur.pick("face",range(6))
            height = h*(1,.77,.52,.69,.42,.32)[j]
            radius = r*(0,.51,.85,.62,.84,.96)[j]
            cx,cz = x+radius*cos(angle),z+radius*sin(angle)
            w = r*(1.1 if j==0 else .68)
            p = shape(scene,"Spire",(cx,(height-72)/2,cz),(w,height+72,w*.86),
                      ("375867","577983","496971","2d4954","6a8a87","466860")[j], solid=True)
            p["$properties"].update(CFrame=pose(cx,(height-72)/2,cz,angle),
                                    Material="Slate")
        if i%2==0:
            bank(scene,x,h*.46,z+58,r*3.4,r*1.52,"c9e1e3")
    return scene


def landscape():
    scene = node("Folder")
    for z, tint, peaks in [
        (-102,"92b4c5",[(-163,90,65),(-103,132,44),(-72,88,31),
                        (-10,61,55),(45,147,45),(66,95,50),(137,82,68)]),
        (-71,"547f90",[(-117,66,57),(-72,48,45),(-48,72,30),
                       (-16,33,36),(57,58,39),(112,84,52)]),
        (-39,"396d70",[(-91,52,58),(-49,30,38),(54,36,42),(87,58,41)]),
    ]:
        for i,(x,h,w) in enumerate(peaks):
            # Broad rock foot, offset summit and unequal shoulders.
            yy = h*.63
            for side in (-1,1):
                run = w*(.83 if side==-1 else 1.17)
                f = shape(scene,"Slope",(x+side*run/2,yy/2-7,z-i*1.6),
                          (7,yy+14,run),tint,"WedgePart", solid=False)
                f["$properties"]["CFrame"][3:] = pose(0,0,0,-side*pi/2)[3:]
            # Overlap tilted, tapered spurs to break the skyline.
            for j,(dx,dy,breadth,lean) in enumerate([
                (0,1,.61,.08),(-.31,.78,.48,-.12),(.27,.64,.61,.17)
            ]):
                rise = h*dy
                cx = x+w*dx
                p = shape(scene,"Needle",(cx,rise*.41,z-i*1.6-j),(1,1,1),tint,
                          roll=lean*(-1)**i, solid=False)
                p["Rock"] = node("SpecialMesh",MeshType="Sphere",Scale=[w*breadth,rise*1.2,9])
            if z == -39:
                tx = x - sin(.08*(-1)**i)*h*.58
                shape(scene,"Trunk",(tx,h+2,z-i*1.6),(.75,7,.8),"1a4140",roll=.19, solid=False)
                for k in range(3):
                    p = shape(scene,"Pine",(tx+(-1)**k,h+3+k*1.5,z-i*1.6),(1,1,1),"184242", solid=False)
                    p["Needles"] = node("SpecialMesh",MeshType="Sphere",Scale=[12-3*k,2.1,5])
    for x,y,z,w in [(-93,73,-88,194),(53,85,-86,147),(116,55,-87,112),
                    (-51,43,-58,133),(53,32,-56,149),(-11,19,-53,106)]:
        bank(scene,x,y,z,w,10,"d6e4e5" if z < -80 else "b2cdd0")
    bank(scene,0,7,-22,126,12,"9ebabc")
    return scene


def festival():
    # One removable fascia centered on the Portal. Leave the central arch clear.
    trim = node("Folder")
    for side in (-1,1):
        for offset in (13,27,43):
            x = side*offset
            shape(trim,"Cord",(x,12,47),(.13,4,.13),"432836", solid=False)
            body = shape(trim,"Silk",(x,9,47),(1,1,1),"ff6026",glow=True, solid=False)
            body["Contour"] = node("SpecialMesh",MeshType="Sphere",Scale=[2.6,3.6,2.6])
            for y in (7.3,10.7):
                shape(trim,"Collar",(x,y,47),(1.6,.38,1.6),"efb752", solid=False)
            shape(trim,"Tassel",(x,6.35,47),(.32,1.7,.32),"c82e1c", solid=False)
        shape(trim,"Pier",(side*10,25,43),(2,11,2),"b33621", solid=False)
        for x in (10,42):
            shape(trim,"Corbel",(side*x,14,46),(6,1,2),"19706b", solid=False)
    shape(trim,"Loft",(0,25,38),(19,9,9),"7e241c", solid=False)
    shape(trim,"SilkScreen",(0,25,42.6),(16,6,.25),"f0af51", solid=False)
    for i in range(-4,5):
        shape(trim,"Mullion",(i*1.9,25,42.9),(.32,6,.3),"512435", solid=False)
    for y,w in [(21,27),(30,34)]:
        shape(trim,"Beam",(0,y,40),(w,1.35,14),"193c41", solid=False)
        shape(trim,"Fillet",(0,y-.7,47),(w,.32,.45),"eeb951", solid=False)
        for side in (-1,1):
            for d,dy,angle in [(2,.55,.23),(6,2.15,.56)]:
                x = side*(w/2+d)
                shape(trim,"Sweep",(x,y+dy,40),(5,1.25,14),"18605e",roll=angle*side, solid=False)
                shape(trim,"Edge",(x,y+dy-.6,47),(5,.3,.4),"edb74c",roll=angle*side, solid=False)
    for i in range(5):
        shape(trim,"Tile",(0,31+i,40),(31-4*i,1.1,13-i*2),"20535a", solid=False)
    shape(trim,"Ridge",(0,36,40),(18,.85,2),"eba748", solid=False)
    return trim

