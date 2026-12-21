"""Test the gallery's installed kit and the generation boundary."""
from hashlib import sha256
from math import dist
from itertools import product
from pathlib import Path
import sys
import xml.etree.ElementTree as ET

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"bench"))
sys.path.insert(1,str(Path(__file__).resolve().parents[1]))
from verify import child, verified_scripts
from kit import assemble, standalone_tree
from place_origin import verify_origin
from lake import lake
from river import study, peak_plan, house_plan
from variety import Scope
from kunlun import BIOMES, patch, catalogue, patch_plan


def name(item):
    return item.findtext("Properties/string[@name='Name']")


def validate(m):
    from standards import joints
    joints(m)
    children = m.findall("Item")
    parts = {name(p):p for p in children if p.get("class")=="Part"}
    assert len(parts)+1 == len(children) and len(list(m.iter("Item")))==len(children)+1
    kind, = [p for p in children if p.get("class")=="StringValue" and name(p)=="Kind"]
    role = kind.findtext("Properties/string[@name='Value']")
    assert role in ("Clear","Bay","Roof","Patch")
    assert m.findtext("Properties/Ref[@name='PrimaryPart']")==parts["Origin"].get("referent")
    for label,p in parts.items():
        props = p.find("Properties")
        assert props.findtext("bool[@name='Anchored']")=="true"
        solid = props.findtext("bool[@name='CanCollide']")=="true"
        cf = props.find("CoordinateFrame")
        size = [float(props.findtext("Vector3/"+a)) for a in "XYZ"]
        pos = [float(cf.findtext(a)) for a in "XYZ"]
        if label=="Origin":
            assert pos==[0,0,0] and not solid
        if label in ("Floor","Ceiling"):
            assert size==[32,2,32] and pos==[0,-1,0] and solid
        if role=="Clear" and label!="Floor":
            assert not solid and pos[1]+size[1]/2<=.06
        for i in (0,2):
            extent = sum(abs(float(cf.findtext(f"R{i}{j}")))*size[j]/2 for j in range(3))
            assert abs(pos[i])+extent<=16.001,(name(m),label,pos,extent)
        if role=="Bay":
            assert pos[1]+size[1]/2<=14.001
    assert ("Ceiling" if role=="Roof" else "Floor") in parts


def check_light(doc):
    light, = doc.findall("./Item[@class='Lighting']")
    assert sorted(i.get("class") for i in light.findall("Item")) == ["Atmosphere", "ColorCorrectionEffect"]
    assert light.findtext("Properties/bool[@name='GlobalShadows']") == "true"
    assert light.findtext("Properties/token[@name='Technology']") == "3"
    assert 6.41 <= float(light.findtext("Properties/float[@name='ClockTime']")) <= 6.43
    mist, = doc.findall(".//Item[@class='Atmosphere']")
    assert name(mist) == "ValleyMist"
    assert .41 <= float(mist.findtext("Properties/float[@name='Density']")) <= .43
    assert 3.69 <= float(mist.findtext("Properties/float[@name='Haze']")) <= 3.71
    grade = light.find("Item[@class='ColorCorrectionEffect']")
    assert name(grade) == "RicePaper" and grade.findtext("Properties/bool[@name='Enabled']") == "true"
    cloud, = doc.findall(".//Item[@class='Clouds']")
    assert cloud in doc.findall("./Item[@class='Workspace']/Item[@class='Terrain']/Item")
    assert name(cloud) == "HighCloud" and cloud.findtext("Properties/bool[@name='Enabled']") == "true"
    for service,key,cap in (("Workspace","CloudPass",130),("ServerStorage","Festival",75)):
        folder, = [i for i in doc.findall(f"./Item[@class='{service}']/Item") if name(i)==key]
        pieces = folder.findall("Item")
        assert 0 < len(pieces) <= cap
        for piece in pieces:
            assert piece.get("class") in ("Part","WedgePart")
            props = piece.find("Properties")
            assert props.findtext("bool[@name='Anchored']") == "true"
            solid = key=="CloudPass" and name(piece).startswith("Spire")
            assert props.findtext("bool[@name='CanTouch']")=="false"
            for flag in ("CanCollide","CanQuery","CastShadow"):
                default = None if flag=="CanCollide" else "true"
                assert props.findtext(f"bool[@name='{flag}']",default) == str(solid).lower()
        print(key,len(pieces),"static pieces")
    assert not any(i.get("class") in {"ParticleEmitter", "Beam", "SunRaysEffect", "DepthOfFieldEffect",
                                       "BloomEffect", "BlurEffect"} for i in doc.iter("Item"))


def check_sect(doc):
    from towns import TOWNS, AXIS
    root = child(doc.find("./Item[@class='Workspace']"),"PeakCourt")
    assert sum(1 for _ in root.iter("Item")) <= 1300

    def vector(part, field="CFrame"):
        v = part.find(f"Properties/*[@name='{field}']")
        return tuple(float(v.findtext(axis)) for axis in "XYZ")

    def solid(part):
        for flag in ("Anchored","CanCollide"):
            assert part.findtext(f"Properties/bool[@name='{flag}']")=="true", name(part)

    paving = []
    for key,(x,y,z,*_) in TOWNS.items():
        town = child(root,key)
        floor = child(town,"Court")
        solid(floor)
        assert vector(floor)==(AXIS+x,y-6,z) and vector(floor,"size")==(896,12,832)
        paving.append(floor)
        assert sorted(name(p).rstrip("0123456789") for p in town.findall("Item")
                      if p.find("Item[@class='ProximityPrompt']") is not None)==["Finish","Relay","Trial"]

    def axis(part,j):
        frame = part.find("Properties/CoordinateFrame")
        return tuple(float(frame.findtext(f"R{i}{j}")) for i in range(3))

    def supports(part,point):
        delta = [a-b for a,b in zip(point,vector(part))]
        x,y,z = [sum(d*r for d,r in zip(delta,axis(part,j))) for j in range(3)]
        w,h,d = vector(part,"size")
        return abs(x)<=w/2+.01 and abs(y-h/2)<.25 and abs(z)<=d/2+.01

    pieces = root.findall("Item[@class='Part']")
    for part in pieces:
        solid(part)
    aprons = [p for p in pieces if name(p).startswith("Apron")]
    spans = [p for p in pieces if name(p).startswith("Span")]
    decks = [p for p in spans if vector(p,"size")[2]>1]
    assert len(aprons)==8 and len(spans)==18 and len(decks)==6
    paving.extend(aprons)
    for deck in decks:
        center = vector(deck)
        length,h,width = vector(deck,"size")
        assert (h,width)==(2,74)
        along,up,across = [axis(deck,j) for j in range(3)]
        for side in (-1,1):
            expected = tuple(c+side*36.5*r+dy for c,r,dy in zip(center,across,(0,3,0)))
            rail, = [p for p in spans if dist(vector(p),expected)<.01]
            assert vector(rail,"size")==(length,3,1) and axis(rail,0)==along
        # Both edges of the walking lane must land on the court or its apron.
        for end,edge in product((-1,1),repeat=2):
            point = tuple(c+end*length/2*a+u+edge*36*r for c,a,u,r in zip(center,along,up,across))
            assert any(supports(p,point) for p in paving), (name(deck),point)
    print("PeakCourt five towns, six crossings, rail alignment and landings passed.")


def check_lake(doc):
    scene, = [p for p in doc.findall("./Item[@class='Workspace']/Item") if name(p)=="MirrorLake"]
    parts = scene.findall(".//Item[@class='Part']")
    assert 500 < len(parts) < 850
    assert all(p.findtext("Properties/bool[@name='Anchored']")=="true" for p in parts)
    for family,n in {"Seal":48,"Orbit":48,"Cascade":8,"Pine":16,"Cumulus":42,"Landing":6}.items():
        assert sum(name(item).startswith(family) for item in parts)==n
    # The walkable skyline adds rotated solid spans outside the plaza.
    ground = child(scene,"Ground")
    def walkable():
        supports = {}
        for item in ground.findall("Item"):
            props = item.find("Properties")
            if props.findtext("bool[@name='CanCollide']")!="true":
                continue
            pos = tuple(float(props.findtext("CoordinateFrame/"+a)) for a in "XYZ")
            size = tuple(float(props.findtext("Vector3/"+a)) for a in "XYZ")
            x,y,z = pos
            w,h,d = size
            assert float(props.findtext("CoordinateFrame/R00"))==1
            if name(item).startswith(("Plaza","Causeway")):
                supports[name(item).rstrip("0123456789")] = pos,size
            elif y+h/2>258:
                # Reserve the plaza center and both procession lanes.
                assert abs(x-3072)-w/2 >= (70 if z-d/2<92 else 24),name(item)
        assert supports=={"Plaza":((3072,256,20),(192,4,144)),
                          "Causeway":((3072,256,134),(56,4,84))}
    walkable()
    pillar = next(p for p in ground.findall("Item") if name(p).startswith("Pillar"))
    x = pillar.find("Properties/CoordinateFrame/X")
    old,x.text = x.text,"3072"
    try:
        walkable()
    except AssertionError:
        x.text = old
    else:
        raise AssertionError("pillar inside clear court accepted")
    walkable()
    base = lake(7319,walkable=True)
    for seed in range(16):
        other = lake(seed,walkable=True)
        assert other["Ground"]==base["Ground"] and other["Mandala"]==base["Mandala"]
        assert other["Mists"]!=base["Mists"] and other["Horizon"]!=base["Horizon"]
    assert base==lake(7319,walkable=True)
    print("MirrorLake",len(parts),"parts. 16 seeded skylines, clearance, intrusion rejection and recovery passed.")


def check_river(doc):
    court, = [i for i in doc.findall("./Item[@class='Workspace']/Item") if name(i)=="RiverCourt"]
    parts = court.findall(".//Item[@class='Part']")
    assert len(parts)<1600
    def support():
        spans = []
        for item in parts:
            if not name(item).startswith(("Paving","Deck","Dais","Quay","Ascent")):
                continue
            props = item.find("Properties")
            assert all(props.findtext(f"bool[@name='{k}']")=="true" for k in ("CanCollide","Anchored"))
            cf = props.find("CoordinateFrame")
            width,h,d = (float(props.findtext("Vector3/"+a)) for a in "XYZ")
            assert float(cf.findtext("X"))==-640 and cf.findtext("R00")=="1"
            def endpoint(sign):
                return tuple(round(float(cf.findtext(a))+float(cf.findtext(f"R{i}1"))*h/2+
                                   sign*float(cf.findtext(f"R{i}2"))*d/2,3)
                             for i,a in ((2,"Z"),(1,"Y")))
            spans.append((endpoint(-1),endpoint(1),width))
        assert sorted(spans)==[
            ((-192,12),(-100,12),194),((-100,0),(60,0),344),((-100,12),(-64,0),52),
            ((60,0),(96,8),32),((96,8),(120,8),32),((120,8),(156,0),32),((156,0),(222,0),344)],spans
    support()
    deck = next(i for i in parts if name(i).startswith("Deck"))
    flag = deck.find("Properties/bool[@name='CanCollide']")
    flag.text = "false"
    try:
        support()
    except AssertionError:
        flag.text = "true"
    else:
        raise AssertionError("unsupported deck accepted")
    support()
    print("RiverCourt",len(parts),"parts. Walking surfaces and collision recovery passed.")


def landscape_variation():
    for seed in range(256):
        region = Scope(seed).child("region","RiverCourt")
        for bank in ("east","west","near-east","near-west"):
            row = [house_plan(region,bank,i) for i in range(3)]
            assert len({h[0] for h in row})==3 and len({h[1:3] for h in row})==1
            assert all(27<=h[0]<=37 for h in row)
        for i in range(-4,4):
            x,h,w,_ = peak_plan(region,i)
            assert abs(x-78*i-39)<=8 and 88<=w<=120
            assert h<150 if abs(x)<60 else h<=298
    original = study(7319,walkable=True)
    for key,group in [(("east",1),"EastBank"),(("ridge",-3),"Ridge")]:
        revised = study(7319,{key:1},walkable=True)
        assert {k for k in original if original[k]!=revised[k]}=={group}
    assert original==study(7319,walkable=True)
    print("256 regions, 3072 houses and 2048 peaks. Isolated house and peak rerolls passed.")


def check(folder):
    path = folder/"Jinglianshan.rbxlx"
    assert path.stat().st_size <= 4*1024*1024
    assert (folder/"SHA256SUMS.txt").read_text()==sha256(path.read_bytes()).hexdigest()+"  "+path.name+"\n"
    doc = ET.parse(path)
    verify_origin(doc, "Jinglianshan", downloaded=len(sys.argv)>1)
    verified_scripts(doc)
    check_lake(doc)
    check_river(doc)
    check_light(doc)
    check_sect(doc)
    rack, = [i for i in doc.findall("./Item[@class='Workspace']/Item") if name(i)=="Kit"]
    models = {name(i):i for i in rack.findall("Item[@class='Model']")}
    assert len(rack.findall("Item"))==len(models)==29 and models.keys()==catalogue(7319).keys()
    for key,item in models.items():
        origin, = [p for p in item.findall("Item") if name(p)=="Origin"]
        before = ET.tostring(item)
        data = ET.tostring(standalone_tree(item,origin).getroot())
        m = ET.fromstring(data).find("Item")
        validate(m)
        if key=="Gallery":
            for label,field,axis,damage,reason in (
                ("Post1_1","Vector3","Y","14","coplanar"),
                ("Rail1","Vector3","Z","23","gap"),
                ("Bracket1_1","CoordinateFrame","Y","18","gap"),
            ):
                part = next(p for p in m.findall("Item") if name(p)==label)
                node = part.find(f"Properties/{field}/{axis}")
                original,node.text = node.text,damage
                try:
                    validate(m)
                except AssertionError as error:
                    assert reason in str(error),error
                else:
                    raise AssertionError((label,"damage accepted"))
                node.text = original
                validate(m)
        if key=="Court":
            next(p for p in m.findall("Item") if name(p)=="Floor").find(".//bool[@name='CanCollide']").text="false"
            try:
                validate(m)
            except AssertionError:
                pass
            else:
                raise AssertionError("damaged floor accepted")
            validate(ET.fromstring(data).find("Item"))
        assert ET.tostring(item)==before
    print("29 gallery pieces validated in local coordinates. Damage rejected and clean copies restored.")


def variation():
    assets = assemble()
    worst = 0
    for biome,(_,tree,pairs) in BIOMES.items():
        def sample(slot, revision=0):
            return tuple(patch_plan(seed,biome,1,2,slot,revision))
        for seed in range(64):
            for slot in range(3):
                tile = patch(assets,seed,biome,seed%4,seed//4,slot)
                for label,item in tile.items():
                    if label in ("Origin","Floor") or label.startswith("$") or label=="Kind":
                        continue
                    p = item["$properties"]
                    x,_,z,*r = p["CFrame"]
                    for j,c in ((0,x),(2,z)):
                        reach = abs(c)+sum(abs(r[j*3+k])*s/2 for k,s in enumerate(p["Size"]))
                        assert reach<=16.001,(label,seed,reach)
                        worst = max(worst,reach)
            batch = [sample(i) for i in range(3)]
            assert {tuple(p[0] for p in row[1:]) for row in batch}==set(pairs)
            assert all(row[0][0]==tree for row in batch)
            changed = [sample(i,int(i==1)) for i in reversed(range(3))][::-1]
            assert changed[::2]==batch[::2] and changed[1]!=batch[1]
            assert batch==[sample(i) for i in range(3)]
    assert worst>10, "Missing patch geometry"
    print("576 patch bounds passed. Maximum reach",round(worst,3))
    print("192 clusters. Biome, trade coverage, replay, order and targeted reroll passed.")


def composition():
    from courtyard import collection,NAMES
    from design import TREE,VARIANTS,layout,path,grove
    from kit import model,part
    from towns import TOWNS,grounds,AXIS
    leaves = set(TREE)-{v[0] for v in TREE.values()}
    assert leaves==set(NAMES)|{"grove"}
    assert all(path(k)[0]=="scene" for k in TREE)
    assert all(path(k)[1]=="prop" for k in NAMES)
    seen = {k:set() for k in VARIANTS}
    original = collection(model,part)
    for seed in range(64):
        plan = {k:layout(k,seed) for k in VARIANTS}
        assert plan=={k:layout(k,seed) for k in reversed(VARIANTS)}
        for k,v in plan.items():
            seen[k].add(str(v))
        for side in (-1,1):
            edge = grove(Scope(seed),side)
            assert sorted(b[1]-a[1] for a,b in zip(edge,edge[1:]))==[42,42,42,72]
            assert sum(h==48 for x,z,h in edge)==1 and edge[2][2]!=48
            assert all(310<=side*x<=390 for x,z,h in edge)
        if seed>=8:
            continue
        props = collection(model,part,seed)
        for k in NAMES:
            assert props[k]["Core"]==original[k]["Core"]
            if k not in VARIANTS:
                assert props[k]==original[k]
        def xyz(k,label):
            return props[k][label]["$properties"]["CFrame"][:3]
        cups = [xyz("TeaCounter",f"Cup{i}0")[2] for i in range(3)]
        assert cups==[z for x,z in plan["TeaCounter"]] and cups.count(.68)==1 and cups[1]!=.68
        assert xyz("ScrollDesk","Brush")[0]==2.38*plan["ScrollDesk"]
        for i,(_,depth) in enumerate(plan["CeramicStand"]):
            assert xyz("CeramicStand",f"Vase{i}Band00")[2]==depth
        for row,values in enumerate(plan["BookShelf"]):
            heights = [props["BookShelf"][f"R{row}C{i}Volume"]["$properties"]["Size"][1] for i in range(5)]
            assert heights==[h for h,c in values] and heights.count(1.46)==1 and heights[2]!=1.46
        world = grounds(seed)
        for name,(x,y,z,*_) in TOWNS.items():
            scope = Scope(seed).child("town",name)
            expected = {(AXIS+x+a,y+h/2,z+b) for s in (-1,1) for a,b,h in grove(scope,s)}
            actual = {tuple(p["$properties"]["CFrame"][:3]) for k,p in world[name].items() if k.startswith("Bole")}
            assert actual==expected and len(actual)==10
    assert all(len(v)>1 for v in seen.values())
    print("64 prop paths, seeded geometry, stable cores, fixed neighbors and five court layouts passed.")


if __name__=="__main__":
    check(Path(sys.argv[1]) if len(sys.argv)>1 else Path("dist"))
    composition()
    landscape_variation()
    variation()
