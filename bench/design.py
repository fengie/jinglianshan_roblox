"""One decision path for authoring, preview and the shipping generators."""
import argparse
from pathlib import Path
import json
import subprocess
import sys
from tempfile import TemporaryDirectory
import xml.etree.ElementTree as ET

from variety import Scope

DEFAULT = 7319
# Each node adds constraints to its parent. Keep actions and sockets fixed.
TREE = {
    "scene": (None, "Name the action. Read the silhouette at arrival, the group on approach and one trace of use up close."),
    "prop": ("scene", "Keep one grounded core, a readable working face and clear grip or service space. Fit the display cell."),
    "service": ("prop", "Group tools by use. Offset the main tool against a smaller repeated group. Leave a free work surface."),
    "TeaCounter": ("service", "Keep the kettle left, lead its spout toward the cups. Pull one cup forward for service."),
    "ScrollDesk": ("service", "Frame the sheet with rolls. Rest a brush beside the inkstone outside the writing."),
    "display": ("prop", "Group related objects. Give one a distinct scale or finish. Separate outlines with gaps."),
    "BookShelf": ("display", "Group bindings by shelf. Let one taller volume break the color rhythm per row."),
    "CeramicStand": ("display", "Space three profiles apart. Offset the tallest glazed vessel. Leave the mouth legible."),
    "map": ("scene", "Lock traversal, fighting room and sightlines before dressing the perimeter. Compare the walking view with UI."),
    "court": ("map", "Keep the hall and paired gate on axis. Lead the eye along the paving. Vary the edges."),
    "grove": ("court", "Cluster two and three trees around a pause. Separate their heights. Keep crowns off the path."),
}
VARIANTS = ("TeaCounter","ScrollDesk","CeramicStand","BookShelf")


FAMILIES = {
    "storage": ("Align the load with its support. Keep the opening clear and put tags or ties on the accessible face.",
                "HerbRack RiceChest PackFrame TravelChest TeaFlask RainCape BrushPot"),
    "craft": ("Follow the material from supply to tool to output. Cluster repeats on the supply side. Preserve operator space.",
              "DyeVat SilkLoom ThreadTree ClothPress PaperDryer SealBench PrintRack GrainMill"),
    "market": ("Face the buyer. Keep stock behind the handoff edge and frame the goods with a rim or rack.",
               "FruitCart SteamTower SpiceBins NoodleBar FishDryer SeedCart"),
    "water": ("Show where water enters and collects. Keep the lip readable and the draw side accessible.",
              "LotusBasin WellHouse WaterTrough RainChain"),
    "signal": ("Read the marker above eye level from the approach. Keep the hanging or sounding element clear of its support.",
               "BellFrame DrumStand BannerPole PathBeacon Waystone TrailSign MapBoard TempleGong WindBell WatchTower"),
    "ritual": ("Center the ceremonial silhouette. Use a small contrasting band or offering to mark the point of attention.",
               "IncenseTable ShrineRoof OfferingTray VotiveWall BronzeUrn PrayerTree StonePagoda RibbonPillar"),
    "frame": ("Repeat structural bays on a shared datum. Keep openings clear. End trim at the joint and inspect from both sides.",
              "ScreenWall LatticeWall MoonWindow CourtyardDoor CornerPost TileFence RainAwning HouseFront Trellis"),
    "rest": ("Preserve a clear sitting plane. Show weight through supports and keep the foot side open.",
             "StoneSeat RestBench"),
    "land": ("Read the mass first. Vary small growth or stone profiles within its footprint. Keep the path edge quiet.",
             "BambooGrove RockGarden RicePaddy TeaBush PersimmonTree StrawStack"),
}
for family, (rule, members) in FAMILIES.items():
    TREE[family] = ("prop",rule)
    for member in members.split():
        if member in TREE:
            raise ValueError(f"Duplicate recipe {member}")
        TREE[member] = (family,"Match the existing core and material vocabulary. Check the working face from +Z.")


def path(key):
    chain = []
    while key is not None:
        if key in chain:
            raise ValueError("Composition cycle")
        chain.append(key)
        key = TREE[key][0]
    return chain[::-1]


def focus(scope, slots):
    """Choose a feature away from dead center. Never consume a neighbor's stream."""
    return scope.pick("focus",tuple(i for i in range(slots) if i!=slots//2))


def layout(key, seed=DEFAULT):
    scope = Scope(seed).child("prop",key)
    if key=="TeaCounter":
        guest = focus(scope,3)
        return [(round(.18+i*.88,2),.68 if i==guest else scope.child("cup",i).pick("depth",(-.24,.05))) for i in range(3)]
    if key=="ScrollDesk":
        return scope.pick("tool side",(-1,1))
    if key=="CeramicStand":
        lead = focus(scope,3)
        return [(2.25 if i==lead else 1.32 if i==1 else .82,
                 .18 if i==lead else -.16) for i in range(3)]
    if key=="BookShelf":
        rows = []
        for row in range(3):
            shelf = scope.child("shelf",row)
            hero = focus(shelf,5)
            base = scope.cycle("cloth",row,(0,1,2))
            rows.append([(1.46,(base+1)%3) if i==hero else
                         (shelf.child("book",i).pick("height",(.92,1.06,1.17)),base)
                         for i in range(5)])
        return rows
    raise ValueError(key)


def grove(scope, side):
    edge = scope.child("court",side)
    lead = focus(edge,5)
    centers = edge.pick("groups",((-35,7,79,121,163),(-35,7,49,121,163)))
    result = []
    for i,z in enumerate(centers):
        tree = edge.child("tree",i)
        x = side*tree.pick("row",(310,350,390))
        h = 48 if i==lead else tree.pick("height",(23,29,35))
        result.append((x,z,h))
    return result


def emit(key,seed,target,rojo):
    from courtyard import collection
    from kit import model,part
    export_model(key,collection(model,part,seed)[key],target,rojo)


def export_model(key,piece,target,rojo,courtyard_cell=True):
    from kit import standalone_tree, validate_collision
    from finish import finish, check_playable
    finish(piece)
    check_playable(piece)
    validate_collision(piece, key)
    from studio_cells import check_cell
    from studio_terraces import check_connections
    sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"tests"))
    from standards import joints
    if target.suffix!=".rbxmx" or target.exists():
        raise ValueError("Choose a new .rbxmx path")
    with TemporaryDirectory() as tmp:
        project = Path(tmp)/"preview.project.json"
        result = Path(tmp)/"preview.rbxlx"
        tree = {"$className":"DataModel","Workspace":{"$className":"Workspace",key:piece}}
        project.write_text(json.dumps({"name":"Preview","tree":tree}),encoding="utf8")
        subprocess.run([rojo,"build",str(project),"-o",str(result)],check=True,stdout=sys.stderr)
        item = ET.parse(result).find("Item[@class='Workspace']/Item[@class='Model']")
        origin, = [p for p in item.findall("Item") if p.findtext("Properties/string[@name='Name']")=="Origin"]
        ET.SubElement(item.find("Properties"),"Ref",name="PrimaryPart").text=origin.get("referent")
        if courtyard_cell:
            check_cell(item,(0,0,0))
        check_connections(item)
        joints(item)
        assert len(item.findall("Item"))<=81
        data = ET.tostring(standalone_tree(item,origin).getroot(),encoding="utf8")
    with target.open("xb") as output:
        output.write(data)


def main():
    from courtyard import NAMES
    from towns import TOWNS
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("name",choices=sorted(set(TREE)|set(NAMES)))
    parser.add_argument("--seed",type=int,default=DEFAULT)
    parser.add_argument("--town",choices=TOWNS,default="High court")
    parser.add_argument("--out",type=Path)
    parser.add_argument("--rojo",default="rojo")
    args = parser.parse_args()
    key = args.name
    plan = {"name":key,"steps":{k:TREE[k][1] for k in path(key)}}
    if key in VARIANTS:
        plan.update(seed=args.seed,layout=layout(key,args.seed))
    elif "map" in path(key):
        scope = Scope(args.seed).child("town",args.town)
        plan.update(seed=args.seed,town=args.town,edges={s:grove(scope,s) for s in (-1,1)})
    elif args.seed!=DEFAULT:
        parser.error("This recipe has fixed geometry")
    if args.out:
        if key not in NAMES:
            parser.error("Choose a named courtyard prop for export")
        emit(key,args.seed,args.out,args.rojo)
    plan["check"] = "Inspect the approach and joints in motion. Test contact, cost and removal. Restore the last accepted seed on failure."
    print(json.dumps(plan,indent=2))


if __name__=="__main__":
    main()
