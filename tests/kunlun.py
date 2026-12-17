"""Test the actual kit downloads and the generation boundary."""
from hashlib import sha256
from math import dist, hypot, radians, tan
from itertools import product
import re
from pathlib import Path
import sys
import xml.etree.ElementTree as ET
from zipfile import ZipFile

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"bench"))
from place_origin import verify_origin
from lake import lake
from river import study, peak_plan, house_plan
from variety import Scope
from kunlun import BIOMES, assemble, patch, catalogue, patch_plan, standalone_tree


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
    assert 8 <= float(light.findtext("Properties/float[@name='ClockTime']")) <= 9
    mist, = doc.findall(".//Item[@class='Atmosphere']")
    assert name(mist) == "ValleyMist"
    assert .3 <= float(mist.findtext("Properties/float[@name='Density']")) <= .4
    assert 1 <= float(mist.findtext("Properties/float[@name='Haze']")) <= 2.5
    grade = light.find("Item[@class='ColorCorrectionEffect']")
    assert name(grade) == "RicePaper" and grade.findtext("Properties/bool[@name='Enabled']") == "true"
    cloud, = doc.findall(".//Item[@class='Clouds']")
    assert cloud in doc.findall("./Item[@class='Workspace']/Item[@class='Terrain']/Item")
    assert name(cloud) == "HighCloud" and cloud.findtext("Properties/bool[@name='Enabled']") == "true"
    for key,cap in (("CloudPass",130),("Festival",75)):
        folder, = [i for i in doc.findall("./Item[@class='ServerStorage']/Item") if name(i)==key]
        pieces = folder.findall("Item")
        assert 0 < len(pieces) <= cap
        for piece in pieces:
            assert piece.get("class") in ("Part","WedgePart")
            props = piece.find("Properties")
            assert props.findtext("bool[@name='Anchored']") == "true"
            for flag in ("CanCollide","CanTouch","CanQuery","CastShadow"):
                assert props.findtext(f"bool[@name='{flag}']") == "false"
        print(key,len(pieces),"static pieces")
    assert not any(i.get("class") in {"ParticleEmitter", "Beam", "SunRaysEffect", "DepthOfFieldEffect",
                                       "BloomEffect", "BlurEffect"} for i in doc.iter("Item"))


def blocks_view(camera, target, box):
    # Clip the camera-to-target segment against each pair of local box faces.
    center, size, rotation = box
    near, far = 0., 1.
    for axis, width in enumerate(size):
        normal = rotation[axis::3]
        start = sum((x-y)*r for x,y,r in zip(camera,center,normal))
        delta = sum((x-y)*r for x,y,r in zip(target,camera,normal))
        if abs(delta) < 1e-8:
            if abs(start) > width/2:
                return False
            continue
        a,b = sorted(((-width/2-start)/delta, (width/2-start)/delta))
        near,far = max(near,a), min(far,b)
        if near >= far:
            return False
    return True


def check_approach(camera, pieces, ranks):
    # Only solid shapes in the packaged study. Mesh clouds need a rendered check.
    boxes = {}
    for part in pieces:
        if name(part).startswith("Vapor"):
            continue
        frame = part.find("Properties/CoordinateFrame")
        size = part.find("Properties/*[@name='size']")
        boxes[part] = (tuple(float(frame.findtext(k)) for k in "XYZ"),
                       tuple(float(size.findtext(k)) for k in "XYZ"),
                       tuple(float(frame.findtext(f"R{i}{j}")) for i,j in product(range(3),repeat=2)))
    targets = [(p,boxes[p][0]) for p in ranks.findall("Item") if name(p).startswith("Cap")]
    assert len(targets)==30
    # Sample the center and both edges just above the paving at workshop scale.
    targets.extend((None,(1400+x*.4,176*.4+.04,z*.4))
                   for x,z in product((-15,0,15),range(-30,4)))
    for owner,point in targets:
        for part,box in boxes.items():
            if part is not owner:
                assert not blocks_view(camera,point,box), (name(part),point)


def check_sect(doc):
    root, = [p for p in doc.findall("./Item[@class='ReplicatedStorage']/Item") if name(p)=="PeakCourt"]
    groups = root.findall("Item")
    assert sorted(map(name, groups)) == ["Assembly","East","Formation","HighCourt","Sea","West"]
    pieces = root.findall("Item/Item")
    script, = [p.findtext("Properties/*[@name='Source']") for p in doc.iter("Item") if name(p)=="LightCheck"]
    views = script.split("local function sectCamera(camera)")[1].split("local function selectView")[0]
    close, far = [tuple(map(float,v.split(","))) for v in re.findall(r"lookAt\(Vector3.new\(([^)]*)",views)]
    targets = [tuple(map(float,v.split(","))) for v in re.findall(r"Focus = CFrame.new\(([^)]*)",views)]
    angles = [tan(radians(float(v)/2)) for v in re.findall(r"FieldOfView = (\d+)",views)]
    assert len(targets)==len(angles)==2

    def fits(index, point):
        # Vertical FOV in a 3:4 Studio pane. Both cameras look down the central axis.
        cx,cy,cz = (close,far)[index]
        tx,ty,tz = targets[index]
        assert cx == tx == 1400 and cz > tz
        length = hypot(cy-ty,cz-tz)
        down, ahead = (cy-ty)/length, (cz-tz)/length
        x,y,z = point
        dy,dz = y-cy,cz-z
        depth = ahead*dz-down*dy
        return max(abs(x-cx)/.75,abs(ahead*dy+down*dz)) < depth*angles[index]

    def vector(part, field):
        v = part.find(f"Properties/*[@name='{field}']")
        return tuple(float(v.findtext(axis)) for axis in "XYZ")

    for wing in (g for g in groups if name(g) in ("East","West")):
        roofs = [p for p in wing.findall("Item") if name(p).startswith("Eave")]
        assert len(roofs)==4
        for roof in roofs:
            x,y,z = vector(roof,"CFrame")
            w,_,d = vector(roof,"size")
            for i,k in product((-.5,.5),repeat=2):
                assert fits(1,(x+i*w,y,z+k*d)), "Side roof clipped"
        decks = [p for p in wing.findall("Item") if name(p).startswith("Span")
                 and vector(p,"size")[2]>4]
        # The ascent is the only deck ending at the high court from the front.
        deck, = [p for p in decks if 15<vector(p,"CFrame")[2]<28 and vector(p,"CFrame")[1]>55]
        frame = deck.find("Properties/CoordinateFrame")
        axis = [float(frame.findtext(f"R{i}0")) for i in range(3)]
        across = [float(frame.findtext(f"R{i}2")) for i in range(3)]
        center = vector(deck,"CFrame")
        length,_,width = vector(deck,"size")
        rails = [p for p in wing.findall("Item") if name(p).startswith("Span")
                 and p is not deck and dist(vector(p,"CFrame"),center)<width]
        assert len(rails)==2
        edges = []
        for rail in rails:
            offset = sum((v-c)*r for v,c,r in zip(vector(rail,"CFrame"),center,across))
            thickness = vector(rail,"size")[2]
            assert abs(abs(offset)+thickness/2-width/2)<.001, "Detached rail"
            edges.append(offset-thickness/2 if offset>0 else offset+thickness/2)
        left,right = sorted(edges)
        assert left <= -12*.4+.001 and right >= 12*.4-.001, "Narrow procession"
        # Both outside corners must land on paving, even on a diagonal span.
        for end,level in ((-.5,108),(.5,176)):
            paving, = [p for p in pieces if name(p).startswith("Court")
                       and abs(vector(p,"CFrame")[1]+vector(p,"size")[1]/2-level*.4)<.001
                       and (level==176 or p in wing.findall("Item"))]
            for side in (-.5,.5):
                for i in (0,2):
                    corner = center[i]+end*length*axis[i]+side*width*across[i]
                    assert abs(corner-vector(paving,"CFrame")[i]) <= vector(paving,"size")[i]/2, "Unsupported corner"
        for fraction,edge in product((.25,.5),(left,right)):
            point = tuple(c+fraction*length*r+edge*s for c,r,s in zip(center,axis,across))
            assert fits(0,point), "Approach bridge clipped"

    cx,cy,cz = close
    ranks, = [g for g in groups if name(g)=="Assembly"]
    assert len(list(ranks.iter("Item"))) == 61
    check_approach((cx,cy,cz),pieces,ranks)
    slots = {"Robe":set(),"Cap":set()}
    for p in ranks.findall("Item"):
        kind = name(p).rstrip("0123456789")
        x,y,z = vector(p,"CFrame")
        w,h,d = vector(p,"size")
        assert abs(x-cx)-w/2 >= 32*.4/2, "Procession aisle blocked"
        slots[kind].add((round((x-cx)/.4), round(z/.4)))
        if kind=="Robe":
            assert abs(y-h/2-176*.4)<.001
        for i,j,k in product((-.5,.5),repeat=3):
            assert fits(0,(x+i*w,y+j*h,z+k*d)), "Rank clipped"
    expected = set(product((-38,-33,-28,-23,-18,18,23,28,33,38),(-22,-14,-6)))
    assert slots["Robe"] == slots["Cap"] == expected
    hall, = [g for g in groups if name(g)=="HighCourt"]
    crown, = [p for p in hall.findall("Item") if name(p).startswith("Finial")
              and float(p.findtext("Properties/CoordinateFrame/X"))==cx]
    x,y,z = vector(crown,"CFrame")
    assert fits(0,(x,y+vector(crown,"size")[1]/2,z)), "High hall clipped"
    assert len(pieces) <= 538
    for prefix,count in {"Court":15,"Finial":7,"Span":18,"Vapor":28,
                         "Seal":48,"Orbit":72,"Nimbus":32}.items():
        assert sum(name(p).startswith(prefix) for p in pieces)==count, prefix
    for p in pieces:
        assert p.get("class")=="Part"
        frame = p.find("Properties/CoordinateFrame[@name='CFrame']")
        center = tuple(float(frame.findtext(axis)) for axis in "XYZ")
        assert dist(center,far) < 330, ("Review distant sect geometry",name(p))
        assert p.findtext("Properties/bool[@name='Anchored']")=="true"
        for flag in ("CanQuery","CanCollide","CanTouch","CastShadow"):
            assert p.findtext(f"Properties/bool[@name='{flag}']")=="false"
    from sect import precinct
    original = precinct(7319)
    assert original == precinct(7319)
    for seed in range(8):
        other = precinct(seed)
        assert [k for k in original if original[k]!=other[k]] == ["Assembly"]
    print("PeakCourt",len(pieces),"static parts offstage")


def check_lake(doc):
    scene, = [p for p in doc.findall("./Item[@class='Workspace']/Item") if name(p)=="MirrorLake"]
    parts = scene.findall(".//Item[@class='Part']")
    assert 500 < len(parts) < 850
    for family,n in {"Seal":48,"Orbit":48,"Cascade":8,"Pine":16,"Cumulus":42,"Landing":6}.items():
        assert sum(name(item).startswith(family) for item in parts)==n
    def walkable():
        supports = {}
        for item in parts:
            props = item.find("Properties")
            assert props.findtext("bool[@name='Anchored']")=="true"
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
    pillar = next(p for p in parts if name(p).startswith("Pillar"))
    x = pillar.find("Properties/CoordinateFrame/X")
    old,x.text = x.text,"3072"
    try:
        walkable()
    except AssertionError:
        x.text = old
    else:
        raise AssertionError("pillar inside clear court accepted")
    walkable()
    base = lake(7319)
    for seed in range(16):
        other = lake(seed)
        assert other["Ground"]==base["Ground"] and other["Mandala"]==base["Mandala"]
        assert other["Mists"]!=base["Mists"] and other["Horizon"]!=base["Horizon"]
    assert base==lake(7319)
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
    original = study(7319)
    for key,group in [(("east",1),"EastBank"),(("ridge",-3),"Ridge")]:
        revised = study(7319,{key:1})
        assert {k for k in original if original[k]!=revised[k]}=={group}
    assert original==study(7319)
    print("256 regions, 3072 houses and 2048 peaks. Isolated house and peak rerolls passed.")


def check(folder):
    files = ["KunlunKit.rbxlx","KunlunPieces.zip"]
    assert (folder/"Kunlun.sha256").read_text()=="".join(
        sha256((folder/f).read_bytes()).hexdigest()+"  "+f+"\n" for f in files)
    doc = ET.parse(folder/files[0])
    verify_origin(doc, "KunlunKit", downloaded=len(sys.argv)>1)
    assert (folder/files[0]).stat().st_size <= 4*1024*1024
    # Count all packaged objects, including offstage and storage content.
    instances = sum(1 for _ in doc.iter("Item"))
    print("Workshop instances",instances,"of 4600")
    assert instances <= 4600, "Review the full workshop cost before adding more instances"
    check_lake(doc)
    check_river(doc)
    check_light(doc)
    check_sect(doc)
    models = {name(i):i for i in doc.iter("Item") if i.get("class")=="Model"}
    assert len(models)==29 and models.keys()==catalogue(7319).keys()
    scripts = {name(i):i.findtext("Properties/*[@name='Source']")
               for i in doc.iter("Item") if i.get("class") in ("Script","ModuleScript","LocalScript")}
    assert set(scripts)=={"Fit","Snap","Residents","Schedule","LightCheck"}
    for key,path in (("Fit","Fit.server.luau"),("Snap","Snap.luau"),("Residents","Residents.luau"),("Schedule","Schedule.luau"),("LightCheck","LightCheck.client.luau")):
        assert scripts[key].strip()==(Path(__file__).resolve().parents[1]/"bench"/path).read_text(encoding="utf8").strip()
    with ZipFile(folder/files[1]) as archive:
        assert sorted(archive.namelist())==sorted(k+".rbxmx" for k in models)
        for key,item in models.items():
            origin, = [p for p in item.findall("Item") if name(p)=="Origin"]
            expected = standalone_tree(item,origin).getroot()
            data = archive.read(key+".rbxmx")
            assert ET.tostring(expected,encoding="utf-8")==data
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
    print("29 workshop pieces match exports. Broken court rejected and clean copy restored.")


def variation():
    assets,_ = assemble()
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
