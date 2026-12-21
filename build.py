"""Build the main gallery from the two editable libraries, without a second asset list."""
import json
from decimal import Decimal
from pathlib import Path
import subprocess
import sys
import xml.etree.ElementTree as ET

sys.path.insert(0, str(Path(__file__).resolve().parent / "bench"))
from courtyard import NAMES
from rain import BAY, bays
from towns import landings
from kit import assemble, node, part, validate_collision, GOLD
from kunlun import workshop, BIOMES
from place_origin import add_origin

SEED = 7319
WINGS = ("Market", "Garden", "Craft", "River", "Road", "Shrine", "Village", "Farm")


def move(model, x, z):
    origin = model["Origin"]["$properties"]["CFrame"]
    dx, dz = x - origin[0], z - origin[2]
    for item in model.values():
        if isinstance(item, dict) and item.get("$className") == "Part":
            frame = item["$properties"]["CFrame"]
            frame[0] += dx
            frame[2] += dz


# Centre of each clear landing, four studs above the walking surface.
PEAK_STOPS = landings()
LANDINGS = {
    "Gate": (0,4,96), **{name:PEAK_STOPS[name] for name in
        ("High court","Great hall","West peak","East peak","West pass","East pass")},
    "Mirror lake": (3072,262,138), "Lake palace": (3072,305,-173),
    "West shrine": (2967,332,-164), "East shrine": (3177,332,-164),
    "River town": (-640,4,183), "River palace": (-640,16,-148),
    "Summit": (0,252,-560), "Roof rack": (0,2,-126), "Patches": (0,2,-285),
}


def gallery():
    tree = workshop(SEED,walkable=True)
    add_origin(tree, "Jinglianshan")
    tree["StarterPlayer"]["StarterPlayerScripts"]["Gallery"] = {"$path": "../bench/Gallery.client.luau"}
    tree["ReplicatedStorage"]["Flow"] = {"$path":"../bench/Flow.luau"}
    tree["ReplicatedStorage"]["Actors"] = {"$path":"../bench/Actors.luau"}
    tree["ServerScriptService"]["Sect"] = {"$path":"../bench/Sect.server.luau"}
    tree["StarterPlayer"]["StarterPlayerScripts"]["Wardrobe"] = {"$path":"../bench/Wardrobe.client.luau"}
    tree["ReplicatedStorage"]["Attire"] = {"$path":"../bench/Attire.luau"}
    tree["ReplicatedStorage"]["CharacterSheet"] = node("RemoteEvent")
    for module in ("Profiles", "Ledger"):
        tree["ServerScriptService"][module] = {"$path":f"../bench/{module}.luau"}
    world = tree["Workspace"]
    index = tree["ReplicatedStorage"]["Catalogue"] = node("Folder")
    stops = tree["ReplicatedStorage"]["Travel"] = node("Folder")
    for i,(label,pos) in enumerate(LANDINGS.items(),1):
        stops[f"{i:02} {label}"] = node("Vector3Value",Value=list(pos))
    props = world["Exhibits"] = node("Folder")
    kit = world["Kit"]
    assets, _ = assemble()
    groups = []

    def section(label, names, method):
        names = list(names)
        assert names and not set(names).intersection(props) and label not in index
        groups.append(names)
        index[label] = node("StringValue", Value="|".join([str(len(groups)), method, *names]))

    study = bays()
    section("Rain Court", study, "Visit either bay. Press T repeatedly for dusk, night, dawn, noon and back to live time.")
    for i, (key, item) in enumerate(study.items()):
        props[key] = item
        move(item, 120 + i*BAY, -8)

    # Keep the snap demonstration's 3 by 3 court and its side patches clear.
    for i, wing in enumerate(WINGS):
        side = -1 if i % 2 == 0 else 1
        z = 115 - 26 * (i // 2)
        row = NAMES[i * 8:i * 8 + 8]
        # Keep the physical RiverWalk and RiverInlay identifiers stable.
        section("Food & Water" if wing == "River" else wing, row,
                "One collision core per prop. Trim ignores touch and queries.")
        inset = i in (2, 3, 4, 5)
        start = 80 if inset else 48
        part(world, wing+"Walk", (side*(184+start)/2, -1, z+4), (184-start, 2, 25), "817974", "Slate", solid=True)
        part(world, wing+"Inlay", (side*116, .02, z+5), (136, .04, .24), GOLD, "Metal", solid=False)
        for j, key in enumerate(row):
            x = side * (91 + j*12 if inset else 62 + j*16)
            props[key] = assets[key]
            move(props[key], x, z)
            part(world, key+"Stand", (x,.05,z), (10,.1,10), "49555c", "Slate", solid=False)

    core = [key for key in assets if key not in NAMES]
    section("Foundations", core, "Compare the two lantern states, bridge ends and repeated spans.")
    for j, key in enumerate(core):
        props[key] = assets[key]
        move(props[key], (j-3)*32, -8)

    pieces = [key for key in kit if not key.startswith("$")]
    for i, key in enumerate(pieces):
        if i < 20:
            move(kit[key], (i % 5 - 2)*64, -55 - 51*(i//5))
        else:
            move(kit[key], ((i-20) % 3 - 1)*54, -257 - 49*((i-20)//3))
    section("Paving", [k for k in pieces if kit[k]["Kind"]["$properties"]["Value"] == "Clear"],
            "32 stud cells. Turn roads in quarter turns to connect their exits.")
    section("Bays", [k for k in pieces if kit[k]["Kind"]["$properties"]["Value"] == "Bay"],
            "Stack bays in 16 stud levels. A reserved court rejects structures.")
    section("Roofs", [k for k in pieces if kit[k]["Kind"]["$properties"]["Value"] == "Roof"],
            "Caps need a supporting bay. Compare the profile from each side.")
    for biome in sorted(BIOMES):
        section(biome, [k for k in pieces if k.startswith(biome)],
                f"Seed {SEED} / {biome}. Neighbours rotate trades and keep one quadrant open.")
    assert sorted(key for group in groups for key in group) == sorted([*assets, *pieces, *study])
    # A continuous floor under the racks. The launch court is supplied by Snap.
    world["Workshop"]["$properties"]["Size"] = (384, 2, 592)
    part(world, "NorthWalk", (0,-1,0), (368,2,32), "827d7a", "Slate", solid=True)
    for side in (-1,1):
        part(world, "Guide"+str(side), (side*27,-1.96,-168), (.5,.08,332), GOLD, "Metal", solid=False)
    from finish import finish, check_playable
    finish(world)
    check_playable(world)
    validate_collision(tree)
    return tree


def build(rojo):
    out = Path("dist")
    out.mkdir(exist_ok=True)
    project = out / "gallery.project.json"
    project.write_text(json.dumps({"name": "Gallery", "tree": gallery()}), encoding="utf8")
    path = out / "Jinglianshan.rbxlx"
    subprocess.run([rojo, "build", str(project), "-o", str(path)], check=True)
    doc = ET.parse(path)
    for model in doc.iter("Item"):
        if model.get("class") == "Model":
            origin, = [p for p in model.findall("Item") if p.findtext("Properties/string[@name='Name']") == "Origin"]
            ET.SubElement(model.find("Properties"), "Ref", name="PrimaryPart").text = origin.get("referent")
        # Parts cast shadows by default. Keep every explicit opt-out.
        if model.get("class") == "Part":
            props = model.find("Properties")
            shadow = props.find("bool[@name='CastShadow']")
            if shadow is not None and shadow.text == "true":
                props.remove(shadow)
    # Solid scenery is queryable by default. Preserve all opt-outs and
    # explicit collision contracts on both inspectable model racks.
    for section in doc.find(".//Item[@class='Workspace']").findall("Item"):
        if section.findtext("Properties/string[@name='Name']") in ("Exhibits","Kit"):
            continue
        for props in section.findall(".//Item[@class='Part']/Properties"):
            query = props.find("bool[@name='CanQuery']")
            if query is not None and query.text == "true" and props.findtext("bool[@name='CanCollide']") == "true":
                props.remove(query)
    # Only referenced instances need XML IDs. Keep every PrimaryPart and other link.
    refs = {ref.text for ref in doc.iter("Ref")}
    for item in doc.iter("Item"):
        if item.get("referent") not in refs:
            item.attrib.pop("referent", None)
    # Keep tiny rotations exact. Decimal shortens long runs of zeros without
    # rounding through a binary float or snapping near-zero values to zero.
    for frame in doc.iter("CoordinateFrame"):
        for component in frame:
            if component.text == "-0":
                component.text = "0"
            elif component.text.startswith(("0.000000", "-0.000000")):
                component.text = min(component.text, str(Decimal(component.text)), key=len)
    # .25 and 0.25 are the same XML float. Only shorten positive Part sizes.
    for size in doc.findall(".//Item[@class='Part']/Properties/Vector3[@name='size']"):
        for axis in size:
            if axis.text.startswith("0."):
                axis.text = axis.text[1:]
    # Strip only XML layout whitespace. Preserve source and property strings.
    for element in doc.iter():
        if len(element) and not (element.text or "").strip():
            element.text = None
        element.tail = None
    doc.write(path, encoding="utf-8")


if __name__ == "__main__":
    build(sys.argv[1] if len(sys.argv)>1 else "rojo")
