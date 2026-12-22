"""Verify the primary place, including catalogue reachability and all shipped scripts."""
from pathlib import Path
import hashlib
import json
import sys
import xml.etree.ElementTree as ET

sys.path.insert(0, str(Path(__file__).resolve().parent / "bench"))
from kit import assemble
from rain import bays
from kunlun import catalogue
from place_origin import label, origin_fields, verify_origin

pin = json.loads(Path(".heaven/domain.json").read_text(encoding="utf8"))
assert pin["contract"] == "playtest-receipt/v1"
assert hashlib.sha256(Path("contracts/playtest-v1.json").read_bytes()).hexdigest() == pin["sha256"]


def named(node):
    return node.findtext("Properties/string[@name='Name']")


def child(parent, name):
    item, = [i for i in parent.findall("Item") if named(i)==name]
    return item


def check_travel(scene, storage):
    from build import LANDINGS
    child(child(scene,"Terrain"),"HighCloud")
    # Budget actual shipped animated contours, including additions to existing banks.
    for layer,limit in [(child(scene,"CloudPass"),20),
                        (child(child(scene,"PeakCourt"),"Sea"),20),
                        (child(child(scene,"MirrorLake"),"Mists"),148)]:
        count = sum(named(item)=="Contour" for item in layer.iter("Item"))
        assert 0 < count <= limit, (named(layer),count,limit)
    stops = child(storage,"Travel").findall("Item")
    assert len(stops)==len(LANDINGS)
    def vector(part,path):
        return [float(part.findtext(f"Properties/{path}/{k}")) for k in "XYZ"]
    floors = []
    bridges = 0
    for part in scene.iter("Item"):
        if part.get("class")!="Part" or part.findtext("Properties/bool[@name='CanCollide']")!="true":
            continue
        x,y,z = vector(part,"CoordinateFrame")
        w,h,d = vector(part,"Vector3[@name='size']")
        if named(part).startswith("Span") and d>10:
            bridges += 1
            assert abs(float(part.findtext("Properties/CoordinateFrame/R10")))<.8
        if named(part).startswith(("Court","Spire","Dais","Plaza","Causeway","Quay","Workshop")):
            floors.append((x,y+h/2,z,w/2,d/2))
    assert bridges==12, bridges
    for stop in stops:
        assert stop.get("class")=="Vector3Value"
        x,y,z = vector(stop,"Vector3")
        assert (x,y,z)==LANDINGS[named(stop)[3:]]
        if named(stop).endswith(" Gate"):
            continue  # Snap builds the spawn court at runtime.
        assert any(abs(x-a)+10<=w and abs(z-c)+5<=d and abs(y-b-4)<.01
                   for a,b,c,w,d in floors), named(stop)


def verified_scripts(doc):
    """Return script text only after matching the full local manifest and actor locations."""
    storage, = doc.findall("Item[@class='ReplicatedStorage']")
    scripts = [(i.get("class"),named(i),i.findtext("Properties/*[@name='Source']"))
               for i in doc.iter("Item") if i.get("class").endswith("Script")]
    bench = Path(__file__).resolve().parent / "bench"
    expected = [(kind, file.split(".")[0],(bench/file).read_text(encoding="utf8"))
                for kind,file in (("Script","Peers.server.luau"),("ModuleScript","Lantern.luau"),("LocalScript","Check.client.luau"),("ModuleScript","HerbStudy.luau"),("ModuleScript","Actors.luau"),("ModuleScript","Attire.luau"),("ModuleScript","PreviewCamera.luau"),("ModuleScript","Profiles.luau"),
                                  ("ModuleScript","Ledger.luau"),("LocalScript","Wardrobe.client.luau"),
                                  ("ModuleScript","Flow.luau"),("Script","Sect.server.luau"),("Script","Fit.server.luau"),("ModuleScript","Snap.luau"),("ModuleScript","Residents.luau"),("ModuleScript","Schedule.luau"),
                                  ("LocalScript","LightCheck.client.luau"),("LocalScript","Gallery.client.luau"))]
    if len(scripts) != len(expected) or set(scripts) != set(expected):
        raise ValueError("Restore gallery scripts")
    starters, = doc.findall("Item[@class='StarterPlayer']/Item[@class='StarterPlayerScripts']")
    server, = doc.findall("Item[@class='ServerScriptService']")
    for owner, pair in ((storage, ("Actors","Flow","Attire","PreviewCamera")), (starters, ("Residents","Schedule","HerbStudy")),
                        (server, ("Profiles","Ledger"))):
        for key in pair:
            if child(owner,key).get("class") != "ModuleScript":
                raise ValueError(f"Misplaced module {key}")
    return {name: source for _, name, source in scripts}


def replay_scripts(path, revision):
    if path.stat().st_size > 4*1024*1024:
        raise ValueError("Gallery exceeds size budget")
    doc = ET.parse(path)
    origins = [(n.text, v.text if v is not None else None) for n,v in origin_fields(doc)]
    if origins != [label("Jinglianshan", revision)]:
        raise ValueError("Replay needs the gallery from this checkout revision")
    return verified_scripts(doc)


def check(doc):
    verify_origin(doc, "Jinglianshan")
    scene = doc.find("Item[@class='Workspace']")
    storage = doc.find("Item[@class='ReplicatedStorage']")
    loom = [it.findtext("Properties/string[@name='Value']") for it in storage.findall("Item[@class='StringValue']")
            if named(it) == "SunLoom"]
    assert loom == [Path("bench/loom.json").read_text(encoding="utf8")]
    portrait = child(storage,"Portrait").findtext("Properties/string[@name='Value']")
    assert portrait == Path("bench/portrait.json").read_text(encoding="utf8")
    points, faces, controls = json.loads(portrait)
    assert len(points)==1545 and len(faces)==1894
    assert len(controls)==len({row[0] for row in controls})==464
    assert all(len(row)==7 and 1<=row[0]<=len(points) and any(row[1:]) and
               all(type(d) is int and abs(d)<450 for d in row[1:]) for row in controls)
    assert min(row[2] for row in controls)<-250
    assert max(row[5] for row in controls)>=120
    assert all(1<=min(a,b,c) and max(a,b,c)<=len(points) and len({a,b,c})==3 and 0<=color<=0xffffff
               for a,b,c,color in faces)
    flags = [it.findtext("Properties/bool[@name='Value']") for it in
             doc.findall("Item[@class='ServerStorage']/Item[@class='BoolValue']") if named(it) == "SessionOnly"]
    assert flags == ["true"]
    bridge = child(scene,"BridgeLab")
    for name, z in (("BridgeSpan",-22),("BridgeEnd",-34)):
        deck = child(child(child(scene,"Exhibits"),name),"Deck").find("Properties/CoordinateFrame")
        assert (float(deck.findtext("X")),float(deck.findtext("Z"))) == (-162,z)
    check_travel(scene,storage)
    sys.path.insert(0, str(Path(__file__).resolve().parent / "tests"))
    import standards, rain_court
    rain_court.check(doc)
    standards.check(doc)
    standards.mounted_parts(scene)
    scripts = verified_scripts(doc)
    assert child(storage,"CharacterSheet").get("class")=="RemoteEvent"
    views = scripts["LightCheck"]
    if "travelMenu.ZIndex = 4" in views:
        assert "ui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling" in views, "Raised panel obscures travel labels"
    for parent,key in ((scene,"Start"),(scene,"RiverCourt"),(scene,"MirrorLake"),
                       (storage,"VisitCourt"),(scene,"PeakCourt")):
        child(parent,key)
    food = child(child(storage,"Catalogue"),"Food & Water")
    assert food.findtext("Properties/string[@name='Value']").split("|")[2:] == [
        "FruitCart","SteamTower","SpiceBins","NoodleBar","WellHouse","WaterTrough","RainChain","FishDryer"]
    entries = [x.findtext("Properties/string[@name='Value']").split("|")
               for x in child(storage,"Catalogue").findall("Item")]
    assert sorted(int(e[0]) for e in entries)==list(range(1,len(entries)+1))
    assert all(len(e)>2 and e[1] for e in entries)
    from build import OBSERVATIONS
    for _, note, *pieces in entries:
        if pieces[0] in OBSERVATIONS:
            assert note.split("~") == [OBSERVATIONS[k] for k in pieces]
        else:
            assert "~" not in note
    names = [k for e in entries for k in e[2:]]
    assert len(set(names))==len(names)
    positions = []
    study = bays()
    for rack,models in (("Exhibits",assemble() | study),("Kit",catalogue(7319))):
        items = child(scene,rack).findall("Item")
        assert sorted(map(named,items))==sorted(models)
        for item in items:
            key = named(item)
            names.remove(key)
            pivot = child(item,"Origin")
            assert item.findtext("Properties/Ref[@name='PrimaryPart']")==pivot.get("referent")
            assert {named(p) for p in item.findall("Item")}=={k for k in models[key] if not k.startswith("$")}
            assert all(p.findtext("Properties/bool[@name='Anchored']")=="true"
                       for p in item.findall("Item[@class='Part']"))
            x,z = (float(pivot.findtext(f"Properties/CoordinateFrame[@name='CFrame']/{a}")) for a in "XZ")
            radius = 16 if rack=="Kit" else (12 if key in study else 5)
            assert abs(x)+radius<=192 and -392<=z-radius and z+radius<=200
            assert all(max(abs(x-a),abs(z-b))>=radius+r for a,b,r in positions)
            positions.append((x,z,radius))
    assert not names
    return len(positions)


if __name__=="__main__":
    # Exercise the real entry before it can read a place or start Luau.
    import os
    import subprocess
    import tempfile
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        entry = root / "tests/server.py"
        entry.parent.mkdir()
        entry.write_bytes(Path("tests/server.py").read_bytes())
        # Even a believable build label or inherited repository cannot identify an export.
        probe = subprocess.run(
            [sys.executable, "-I", "-B", str(entry), "--place", "absent.rbxlx"],
            cwd=root, capture_output=True, text=True, timeout=15,
            env={**os.environ, "GITHUB_SHA": "a" * 40, "GIT_DIR": str(Path(".git").resolve())})
        assert probe.returncode == 2 and "original checkout" in probe.stderr, probe.stderr
        assert "--place" in probe.stderr and "Traceback" not in probe.stderr

    path = Path("dist/Jinglianshan.rbxlx")
    assert path.stat().st_size <= 4*1024*1024
    doc = ET.parse(path)
    count = check(doc)
    for name in ("Actors", "Schedule", "Flow"):
        module, = [item for item in doc.iter("Item") if named(item)==name and item.get("class")=="ModuleScript"]
        source = module.find("Properties/*[@name='Source']")
        original = source.text
        try:
            source.text += "\n-- unexpected edit"
            verified_scripts(doc)
        except ValueError:
            pass
        else:
            raise AssertionError(f"Accepted a changed {name} module")
        finally:
            source.text = original
        assert verified_scripts(doc)[name] == original
    import standards
    scene = doc.find("Item[@class='Workspace']")
    ground = child(child(scene,"MirrorLake"),"Ground")
    court = child(child(scene,"PeakCourt"),"High court")
    hall = child(child(scene,"RiverCourt"),"Hall")
    # A real assembled roof must fail even when the two physics flags agree.
    import copy
    tile = next(p for p in hall.findall("Item") if named(p).startswith("Tile"))
    for changes,reason in [({"CanCollide":"false","CanQuery":"false"},"structural collision"),
                           ({"Material":"272"},"missing surface"),
                           ({"Color3uint8":"16711680"},"outside palette")]:
        broken = copy.deepcopy(tile)
        props = broken.find("Properties")
        for key,raw in changes.items():
            field = props.find(f"*[@name='{key}']")
            if field is None:
                assert key == "CanQuery"
                field = ET.SubElement(props,"bool",name=key)
            field.text = raw
        hall.remove(tile)
        hall.append(broken)
        try:
            standards.check(doc)
        except (ValueError,AssertionError) as error:
            assert reason in str(error), error
        else:
            raise AssertionError(f"Accepted roof with {changes}")
        finally:
            hall.remove(broken)
            hall.append(tile)
    standards.check(doc)
    for parent,tag,offset in [(ground,"Lamp",-1),(court,"Bracket",.25),
                              (child(scene,"PeakCourt"),"Apron",34),(hall,"Side",4)]:
        piece = min((p for p in parent.findall("Item") if named(p).startswith(tag)),
                    key=lambda p:float(p.findtext("Properties/CoordinateFrame/Y")))
        field = "Vector3/Z" if tag in ("Apron","Side") else "CoordinateFrame/Y"
        target = piece.find("Properties/"+field)
        original = [(target,target.text)]
        target.text = str(float(target.text)+offset)
        if tag=="Lamp":
            for axis,extent in zip("XYZ",("2","4","2")):
                node = piece.find("Properties/Vector3/"+axis)
                original.append((node,node.text))
                node.text = extent
        try:
            standards.mounted_parts(scene)
        except AssertionError:
            pass
        else:
            raise AssertionError(f"Bad {tag} joint accepted")
        finally:
            for node,text in original:
                node.text = text
        standards.mounted_parts(scene)
    row = child(doc.find("Item[@class='ReplicatedStorage']"),"Catalogue").find("Item/Properties/string[@name='Value']")
    baseline = row.text
    row.text = baseline+"|TeaCounter"
    try:
        check(doc)
    except AssertionError:
        pass
    else:
        raise AssertionError("Duplicate catalogue entry accepted")
    row.text = baseline
    assert check(doc)==count
    print(f"Gallery verified. {count} exhibits, all scripts, placement, duplicate rejection and recovery.")

    place = Path("dist/Jinglianshan.rbxlx")
    Path("dist/SHA256SUMS.txt").write_text(hashlib.sha256(place.read_bytes()).hexdigest()+"  "+place.name+"\n", encoding="ascii", newline="\n")
