"""Validate Studio exports before adding them to the release manifest."""
from hashlib import sha256
from pathlib import Path
from xml.etree import ElementTree as ET
import ast
import re

from place_origin import verify_origin
from kit import standalone_tree
from courtyard import NAMES
from studio_cells import check_cell
from studio_terraces import check_connections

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


PLACE = "Jinglianshan.rbxlx"


def single_target(folder):
    for path in folder.rglob("*"):
        if path.name.lower().endswith((".rbxl", ".rbxlx", ".project.json")) and path not in (
                folder / PLACE, folder / "gallery.project.json"):
            raise ValueError(f"Unexpected build target {path}. Preserve it outside dist.")


def source_policy(root):
    # Restrict the checked-in producers, including tests. Model export stays model-only.
    calls = []
    for path in root.rglob("*.py"):
        if any(d in path.relative_to(root).parts for d in ("dist", ".venv", "node_modules")):
            continue
        for node in ast.walk(ast.parse(path.read_text(encoding="utf8"))):
            if isinstance(node, (ast.List, ast.Tuple)) and len(node.elts)>1 and getattr(node.elts[1],"value",None)=="build":
                calls.append(path.relative_to(root).as_posix())
            if isinstance(node,ast.Constant) and isinstance(node.value,str) and re.search(r"(?i)rojo(?:[.]exe)?\s+build",node.value):
                raise ValueError(f"Unexpected direct place command in {path}")
    if sorted(calls)!=["bench/design.py","build.py"]:
        raise ValueError(f"Review Rojo producers {calls}")
    for path in (root/".github/workflows").glob("*.y*ml"):
        content=path.read_text(encoding="utf8")
        if re.search(r"(?i)rojo(?:[.]exe)?[\"']?\s+build",content) or any(
                name != PLACE for name in re.findall(r"(?i)[\w.-]+[.]rbxlx?\b",content)):
            raise ValueError(f"Unexpected place producer in {path}")


def check(folder):
    single_target(folder)
    place = folder/PLACE
    manifest = sha256(place.read_bytes()).hexdigest()+"  "+PLACE+"\n"
    if (folder/"SHA256SUMS.txt").read_bytes()!=manifest.encode():
        raise ValueError("Expected only the verified gallery digest")
    doc=ET.parse(place)
    verify_origin(doc,"Jinglianshan")
    exhibits=child(doc.find("Item[@class='Workspace']"),"Exhibits")
    for key in names:
        item=child(exhibits,key)
        model(item)
        copy=standalone_tree(item,child(item,"Origin")).find("Item")
        if scripts(copy) or model(copy)!=(0,0,0):
            raise ValueError(key)
        if key in NAMES:
            check_cell(copy,(0,0,0))
            check_connections(copy)


if __name__=="__main__":
    source_policy(Path("."))
    check(out)
    print("One gallery, verified digest and reusable exhibit pivots")
