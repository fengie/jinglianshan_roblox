"""Physical support for the two reviewed courtyard layouts, independent of kit generation."""
from math import isclose


def cell_center(index):
    x = 32 + 40 * (index // 16) + 10 * (index % 4)
    return (-x if index % 16 < 8 else x, 0, 5 if index % 8 < 4 else 19)


def check_terraces(workspace, count):
    if count not in (16, 32):
        raise ValueError("Review courtyard layout")
    for ring in range(count // 16):
        for side in (-1, 1):
            name = ("Outer" if ring else "") + f"Terrace{side}"
            parts = [p for p in workspace.findall("Item")
                     if p.findtext("Properties/string[@name='Name']") == name]
            if len(parts) != 1 or parts[0].get("class") != "Part":
                raise ValueError(f"{name} needs one floor part")
            props = parts[0].find("Properties")

            def field(tag, key):
                matches = props.findall(f"*[@name='{key}']")
                if len(matches) != 1 or matches[0].tag != tag:
                    raise ValueError(f"Restore {name}.{key}")
                return matches[0]

            for flag in ("Anchored", "CanCollide", "CanQuery"):
                if field("bool", flag).text != "true":
                    raise ValueError(f"Restore {name}.{flag}")
            # Eight cells per slab. Inner edges meet Court0 at ±27, upper faces at y=0.
            frame = field("CoordinateFrame", "CFrame")
            size = field("Vector3", "size")
            axes = list("XYZ") + [f"R{i}{j}" for i in range(3) for j in range(3)]
            pose = ((47 + 40 * ring) * side, -.6, 12, 1,0,0, 0,1,0, 0,0,1)
            for node, keys, expected in ((frame, axes, pose), (size, "XYZ", (40, 1.2, 32))):
                for key, value in zip(keys, expected):
                    try:
                        coord, = node.findall(key)
                        valid = isclose(float(coord.text or ""), value, abs_tol=1e-5)
                    except ValueError:
                        valid = False
                    if not valid:
                        raise ValueError(f"Restore {name}.{node.get('name')}.{key}")
