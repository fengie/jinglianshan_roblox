"""Gallery exhibits and model-only export helpers."""
import math
import xml.etree.ElementTree as ET
from copy import deepcopy
import courtyard
INK, GOLD, RED, PAPER, WOOD = "242637", "e5ad54", "ad3930", "fff0cf", "552d2a"
STONE, JADE = "807675", "215659"
RGB = lambda color: [c / 255 for c in bytes.fromhex(color)]

def node(kind, **props):
    return {"$className":kind, "$properties":props}

# Same handedness and palette as the game generator. Local +Y is up, -Z forward.
def pose(x,y,z,angle=0):
    c,s=math.cos(angle),math.sin(angle)
    return [x,y,z,c,0,s,0,1,0,-s,0,c]

def part(model,name,pos,size,color,material="SmoothPlastic",yaw=0,*,solid,**props):
    assert name not in model and min(size)>0
    obj=node("Part",Anchored=True,CanCollide=solid,CanTouch=False,CanQuery=solid,
             TopSurface="Smooth",BottomSurface="Smooth",Size=size,Material=material,
             Color=RGB(color),CFrame=pose(*pos,yaw),**props)
    model[name]=obj
    return obj

def validate_collision(group, path=""):
    """Check authored parts and reject coincident solid siblings."""
    solids = {}
    for name, piece in group.items():
        if name.startswith("$"):
            continue
        location = f"{path}/{name}"
        kind = piece.get("$className")
        if kind in {"Part", "WedgePart", "CornerWedgePart", "MeshPart", "Seat"}:
            props = piece["$properties"]
            solid = props.get("CanCollide")
            if type(solid) is not bool or props.get("CanQuery") is not solid:
                raise ValueError(f"{location} requires matching CanCollide and CanQuery policy")
            if props.get("CanTouch") is not (kind == "Seat"):
                raise ValueError(f"{location} requires explicit CanTouch policy")
            if solid:
                box = (kind, tuple(props["Size"]), tuple(props["CFrame"]))
                if box in solids:
                    raise ValueError(f"{location} coincides with solid {solids[box]}")
                solids[box] = location
        validate_collision(piece, location)


def model():
    m=node("Model")
    part(m,"Origin",(0,0,0),(.1,.1,.1),INK,solid=False,Transparency=1,CastShadow=False)
    return m

def lantern(lit):
    m=model()
    for name,y,w,h,color,mat in [
        ("Foot",.2,1.8,.4,INK,"Slate"),("Plinth",.52,1.25,.25,GOLD,"Metal"),
        ("Post",1.3,.52,1.35,WOOD,"Wood"),("Sill",2,1.9,.22,RED,"Wood"),
        ("Rim",2.17,1.68,.12,GOLD,"Metal"),("Eave",3.96,2.4,.22,INK,"Slate"),
        ("Roof",4.19,1.72,.24,JADE,"Slate"),("Crown",4.43,.86,.25,INK,"Slate"),
        ("Finial",4.72,.32,.36,GOLD,"Metal")]:
        part(m,name,(0,y,0),(w,h,w),color,mat, solid=True)
    pane=part(m,"Paper",(0,3.04,0),(1.42,1.64,1.42),PAPER if lit else "876c58",
              "Neon" if lit else "Fabric", solid=True)
    pane["Glow"]=node("PointLight",Enabled=lit,Color=RGB("ffae51"),Brightness=1.8,Range=12,Shadows=False)
    for i,(x,z) in enumerate([(-1,-1),(1,-1),(1,1),(-1,1)]):
        part(m,f"Stile{i}",(.74*x,3.04,.74*z),(.14,1.68,.14),WOOD,"Wood",solid=False)
    return m

def gate():
    m=model()
    for sign in (-1,1):
        x=sign*5
        for n,y,w,h,col in [("Base",.45,1.65,.9,INK),("Post",4.4,.94,7,RED),
                            ("Band",1.04,1.12,.3,GOLD),("Capital",7.2,1.48,.44,GOLD)]:
            part(m,n+str(sign),(x,y,0),(w,h,w),col,"Wood",solid=n!="Band")
        for i in range(4):
            part(m,f"Wing{sign}_{i}",(sign*(6.5+i*.84),8.35+i*i*.13,0),(1,.54,5),INK,"Slate", solid=True)
        part(m,"Pendant"+str(sign),(sign*4,6.8,0),(.78,1.45,.78),"ff9955","Neon",solid=False)
    for i in range(4):
        part(m,f"Tile{i}",(0,8.4+i*.5,0),(13-i,.55,5-i),INK,"Slate", solid=True)
    part(m,"Lintel",(0,7.9,0),(15,.48,1.52),GOLD,"Wood", solid=True)
    part(m,"Crest",(0,9.08,1.9),(2.2,1.45,.5),JADE,"Wood",solid=False)
    part(m,"Seal",(0,9.08,2.19),(.72,.72,.11),GOLD,"Metal",solid=False)
    return m

def span(end):
    m=model()
    part(m,"Deck",(0,-.4,0),(10,.8,12),WOOD,"Wood", solid=True)
    for i in range(10):
        part(m,f"Board{i}",(0,.02,-5.4+1.2*i),(9,.04,1.15),"99654a" if i%2 else "87523c","Wood",solid=False)
    for side in (-1,1):
        x=side*4.7
        for y in (1,2.1):
            part(m,f"Rail{side}_{y}",(x,y,0),(.34,.34,12),RED,"Wood", solid=True)
        for i,z in enumerate([5.5,-5.5] if end else [5.5]):
            part(m,f"Pier{side}_{i}",(x,1.26,z),(.68,2.52,.68),RED,"Wood", solid=True)
            part(m,f"Cap{side}_{i}",(x,2.65,z),(.78,.26,.78),GOLD,"Metal",solid=False)
    return m

def tree(autumn):
    m=model()
    part(m,"Trunk",(0,3.5,0),(1,7,1),WOOD,"Wood", solid=True)
    for j in range(4):
        w=9-j*1.72
        color=(("86262b","c34231") if autumn else ("12383c",JADE))[j%2]
        part(m,f"Canopy{j}",(.45*math.sin(j),5+j*1.69,0),(w,2,w*.84),color,"Grass",j*.61,solid=False)
    return m

def assemble():
    models={"LanternLit":lantern(True),"LanternUnlit":lantern(False),"MountainGate":gate(),
            "BridgeSpan":span(False),"BridgeEnd":span(True),"Pine":tree(False),"Maple":tree(True)}
    models.update(courtyard.collection(model, part))
    return models


def standalone_tree(item, origin=None):
    """Return a standalone copy, translating placed parts back to their pivot."""
    standalone=deepcopy(item)
    if origin is not None:
        for p in standalone.findall("Item"):
            if p.get("class") == "StringValue":
                continue
            cf=p.find("Properties/CoordinateFrame[@name='CFrame']")
            for axis in "XYZ":
                base=origin.findtext("Properties/CoordinateFrame[@name='CFrame']/"+axis)
                cf.find(axis).text=str(round(float(cf.findtext(axis))-float(base),5))
    root=ET.Element("roblox",version="4")
    root.append(standalone)
    return ET.ElementTree(root)
