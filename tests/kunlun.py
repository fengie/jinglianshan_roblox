"""Test the actual kit downloads and the generation boundary."""
from hashlib import sha256
from math import dist
import re
from pathlib import Path
import sys
import xml.etree.ElementTree as ET
from zipfile import ZipFile

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"bench"))
from kunlun import BIOMES, assemble, patch, catalogue, patch_plan, standalone_tree


def name(item):
    return item.findtext("Properties/string[@name='Name']")


def validate(m):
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


def check_sect(doc):
    root, = [p for p in doc.findall("./Item[@class='ReplicatedStorage']/Item") if name(p)=="PeakCourt"]
    groups = root.findall("Item")
    assert sorted(map(name, groups)) == ["East","Formation","HighCourt","Sea","West"]
    pieces = root.findall("Item/Item")
    script, = [p.findtext("Properties/*[@name='Source']") for p in doc.iter("Item") if name(p)=="LightCheck"]
    eye = re.search(r"view == Enum.KeyCode.G then\s+court.Parent = workspace.*?lookAt\(Vector3.new\(([^)]*)\)",script,re.S)
    assert eye, "Missing sect camera"
    camera = tuple(map(float,eye.group(1).split(",")))
    assert len(pieces) <= 550
    for prefix,count in {"Court":15,"Finial":7,"Span":18,"Vapor":28,
                         "Seal":48,"Orbit":108,"Nimbus":48}.items():
        assert sum(name(p).startswith(prefix) for p in pieces)==count, prefix
    for p in pieces:
        assert p.get("class")=="Part"
        frame = p.find("Properties/CoordinateFrame[@name='CFrame']")
        center = tuple(float(frame.findtext(axis)) for axis in "XYZ")
        assert dist(center,camera) < 330, ("Review distant sect geometry",name(p))
        assert p.findtext("Properties/bool[@name='Anchored']")=="true"
        for flag in ("CanQuery","CanCollide","CanTouch","CastShadow"):
            assert p.findtext(f"Properties/bool[@name='{flag}']")=="false"
    print("PeakCourt",len(pieces),"static parts offstage")


def check(folder):
    files = ["KunlunKit.rbxlx","KunlunPieces.zip"]
    assert (folder/"Kunlun.sha256").read_text()=="".join(
        sha256((folder/f).read_bytes()).hexdigest()+"  "+f+"\n" for f in files)
    doc = ET.parse(folder/files[0])
    check_light(doc)
    check_sect(doc)
    models = {name(i):i for i in doc.iter("Item") if i.get("class")=="Model"}
    assert len(models)==29 and models.keys()==catalogue(7319).keys()
    scripts = {name(i):i.findtext("Properties/*[@name='Source']")
               for i in doc.iter("Item") if i.get("class") in ("Script","ModuleScript","LocalScript")}
    assert set(scripts)=={"Fit","Snap","LightCheck"}
    for key,path in (("Fit","Fit.server.luau"),("Snap","Snap.luau"),("LightCheck","LightCheck.client.luau")):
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


if __name__=="__main__":
    check(Path(sys.argv[1]) if len(sys.argv)>1 else Path("dist"))
    variation()
