"""Kunlun construction studies. No settlement or story data."""
from copy import deepcopy
import hashlib
import json
import math
from pathlib import Path
import subprocess
import sys
import xml.etree.ElementTree as ET
from zipfile import ZipFile, ZipInfo

from place_origin import add_origin
from clouds import landscape, festival, mountain_pass
from sect import precinct
from river import study
from lake import lake
from variety import Scope
from morning import morning
from kit import RGB, GOLD, WOOD, INK, PAPER, node, pose, part, model, assemble, standalone_tree, validate_collision

TILE, LEVEL = 32, 16
RED, JADE, SLATE = "a53228", "204544", "6b6772"
# Order of the keys is not part of the seed.
BIOMES = {
    "Orchard": ("b89560", "Maple", (("PersimmonTree","FruitCart"), ("GrainMill","StrawStack"),
                                   ("SeedCart","RiceChest"))),
    "Tea": ("799566", "Pine", (("TeaBush","TeaCounter"), ("BambooGrove","HerbRack"),
                               ("LotusBasin","IncenseTable"))),
    "Highland": ("919ba4", "Pine", (("StonePagoda","PrayerTree"), ("TempleGong","OfferingTray"),
                                    ("WindBell","RockGarden"))),
}


def block(m, label, x,y,z, w,h,d, tint, *, solid, material="Wood", yaw=0):
    return part(m,label,(x,y,z),(w,h,d),tint,material,yaw,solid=solid)


def tile(kind, color="aba193"):
    m = model()
    m["Kind"] = node("StringValue",Value=kind)
    if kind != "Roof":
        block(m,"Floor",0,-1,0,32,2,32,color,solid=True,material="Grass" if kind=="Patch" else "Slate")
    return m


def road(exits):
    m = tile("Clear",SLATE)
    block(m,"Center",0,.01,0,24,.02,24,"b8ab94",material="Cobblestone", solid=False)
    for name in exits:
        dx,dz = {"N":(0,-1),"S":(0,1),"E":(1,0),"W":(-1,0)}[name]
        block(m,name,dx*14,.01,dz*14,4 if dx else 24,.02,24 if dx else 4,
              "b8ab94",material="Cobblestone", solid=False)
        for side in (-1,1):
            block(m,name+str(side),dx*14+dz*side*12,.025,dz*14+dx*side*12,
                  3.7 if dx else .3,.05,.3 if dx else 3.7,GOLD,material="Metal", solid=False)
    return m


def bay(style):
    m = tile("Bay")
    for i in (-1,1):
        for j in (-1,1):
            x,z = i*13,j*13
            key = f"{i}_{j}"
            # House the ends inside the foot and lintel. A flush cap flickers from above.
            block(m,"Post"+key,x,7,z,1.8,13,1.8,RED,solid=True)
            block(m,"Foot"+key,x,.75,z,2.8,1.5,2.8,SLATE,solid=True,material="Slate")
            block(m,"Band"+key,x,12,z,2.25,.65,2.25,GOLD,material="Metal", solid=False)
            block(m,"Bracket"+key,x,13,z,5,1.4,3,WOOD,solid=True)
        block(m,"Lintel"+str(i),0,13,13*i,32,2,2,WOOD,solid=True)
        block(m,"Rail"+str(i),13*i,13,0,2,2,24,WOOD,solid=True)
    if style=="Gallery":
        return m
    for side in (-1,1):
        if style in ("Gate","Portal"):
            block(m,"Wing"+str(side),side*12,6,12,8,12,1,RED,solid=True)
            block(m,"Inset"+str(side),side*11,6,12.6,4,8,.3,WOOD, solid=False)
        elif style=="Balcony":
            block(m,"Fence"+str(side),0,1.75,side*13,25,3.5,.8,RED,solid=True)
            block(m,"Lip"+str(side),0,3.5,side*13,25.2,.3,1,GOLD, solid=False)
    if style in ("Screen","Lattice","Corner","Door"):
        block(m,"Facade",0,6,12,32,12,1,PAPER,solid=True)
        if style=="Corner":
            block(m,"Return",15,5.96,0,1,11.92,32,PAPER,solid=True)
        if style=="Door":
            block(m,"Closed",0,5,12.7,12,10,.4,RED,solid=True)
            block(m,"Seam",0,5,13,.16,10,.2,GOLD, solid=False)
        if style=="Lattice":
            block(m,"Glass",0,7,12.6,21,7,.25,"edaa54", solid=False)
            for i in range(-5,6):
                block(m,f"Slat{i}",2*i,7,12.8,.3,6.9,.3,WOOD, solid=False)
            for i in (-1,1):
                block(m,f"Rung{i}",0,7+2*i,12.85,20.9,.3,.3,WOOD, solid=False)
    if style=="Portal":
        for side in (-1,1):
            block(m,f"Plaque{side}",side*9,7,13.1,1,8,.3,GOLD,material="Metal", solid=False)
        block(m,"Crest",0,12.4,14.2,10,2.8,.6,INK, solid=True)
        block(m,"Seal",0,12.4,14.6,2,2,.4,GOLD, solid=False)
    return m


def roof(style):
    m = tile("Roof")
    block(m,"Ceiling",0,-1,0,32,2,32,WOOD,solid=True)
    block(m,"Gilt",0,.2,0,32,.4,32,GOLD, solid=True)
    for i in range(7):
        w = 32 if style in ("Ridge","Eave") else 32-i*4
        d = 32 if style=="Flat" else 32-i*4
        z = -i*2 if style=="Eave" else 0
        block(m,f"Tile{i}",0,.9+i,z,w,1,d,JADE if i%2==0 else "27504c",solid=True,material="Slate")
        if style=="Flat":
            break
    if style!="Flat":
        block(m,"Spine",0,7.9,z,w,1,2,GOLD,solid=True)
    if style=="Spire":
        for i in range(4):
            block(m,f"Finial{i}",0,9+i*1.6,0,4-i,1.6,4-i,GOLD,material="Metal", solid=True)
    if style in ("Spire","Hip"):
        for sx in (-1,1):
            for sz in (-1,1):
                for i in range(3):
                    block(m,f"Horn{sx}_{sz}_{i}",sx*(13+i),1.85+i,sz*(13+i),
                          4-i,1.2,4-i,JADE if i<2 else GOLD, solid=True)
    return m

def patch_plan(seed, biome, district, cluster, slot, revision=0):
    """Adjacent slots cycle through a trade palette. No shared RNG state."""
    _, species, trades = BIOMES[biome]
    region = Scope(seed).child("region",biome)
    ward = region.child("district",district)
    local = ward.child("cluster",cluster)
    patch = local.child("patch",slot,revision)
    goods = trades[(local.seed+slot)%len(trades)]
    sites = [(-8,-8),(8,-8),(-8,8),(8,8)]
    # District = preferred orientation, cluster = family and handedness.
    # The fourth quadrant is always vacant.
    for i, name in enumerate((species,*goods)):
        detail = patch.child("item",i).seed
        x,z = sites[(i+(local.seed>>8))%4]
        if (local.seed>>12)%2:
            x = -x
        yield name,x+detail%3-1,z+(detail>>8)%3-1,(ward.seed+(detail>>16)%2)%4


def patch(assets, seed, biome, district, cluster, slot, revision=0):
    m = tile("Patch",BIOMES[biome][0])
    for key,x,z,turn in patch_plan(seed,biome,district,cluster,slot,revision):
        angle = turn*math.pi/2
        co,si = round(math.cos(angle)),round(math.sin(angle))
        for name,obj in assets[key].items():
            if name.startswith("$") or name=="Origin":
                continue
            p = deepcopy(obj)
            props = p["$properties"]
            a,b,c,*r = props["CFrame"]
            props["CFrame"] = pose(x+a*co+c*si,b,z-a*si+c*co,angle+math.atan2(r[2],r[0]))
            m[key+"_"+name] = p
    return m


def catalogue(seed):
    assets,_ = assemble()
    models = {"Court":tile("Clear"),"CourtDark":tile("Clear",SLATE)}
    for exits in ("N","NS","NE","NES","NESW"):
        models["Road"+exits] = road(exits)
    for style in ("Gallery","Gate","Portal","Screen","Corner","Door","Lattice","Balcony"):
        models[style] = bay(style)
    for style in ("Ridge","Eave","Flat","Hip","Spire"):
        models[style] = roof(style)
    for biome in sorted(BIOMES):
        for slot in range(3):
            models[biome+str(slot)] = patch(assets,seed,biome,0,0,slot)
    return models


def workshop(seed, walkable=False):
    models = catalogue(seed)
    w = node("Workspace",StreamingEnabled=False)
    w["MirrorLake"] = lake(seed,walkable)
    w["RiverCourt"] = study(seed,walkable=walkable)
    terrain = w["Terrain"] = node("Terrain")
    terrain["HighCloud"] = node("Clouds", Enabled=True, Cover=.56, Density=.48, Color=RGB("ffd2a0" if walkable else "fff3e3"))
    rack = w["Kit"] = node("Folder")
    for i,(key,m) in enumerate(models.items()):
        x,z = (i%5-2)*64,-64*(i//5)
        rack[key] = m
        for obj in m.values():
            if isinstance(obj,dict) and obj.get("$className")=="Part":
                cf = obj["$properties"]["CFrame"]
                cf[0] += x
                cf[2] += z
    block(w,"Workshop",0,-3,-96,384,2,528,"616672",solid=True,material="Slate")
    w["Start"] = node("SpawnLocation",Anchored=True,Neutral=True,Duration=0,Size=[6,.2,6],
                      CFrame=pose(0,.2,96),Transparency=1,CanCollide=False)
    tree = {"$className":"DataModel","Workspace":w,
            "Lighting":morning(walkable),
            "StarterPlayer":{"$className":"StarterPlayer","StarterPlayerScripts":{
                "$className":"StarterPlayerScripts","Schedule":{"$path":"../bench/Schedule.luau"},"Residents":{"$path":"../bench/Residents.luau"},"LightCheck":{"$path":"../bench/LightCheck.client.luau"}}},
            "ReplicatedStorage":{"$className":"ReplicatedStorage","PeakCourt":precinct(seed,walkable),
                                 "VisitCourt":node("RemoteEvent")},
            "ServerStorage":{"$className":"ServerStorage","CloudPass":landscape(),"Festival":festival(),
                             "Snap":{"$path":"../bench/Snap.luau"}},
            "ServerScriptService":{"$className":"ServerScriptService","Fit":{"$path":"../bench/Fit.server.luau"}}}
    if walkable:
        w["PeakCourt"] = tree["ReplicatedStorage"].pop("PeakCourt")
        w["CloudPass"] = mountain_pass(seed)
        del tree["ServerStorage"]["CloudPass"]
    return tree


def build(rojo, seed):
    out = Path("dist")
    out.mkdir(exist_ok=True)
    tree = workshop(seed)
    add_origin(tree, "KunlunKit")
    project = out/"kunlun.project.json"
    from finish import finish, check_playable
    finish(tree)
    check_playable(tree["Workspace"]["Kit"])
    validate_collision(tree)
    project.write_text(json.dumps({"name":"KunlunKit","tree":tree}),encoding="utf8")
    path = out/"KunlunKit.rbxlx"
    subprocess.run([rojo,"build",str(project),"-o",str(path)],check=True)
    doc = ET.parse(path)
    def label(item):
        return item.findtext("Properties/string[@name='Name']")
    with ZipFile(out/"KunlunPieces.zip","w") as archive:
        for item in doc.iter("Item"):
            if item.get("class")!="Model":
                continue
            origin, = [p for p in item.findall("Item") if label(p)=="Origin"]
            ET.SubElement(item.find("Properties"),"Ref",name="PrimaryPart").text=origin.get("referent")
            root = standalone_tree(item,origin).getroot()
            archive.writestr(ZipInfo(label(item)+".rbxmx"),ET.tostring(root,encoding="utf-8"))
    doc.write(path,encoding="utf-8")
    files = (path,out/"KunlunPieces.zip")
    sums = "".join(f"{hashlib.sha256(f.read_bytes()).hexdigest()}  {f.name}\n" for f in files)
    (out/"Kunlun.sha256").write_bytes(sums.encode())


if __name__=="__main__":
    build(sys.argv[1] if len(sys.argv)>1 else "rojo",int(sys.argv[2]) if len(sys.argv)>2 else 7319)
