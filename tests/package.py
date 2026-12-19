"""Exercise the real release packager without changing the build under test."""
from pathlib import Path
import shutil
import subprocess
import sys
from xml.etree import ElementTree as ET
from tempfile import TemporaryDirectory
from standards import joints

package = Path(__file__).resolve().parents[1] / "bench" / "package.py"


for path in Path("dist").glob("*.rbxmx"):
    item = ET.parse(path).find("Item")
    if item.get("class")=="Model":
        joints(item)

with TemporaryDirectory() as tmp:
    out = Path(tmp) / "dist"
    out.mkdir()
    for pattern in ("*.rbxlx", "*.rbxmx", "SHA256SUMS.txt"):
        for path in Path("dist").glob(pattern):
            shutil.copyfile(path, out / path.name)
    command = [sys.executable, "-B", str(package)]
    subprocess.run(command, cwd=tmp, check=True)
    outputs = [out / "Models.zip", out / "SHA256SUMS.txt"]
    baseline = [path.read_bytes() for path in outputs]
    for filename, before, after in (
        ("AssetBench.rbxlx", b"Build AssetBench ", b"Build CheckBench "),
        ("CheckBench.rbxlx", b"BenchPlayers", b"OtherPlayers"),
        ("CheckBench.rbxlx", b"ServerScriptService", b"ServerStorage"),
        ("WindBell.rbxmx", b'CanQuery">false', b'CanQuery">true'),
        ("HouseFront.rbxmx", b'Anchored">true', b'Anchored">false'),
        ("SilkLoom.rbxmx", b'Anchored">true', b'Anchored">false'),
        ("FishDryer.rbxmx", b'CanQuery">false', b'CanQuery">true'),
        ("ScrollDesk.rbxmx", b'CanTouch">false', b'CanTouch">true'),
        ("LotusBasin.rbxmx", b'CanCollide">true', b'CanCollide">false'),
        ("LanternLit.rbxmx", b'CanCollide">false', b'CanCollide">true'),
        ("Lantern.rbxmx", b'</roblox>', b'<Item class="Part" /></roblox>'),
    ):
        target = out / filename
        original = target.read_bytes()
        changed = original.replace(before, after, 1)
        assert changed != original
        target.write_bytes(changed)
        result = subprocess.run(command, cwd=tmp, capture_output=True, text=True)
        if result.returncode == 0 or filename not in result.stderr:
            raise RuntimeError(f"Expected a specific mismatch for {filename}. {result.stderr}")
        assert baseline == [path.read_bytes() for path in outputs]
        target.write_bytes(original)
        subprocess.run(command, cwd=tmp, check=True)
        assert baseline == [path.read_bytes() for path in outputs]
        print(f"Rejected {filename} drift and recovered identical release files.")

    # A shared generator can break both workspaces identically.
    benches = [out / name for name in ("AssetBench.rbxlx", "CheckBench.rbxlx")]
    pristine = {p: p.read_bytes() for p in benches}
    # Both workspaces can agree on a bad placement. Exercise each supported shape.
    from copy import deepcopy
    for kind in ("Seat", "WedgePart", "CornerWedgePart", "MeshPart", "SpawnLocation"):
        for path in benches:
            doc = ET.parse(path)
            scene = doc.find("Item[@class='Workspace']")
            slab, = [p for p in scene.findall("Item")
                     if p.findtext("Properties/string[@name='Name']") == "OuterTerrace1"]
            obstacle = deepcopy(slab)
            obstacle.set("class", kind)
            obstacle.set("referent", "RouteTest")
            props = obstacle.find("Properties")
            props.find("*[@name='Name']").text = "RouteTest"
            for axis, center in zip("XYZ", (2.6, 2, -10)):
                props.find("*[@name='CFrame']/" + axis).text = str(center)
                props.find("*[@name='size']/" + axis).text = "2"
            scene.append(obstacle)
            doc.write(path, encoding="utf-8")
        result = subprocess.run(command, cwd=tmp, capture_output=True, text=True)
        if not result.returncode or "Blocked walking route at RouteTest" not in result.stderr:
            raise RuntimeError(f"Expected {kind} obstruction to fail. {result.stderr}")
        assert baseline == [path.read_bytes() for path in outputs]
        for path, data in pristine.items():
            path.write_bytes(data)
        print(f"Rejected paired {kind} obstruction.")
    subprocess.run(command, cwd=tmp, check=True)
    assert baseline == [path.read_bytes() for path in outputs]
    for floor in ("OuterTerrace1", "VillageTerrace-1", "VillageTerrace1"):
        for path in benches:
            doc = ET.parse(path)
            scene = doc.find("Item[@class='Workspace']")
            slab, = [p for p in scene.findall("Item")
                     if p.findtext("Properties/string[@name='Name']") == floor]
            slab.find("Properties/bool[@name='CanCollide']").text = "false"
            doc.write(path, encoding="utf-8")
        result = subprocess.run(command, cwd=tmp, capture_output=True, text=True)
        if not result.returncode or f"{floor}.CanCollide" not in result.stderr:
            raise RuntimeError(f"Expected paired floor damage to fail. {result.stderr}")
        assert baseline == [path.read_bytes() for path in outputs]
        for path, data in pristine.items():
            path.write_bytes(data)
        subprocess.run(command, cwd=tmp, check=True)
        assert baseline == [path.read_bytes() for path in outputs]
        print(f"Rejected paired {floor} damage and recovered identical release files.")
