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

# Keep observations with the piece even when a shelf is rearranged.
OBSERVATIONS = {
    "TeaCounter": "Find the tiny green knob under the kettle handle.",
    "HerbRack": "Two sprigs share each box. Count the pale tags.",
    "RiceChest": "Two dark bands flank a single brass clasp.",
    "CeramicStand": "Follow the steps from each vase's belly to its neck.",
    "ScrollDesk": "Find the brush beside the dark ink well.",
    "BookShelf": "Follow the pale labels as the books change height.",
    "BellFrame": "Dark and bright bands widen toward the bell's mouth.",
    "DrumStand": "Count the brass tacks around the drumhead.",
    "StoneSeat": "Two cushions leave a strip of bare stone between them.",
    "IncenseTable": "Three thin sticks rise from the bed of ash.",
    "LotusBasin": "Look for a glint of gold at the heart of each flower.",
    "ScreenWall": "Turn the screen to see how far its feet reach.",
    "BambooGrove": "Follow the joints up a single cane.",
    "RockGarden": "Straight rake marks run past the uneven stones.",
    "BannerPole": "Follow the gold stripes to the edges of the silk.",
    "PathBeacon": "Turn the light until one dark post hides another.",
    "DyeVat": "Blue silk folds over the wooden rim.",
    "SilkLoom": "Upright threads give way to five bands of gold.",
    "ThreadTree": "Look for the axle through each bobbin.",
    "ClothPress": "Follow the screw down to the stack of folded cloth.",
    "PaperDryer": "Find the little red mark on each hanging sheet.",
    "BrushPot": "Which brush stands highest above the rim?",
    "SealBench": "Match the red impressions to the seal.",
    "PrintRack": "Follow one row. The upright stroke shifts sideways.",
    "FruitCart": "Look for the little leaves tucked among the fruit.",
    "SteamTower": "Four baskets, one fire. Watch the lid knock twice as the steam escapes.",
    "SpiceBins": "Find a pale scoop behind each mound.",
    "NoodleBar": "Spot the pairs of sticks laid across the bowls.",
    "WellHouse": "Trace the line from the axle to the bucket.",
    "WaterTrough": "Follow the stream from the spout to the pool.",
    "RainChain": "Follow the bells down to the basin.",
    "FishDryer": "Look for the small dark eye on each catch.",
    "Waystone": "Find the moss below the gold marks.",
    "TrailSign": "Tiny pale steps form the tips of the arrows.",
    "PackFrame": "Turn the frame to see how the blanket is strapped on.",
    "TravelChest": "Find the dark mark at the centre of the clasp.",
    "TeaFlask": "A red cord leads down to a golden tassel.",
    "RainCape": "A green sash gathers the reeds below the hat.",
    "MapBoard": "Trace the green route between the two red pins.",
    "RestBench": "A thin gold line runs along the backrest.",
    "ShrineRoof": "Look for the light above the altar.",
    "OfferingTray": "Can you pick out the pears among the fruit?",
    "VotiveWall": "Follow a tie from the beam down to its plaque.",
    "BronzeUrn": "Turn the urn to see how the handles join the body.",
    "PrayerTree": "Look for red and gold wishes among the leaves.",
    "StonePagoda": "Follow the shrinking roofs up to the spire.",
    "TempleGong": "Turn the gong to see how far its dark centre projects.",
    "RibbonPillar": "Find the hem at the bottom of the silk.",
    "LatticeWall": "Look through the grid for the pale paper behind it.",
    "MoonWindow": "Short straight pieces trace the curve of the moon.",
    "CourtyardDoor": "A pair of dark handles marks the centre seam.",
    "CornerPost": "Trace the brackets out from the column.",
    "TileFence": "Follow the row of tiles along the fence.",
    "RainAwning": "Look beneath the fringe for a place to sit.",
    "HouseFront": "Two paper screens flank the door.",
    "WatchTower": "Find the lamp between the railing and the roof.",
    "RicePaddy": "Gold tips rise above the flooded field.",
    "TeaBush": "Look for the lighter buds above the dark leaves.",
    "PersimmonTree": "Pairs of orange fruit hang beneath the leaves.",
    "Trellis": "Follow a climbing vine up to its flowers.",
    "GrainMill": "Trace the long arm from the millstone to the handle.",
    "StrawStack": "Look for the dark ties binding the bales.",
    "SeedCart": "Find the ties at the tops of the sacks.",
    "WindBell": "Look for the thin gold lip on each glass bell.",
}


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
    tree = workshop(SEED)
    add_origin(tree, "Jinglianshan")
    tree["StarterPlayer"]["StarterPlayerScripts"]["Gallery"] = {"$path": "../bench/Gallery.client.luau"}
    tree["ReplicatedStorage"]["Flow"] = {"$path":"../bench/Flow.luau"}
    tree["ReplicatedStorage"]["Actors"] = {"$path":"../bench/Actors.luau"}
    tree["ServerScriptService"]["Sect"] = {"$path":"../bench/Sect.server.luau"}
    tree["StarterPlayer"]["StarterPlayerScripts"]["Wardrobe"] = {"$path":"../bench/Wardrobe.client.luau"}
    tree["ReplicatedStorage"]["PreviewCamera"] = {"$path":"../bench/PreviewCamera.luau"}
    tree["ReplicatedStorage"]["Attire"] = {"$path":"../bench/Attire.luau"}
    tree["ReplicatedStorage"]["CharacterSheet"] = node("RemoteEvent")
    for module in ("Profiles", "Ledger"):
        tree["ServerScriptService"][module] = {"$path":f"../bench/{module}.luau"}
    tree["ServerStorage"]["SessionOnly"] = node("BoolValue", Value=True)
    tree["StarterPlayer"]["StarterPlayerScripts"]["HerbStudy"] = {"$path":"../bench/HerbStudy.luau"}
    world = tree["Workspace"]
    # Store one local-space recipe. Only visitors to the stop need its detail.
    recipe = Path(__file__).with_name("bench").joinpath("loom.json").read_text(encoding="utf8")
    portrait = Path(__file__).with_name("bench").joinpath("portrait.json").read_text(encoding="utf8")
    tree["ReplicatedStorage"]["Portrait"] = node("StringValue", Value=portrait)
    tree["ReplicatedStorage"]["SunLoom"] = node("StringValue", Value=recipe)
    index = tree["ReplicatedStorage"]["Catalogue"] = node("Folder")
    stops = tree["ReplicatedStorage"]["Travel"] = node("Folder")
    for i,(label,pos) in enumerate(LANDINGS.items(),1):
        stops[f"{i:02} {label}"] = node("Vector3Value",Value=list(pos))
    props = world["Exhibits"] = node("Folder")
    kit = world["Kit"]
    assets = assemble()
    tree["ReplicatedStorage"]["Lantern"] = {"$path":"../bench/Lantern.luau"}
    tree["StarterPlayer"]["StarterPlayerScripts"]["Check"] = {"$path":"../bench/Check.client.luau"}
    bridge = world["BridgeLab"] = node("Folder")
    # Start on NorthWalk and finish between the racks. Reuse the real exhibits.
    part(bridge,"Court1",(-162,-.6,-52),(28,1.2,24),"807675","Slate",solid=True)
    part(bridge,"River",(-162,-3,-28),(28,.5,24),"215659","Glass",solid=False,Transparency=.22)
    tree["ServerScriptService"]["Peers"] = {"$path":"../bench/Peers.server.luau"}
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
    assert OBSERVATIONS.keys() == set(NAMES)
    assert all(note and len(note) <= 71 and not {"|", "~"}.intersection(note)
               for note in OBSERVATIONS.values())
    for i, wing in enumerate(WINGS):
        side = -1 if i % 2 == 0 else 1
        z = 115 - 26 * (i // 2)
        row = NAMES[i * 8:i * 8 + 8]
        # Keep the physical RiverWalk and RiverInlay identifiers stable.
        section("Food & Water" if wing == "River" else wing, row,
                "~".join(OBSERVATIONS[name] for name in row))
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
        if key in ("BridgeSpan","BridgeEnd"):
            move(props[key], -162, -22 if key == "BridgeSpan" else -34)
        else:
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
    from package import single_target, source_policy
    out = Path("dist")
    single_target(out)
    source_policy(Path(__file__).resolve().parent)
    tree = gallery()
    out.mkdir(exist_ok=True)
    project = out / "gallery.project.json"
    project.write_text(json.dumps({"name":"Gallery","tree":tree}), encoding="utf8")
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
            # Decorative trim uses the same implicit faces as the landscape.
            # Preserve every contact flag, authored joint and load-bearing face.
            if props.findtext("bool[@name='CanCollide']") == "false" and props.findtext("bool[@name='CanTouch']") == "false":
                for face in ("TopSurface", "BottomSurface"):
                    token = props.find(f"token[@name='{face}']")
                    if token is not None and token.text == "0":
                        props.remove(token)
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
