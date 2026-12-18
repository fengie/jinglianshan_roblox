"""Validate Studio exports before adding them to the release manifest."""
from hashlib import sha256
from pathlib import Path
from xml.etree import ElementTree as ET
from zipfile import ZipFile, ZipInfo

from place_origin import verify_origin
from kit import standalone_tree
from courtyard import NAMES
from studio_cells import check_cell
from studio_terraces import check_terraces, cell_center, check_connections, check_walk_clearance

out = Path("dist")
here = Path(__file__).resolve().parent
names = "BridgeSpan BridgeEnd LanternLit LanternUnlit MountainGate Maple Pine".split() + NAMES


def name(item):
    return item.findtext("Properties/string[@name='Name']")


def child(parent, key):
    result, = [p for p in parent.findall("Item") if name(p) == key]
    return result


def vector(part, field="CFrame"):
    prop = part.find(f"Properties/*[@name='{field}']")
    return tuple(float(prop.findtext(axis)) for axis in "XYZ")


def scripts(root):
    return [(i.get("class"), name(i), i.findtext("Properties/*[@name='Source']"))
            for i in root.iter("Item") if i.get("class").endswith("Script")]


def model(item):
    assert item.get("class") == "Model"
    origin = child(item, "Origin")
    assert item.findtext("Properties/Ref[@name='PrimaryPart']") == origin.attrib["referent"]
    for part in item.iter("Item"):
        if part.get("class") == "Part":
            if part.findtext("Properties/bool[@name='Anchored']") != "true":
                raise ValueError(f"Anchor {name(item)} / {name(part)}")
    if name(item).startswith("Bridge"):
        deck = child(item, "Deck")
        assert vector(deck, "size") == (10, .8, 12)
        assert deck.findtext("Properties/bool[@name='CanCollide']") == "true"
    return vector(origin)


module = ("ModuleScript", "Lantern", (here/"Lantern.luau").read_text(encoding="utf8"))
check = ("LocalScript", "Check", (here/"Check.client.luau").read_text(encoding="utf8"))
assert scripts(ET.parse(out/"Lantern.rbxmx")) == [module]
for key in names:
    filename = key + ".rbxmx"
    try:
        root = ET.parse(out/filename).getroot()
        item, = root.findall("Item")
        if name(item) != key or scripts(root) or model(item) != (0, 0, 0):
            raise ValueError("check name, scripts and pivot")
    except (AssertionError, ET.ParseError, ValueError, KeyError, AttributeError, TypeError) as error:
        raise SystemExit(f"{filename} failed inspection. {error}. Rebuild with bench/kit.py.") from error

static = ET.parse(out/"AssetBench.rbxlx")
lab = ET.parse(out/"CheckBench.rbxlx")
peers = ("Script", "Peers", (here/"Peers.server.luau").read_text(encoding="utf8"))
verify_origin(static, "AssetBench")
verify_origin(lab, "CheckBench")
verify_origin(ET.parse(out/"Jinglianshan.rbxlx"), "Jinglianshan")
assert not scripts(static), "AssetBench.rbxlx contains scripts"
if scripts(lab) != [module, check, peers] or len(lab.findall("Item[@class='ServerScriptService']/Item[@class='Script']")) != 1:
    raise SystemExit("CheckBench.rbxlx script mismatch. Rebuild with bench/kit.py.")
assert all(s[2] not in (module[2], check[2], peers[2]) for s in scripts(ET.parse(out/"Jinglianshan.rbxlx")))
workspace = "Item[@class='Workspace']"
scene = static.find(workspace)
if ET.tostring(scene) != ET.tostring(lab.find(workspace)):
    raise SystemExit("AssetBench.rbxlx and CheckBench.rbxlx disagree. Rebuild with bench/kit.py.")
try:
    check_terraces(scene, len(NAMES))
    check_walk_clearance(scene)
except ValueError as error:
    raise SystemExit(f"AssetBench.rbxlx and CheckBench.rbxlx. {error}. Rebuild with bench/kit.py.") from error
expected = {}
for key in names:
    placed = child(scene, key)
    model(placed)
    if key in NAMES:
        check_cell(placed, cell_center(NAMES.index(key)))
        try:
            exported = ET.parse(out/(key+".rbxmx")).find("Item")
            check_cell(exported, (0,0,0))
            check_connections(exported)
        except ValueError as error:
            raise SystemExit(f"{key}.rbxmx failed inspection. {error}. Rebuild with bench/kit.py.") from error
    expected[key+".rbxmx"] = standalone_tree(placed, child(placed, "Origin"))
expected["Lantern.rbxmx"] = standalone_tree(lab.find(".//Item[@class='ModuleScript']"))
exports = {file: (out/file).read_bytes() for file in expected}
for file, tree in expected.items():
    if exports[file].replace(b"\r\n", b"\n") != ET.tostring(tree.getroot(), encoding="utf-8"):
        raise SystemExit(f"{file} differs from the bench. Rebuild with bench/kit.py before packaging.")
for key, z in (("BridgeSpan", -6), ("BridgeEnd", -18)):
    assert vector(child(child(scene, key), "Deck")) == (0, -.4, z)

with ZipFile(out/"Models.zip", "w") as archive:
    for file, data in exports.items():
        archive.writestr(ZipInfo(file), data)
with ZipFile(out/"Models.zip") as archive:
    assert archive.namelist() == list(exports)
    assert all(archive.read(file) == data for file, data in exports.items())
paths = ["Jinglianshan.rbxlx", "AssetBench.rbxlx", "CheckBench.rbxlx", "Models.zip"]
lines = [sha256((out/file).read_bytes()).hexdigest()+"  "+file for file in paths]
manifest = out/"SHA256SUMS.txt"
assert manifest.read_text().splitlines()[0] == lines[0]
manifest.write_text("\n".join(lines)+"\n", encoding="ascii", newline="\n")
print(f"Verified {len(names)} models, optional module, playtest isolation and bridge joints.")
