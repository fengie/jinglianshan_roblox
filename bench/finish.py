"""Compile the shared surface palette once, before Rojo. No player-side recoloring."""
import re

# Only legacy untyped surfaces need inference. Explicit materials take precedence.
FINISH = {
    "Rock": "Cliff Crag Needle Skirt Spur Crown",
    "Slate": "Tile Sweep WallCap Eave Wing Slope Gallery Ridge Awning Attic",
    "Marble": "Altar Column Court Curb Coping Landing Capital Planter Foot",
    "Limestone": "Dais Ascent Baluster Parapet StairPost Newel Arch Pier Carving Tread Span Deck Rail Guard",
    "Fabric": "Robe SilkScreen Paper Screen Silk Carpet Runner Shutter Tassel Fringe Cord",
    "Metal": "Edge Fillet Collar Chain Cap Inlay Frieze Glaze GoldBand Seal Sun Joint Lip Finial Crest",
    "Brick": "Plaster",
    "WoodPlanks": "Loft InnerHall Clerestory Rear Front Side WingWall Shop Hall Door UpperBay",
    "Wood": "Corbel Beam Pillar Arm Bar Bracket Crossbar Fascia Lattice Lintel Mullion Timber Trunk Throne Beacon",
    "Grass": "Fruit Pear Gourd",
}
MATERIAL = {role: mat for mat, roles in FINISH.items() for role in roles.split()}
AIR = {"Vapor","Cloud","Cumulus","Pine","Cascade","Falls"}
# Contact on distant rock and small details does not buy another shadow.
NO_SHADOW = set(("Mullion Crest Crag Needle Brocade Lantern ScreenFrame Frieze Beacon Cap "
                 "Buttress Cliff Bracket Lamp Mountain Tablet Lip Finial Plinth Root").split())
# Backed details, moving hatches, soft foliage, and atmospheric effects only.
DETAIL = set(("River Canopy Crown Leaves Leaf Bough Reed Chain Falls Cascade Orbit Halo Star Sun "
              "Crossbar Lattice Paper Screen Bar Glaze Frieze Silk Seal ServingHatch Light "
              "GoldBand Coping Tread Plaque Inset Lip Band Slat Rung Glass Sash Fold").split())


def role(name):
    # Scattered copies use Asset_PartN, indexed within each patch.
    _, _, suffix = name.partition("_")
    return re.sub(r"[0-9._-]+$", "", suffix if suffix[:1].isalpha() else name)


def wash(rgb):
    # Preserve hue and tonal hierarchy. Limit channel spread and hot highlights.
    lo, hi = min(rgb), max(rgb)
    mid = .25*rgb[0]+.65*rgb[1]+.10*rgb[2]
    strength = min(.77, .31 / max(hi-lo, .001))
    return [round(255*(.028+.87*(mid+(v-mid)*strength)))/255 for v in rgb]


def finish(group):
    for name, piece in group.items():
        if name.startswith("$"):
            continue
        if piece.get("$className") in ("Part","Seat","MeshPart","WedgePart","CornerWedgePart"):
            p = piece["$properties"]
            key = role(name)
            if p.get("CastShadow") and (key in NO_SHADOW or
                    (key=="Pillar" and p["Size"][0]!=p["Size"][2]) or
                    (key=="Gallery" and p["Material"]=="Fabric") or
                    (key=="Court" and p["Material"]=="SmoothPlastic") or
                    (key=="Foot" and p["Material"]=="SmoothPlastic")):
                p["CastShadow"] = False
            if p.get("Transparency",0) < 1 and key not in AIR:
                if p.get("Material") in (None,"Plastic","SmoothPlastic"):
                    if key not in MATERIAL:
                        raise ValueError(f"{name} needs an explicit material")
                    p["Material"] = MATERIAL[key]
                if p["Material"] != "Neon":
                    p["Color"] = wash(p["Color"])
        finish(piece)


def check_body(name, size, solid, path):
    """Reject unreviewed player-scale ghosts, even with both flags disabled."""
    key = role(name)
    required = {"Core","Floor","Ceiling","Post","Pillar","Stake","Corner","Pier","Frame",
                "Cliff","Needle","Crag","Buttress","Root","Deck","Trunk","Spire","Wing",
                "Wall","Rail","Arch","Newel","Baluster","Eave","Awning","Shop","Shutter"}
    if not solid and (key in required or (min(size)>=.3 and max(size)>=3 and key not in DETAIL)):
        raise ValueError(f"{path} requires structural collision or reviewed detail")

def check_playable(group, path=""):
    for name, piece in group.items():
        if name.startswith("$"):
            continue
        location = f"{path}/{name}"
        if piece.get("$className") in ("Part","Seat","MeshPart","WedgePart","CornerWedgePart"):
            p = piece["$properties"]
            check_body(name,p["Size"],p["CanCollide"],location)
            if p.get("Transparency",0)<1 and role(name) not in AIR:
                if p.get("Material") in (None,"Plastic","SmoothPlastic"):
                    raise ValueError(f"{location} missing surface")
                rgb = p["Color"]
                if p["Material"]!="Neon" and (max(rgb)>.91 or max(rgb)-min(rgb)>.28):
                    raise ValueError(f"{location} outside palette")
        check_playable(piece,location)
