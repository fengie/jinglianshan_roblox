"""Build editable Studio models and a standalone assembly bench with Rojo 7.7.1."""
from pathlib import Path
import json, math, subprocess, sys
import xml.etree.ElementTree as ET
from copy import deepcopy
import courtyard

INK, GOLD, RED, PAPER, WOOD = "242637", "e5ad54", "ad3930", "fff0cf", "552d2a"
STONE, JADE = "807675", "215659"
HERE = Path(__file__).resolve().parent
OUT = Path("dist")
RGB = lambda color: [c / 255 for c in bytes.fromhex(color)]

def node(kind, **props):
    return {"$className":kind, "$properties":props}

# Same handedness and palette as the game generator. Local +Y is up, -Z forward.
def pose(x,y,z,angle=0):
    c,s=math.cos(angle),math.sin(angle)
    return [x,y,z,c,0,s,0,1,0,-s,0,c]

def part(model,name,pos,size,color,material="SmoothPlastic",yaw=0,solid=False,**props):
    assert name not in model and min(size)>0
    obj=node("Part",Anchored=True,CanCollide=solid,CanTouch=False,CanQuery=solid,
             TopSurface="Smooth",BottomSurface="Smooth",Size=size,Material=material,
             Color=RGB(color),CFrame=pose(*pos,yaw),**props)
    model[name]=obj
    return obj

def model():
    m=node("Model")
    part(m,"Origin",(0,0,0),(.1,.1,.1),INK,Transparency=1,CastShadow=False)
    return m

def lantern(lit):
    m=model()
    for name,y,w,h,color,mat in [
        ("Foot",.2,1.8,.4,INK,"Slate"),("Plinth",.52,1.25,.25,GOLD,"Metal"),
        ("Post",1.3,.52,1.35,WOOD,"Wood"),("Sill",2,1.9,.22,RED,"Wood"),
        ("Rim",2.17,1.68,.12,GOLD,"Metal"),("Eave",3.96,2.4,.22,INK,"Slate"),
        ("Roof",4.19,1.72,.24,JADE,"Slate"),("Crown",4.43,.86,.25,INK,"Slate"),
        ("Finial",4.72,.32,.36,GOLD,"Metal")]:
        part(m,name,(0,y,0),(w,h,w),color,mat)
    pane=part(m,"Paper",(0,3.04,0),(1.42,1.64,1.42),PAPER if lit else "876c58",
              "Neon" if lit else "Fabric")
    pane["Glow"]=node("PointLight",Enabled=lit,Color=RGB("ffae51"),Brightness=1.8,Range=12,Shadows=False)
    for i,(x,z) in enumerate([(-1,-1),(1,-1),(1,1),(-1,1)]):
        part(m,f"Stile{i}",(.74*x,3.04,.74*z),(.14,1.68,.14),WOOD,"Wood")
    return m

def gate():
    m=model()
    for sign in (-1,1):
        x=sign*5
        for n,y,w,h,col in [("Base",.45,1.65,.9,INK),("Post",4.4,.94,7,RED),
                            ("Band",1.04,1.12,.3,GOLD),("Capital",7.2,1.48,.44,GOLD)]:
            part(m,n+str(sign),(x,y,0),(w,h,w),col,"Wood",solid=n in ("Base","Post"))
        for i in range(4):
            part(m,f"Wing{sign}_{i}",(sign*(6.5+i*.84),8.35+i*i*.13,0),(1,.54,5),INK,"Slate")
        part(m,"Pendant"+str(sign),(sign*4,6.8,0),(.78,1.45,.78),"ff9955","Neon")
    for i in range(4):
        part(m,f"Tile{i}",(0,8.4+i*.5,0),(13-i,.55,5-i),INK,"Slate")
    part(m,"Lintel",(0,7.9,0),(15,.48,1.52),GOLD,"Wood")
    part(m,"Crest",(0,9.08,1.9),(2.2,1.45,.5),JADE,"Wood")
    part(m,"Seal",(0,9.08,2.19),(.72,.72,.11),GOLD,"Metal",.0)
    return m

def span(end):
    m=model()
    part(m,"Deck",(0,-.4,0),(10,.8,12),WOOD,"Wood",solid=True)
    for i in range(10):
        part(m,f"Board{i}",(0,.02,-5.4+1.2*i),(9,.04,1.15),"99654a" if i%2 else "87523c","Wood")
    for side in (-1,1):
        x=side*4.7
        for y in (1,2.1):
            part(m,f"Rail{side}_{y}",(x,y,0),(.34,.34,12),RED,"Wood",solid=True)
        for i,z in enumerate([5.5,-5.5] if end else [5.5]):
            part(m,f"Pier{side}_{i}",(x,1.26,z),(.68,2.52,.68),RED,"Wood",solid=True)
            part(m,f"Cap{side}_{i}",(x,2.65,z),(.78,.26,.78),GOLD,"Metal")
    return m

def tree(autumn):
    m=model()
    part(m,"Trunk",(0,3.5,0),(1,7,1),WOOD,"Wood",solid=True)
    for j in range(4):
        w=9-j*1.72
        color=(("86262b","c34231") if autumn else ("12383c",JADE))[j%2]
        part(m,f"Canopy{j}",(.45*math.sin(j),5+j*1.69,0),(w,2,w*.84),color,"Grass",j*.61)
    return m

def assemble():
    models={"LanternLit":lantern(True),"LanternUnlit":lantern(False),"MountainGate":gate(),
            "BridgeSpan":span(False),"BridgeEnd":span(True),"Pine":tree(False),"Maple":tree(True)}
    models.update(courtyard.collection(model, part))
    w=node("Workspace",StreamingEnabled=False)
    def place(name,key,x,z,angle=0):
        obj=deepcopy(models[key])
        w[name]=obj
        for k,v in obj.items():
            if k.startswith("$"): continue
            props=v["$properties"]
            a,b,c,*r=props["CFrame"]
            props["CFrame"]=pose(x+a*math.cos(angle)+c*math.sin(angle),b,
                                 z-a*math.sin(angle)+c*math.cos(angle),angle+math.atan2(r[2],r[0]))
    for side in (-1,1):
        part(w, f"Terrace{side}", (47*side,-.6,12), (40,1.2,32), "695f63", "Slate", solid=True)
        part(w, f"Aisle{side}", (47*side,.015,12), (40,.03,5), "a39888", "Slate")
        for z in (9.45,14.55):
            part(w, f"Inlay{side}_{z}", (47*side,.02,z), (40,.04,.12), GOLD, "Metal")
        part(w, f"OuterTerrace{side}", (87*side,-.6,12), (40,1.2,32), "695f63", "Slate", solid=True)
        part(w, f"OuterAisle{side}", (87*side,.015,12), (40,.03,5), "a39888", "Slate")
        for z in (9.45,14.55):
            part(w, f"OuterInlay{side}_{z}", (87*side,.02,z), (40,.04,.12), GOLD, "Metal")
        part(w, f"FarTerrace{side}", (127*side,-.6,12), (40,1.2,32), "695f63", "Slate", solid=True)
        part(w, f"FarAisle{side}", (127*side,.015,12), (40,.03,5), "a39888", "Slate")
        for z in (9.45,14.55):
            part(w, f"FarInlay{side}_{z}", (127*side,.02,z), (40,.04,.12), GOLD, "Metal")
    for i,key in enumerate(courtyard.NAMES):
        place(key,key,(-1 if i%16<8 else 1)*(32+40*(i//16)+i%4*10),5 if i%8<4 else 19)
    # One connected crossing, duplicated lights and a rotated second gate.
    place("MountainGate","MountainGate",0,-27)
    place("BridgeSpan","BridgeSpan",0,-6)
    place("BridgeEnd","BridgeEnd",0,-18)
    place("LanternLit","LanternLit",-4,3)
    place("LanternUnlit","LanternUnlit",4,3)
    for side in (-1,1):
        place("LandingLamp"+str(side),"LanternLit",side*7,-31)
        place("Pine" if side<0 else "Maple","Pine" if side<0 else "Maple",side*12,-29)
    place("SideGate","MountainGate",22,8,math.pi/2)
    for i,z in enumerate([12,-36]):
        part(w,"Court"+str(i),(0,-.6,z),(54,1.2,24),STONE,"Slate",solid=True)
    part(w,"River",(0,-3,-12),(54,.5,24),JADE,"Glass",Transparency=.22)
    w["Start"]=node("SpawnLocation",Neutral=True,Duration=0,Anchored=True,CanCollide=False,
                    Transparency=1,Size=[3,.2,3],CFrame=pose(0,.2,11))
    return models,{"$className":"DataModel","Workspace":w,
                   "Lighting":node("Lighting",Technology="Voxel",ClockTime=16.5,Brightness=2,
                                   OutdoorAmbient=RGB("928dab"))}

def standalone_tree(item, origin=None):
    """Return a standalone copy, translating placed parts back to their pivot."""
    standalone=deepcopy(item)
    if origin is not None:
        for p in standalone.findall("Item"):
            cf=p.find("Properties/CoordinateFrame[@name='CFrame']")
            for axis in "XYZ":
                base=origin.findtext("Properties/CoordinateFrame[@name='CFrame']/"+axis)
                cf.find(axis).text=str(round(float(cf.findtext(axis))-float(base),5))
    root=ET.Element("roblox",version="4")
    root.append(standalone)
    return ET.ElementTree(root)

def build(rojo):
    OUT.mkdir(exist_ok=True)
    models,tree=assemble()
    project=OUT/"bench.project.json"
    project.write_text(json.dumps({"name":"Bench","tree":tree}))
    path=OUT/"AssetBench.rbxlx"
    subprocess.run([rojo,"build",str(project),"-o",str(path)],check=True)
    doc=ET.parse(path)
    for item in doc.iter("Item"):
        if item.get("class")!="Model": continue
        props=item.find("Properties")
        origin=next(p for p in item.findall("Item") if p.findtext("Properties/string[@name='Name']")=="Origin")
        ET.SubElement(props,"Ref",name="PrimaryPart").text=origin.get("referent")
        name=props.findtext("string[@name='Name']")
        if name not in models: continue
        standalone_tree(item,origin).write(OUT/(name+".rbxmx"),encoding="utf-8")
    doc.write(path,encoding="utf-8")
    # Exercise the same models in a separate local test place.
    source=(HERE/"Lantern.luau").read_text(encoding="utf-8")
    def script(parent,kind,name,text):
        item=ET.SubElement(parent,"Item",{"class":kind,"referent":"KIT_"+name})
        props=ET.SubElement(item,"Properties")
        ET.SubElement(props,"string",name="Name").text=name
        ET.SubElement(props,"ProtectedString",name="Source").text=text
        return item
    module=script(ET.SubElement(doc.getroot(),"Item",{"class":"ReplicatedStorage","referent":"KIT_RS"}),
                  "ModuleScript","Lantern",source)
    standalone_tree(module).write(OUT/"Lantern.rbxmx",encoding="utf-8")
    starter=ET.SubElement(doc.getroot(),"Item",{"class":"StarterPlayer","referent":"KIT_SP"})
    scripts=ET.SubElement(starter,"Item",{"class":"StarterPlayerScripts","referent":"KIT_SPS"})
    script(scripts,"LocalScript","Check",(HERE/"Check.client.luau").read_text(encoding="utf-8"))
    server=ET.SubElement(doc.getroot(),"Item",{"class":"ServerScriptService","referent":"KIT_SSS"})
    script(server,"Script","Peers",(HERE/"Peers.server.luau").read_text(encoding="utf-8"))
    doc.write(OUT/"CheckBench.rbxlx",encoding="utf-8")

if __name__=="__main__":
    build(sys.argv[1] if len(sys.argv)>1 else "rojo")
