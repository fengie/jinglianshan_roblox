"""Physical support for the reviewed courtyard layouts, independent of kit generation."""
from math import isclose


def check_walk_clearance(workspace):
    """Sweep both lanes (2.6 offset plus 1.5 clearance) from spawn through the gate."""
    from math import isfinite
    for part in workspace.iter("Item"):
        kind = part.get("class")
        if part is workspace or kind in {"Model", "Folder", "PointLight"}:
            continue
        # A new class needs an explicit decision before it can enter the bench.
        if kind not in {"Part", "WedgePart", "CornerWedgePart", "Seat", "MeshPart", "SpawnLocation"}:
            raise ValueError(f"Review walking route class {kind}")
        props = part.find("Properties")
        if props is None:
            raise ValueError(f"Missing walking route properties for {kind}")
        name = props.findtext("*[@name='Name']")
        flags = props.findall("*[@name='CanCollide']")
        if len(flags) != 1 or flags[0].tag != "bool" or flags[0].text not in ("true", "false"):
            raise ValueError(f"Invalid walking route collision flag for {name}")
        if flags[0].text == "false":
            continue
        frame = props.find("*[@name='CFrame']")
        size = props.find("*[@name='size']")
        if frame is None or size is None:
            raise ValueError(f"Missing walking route bounds for {name}")
        half = [float(size.findtext(axis, "nan"))/2 for axis in "XYZ"]
        if not all(isfinite(h) and h > 0 for h in half):
            raise ValueError(f"Invalid walking route size for {name}")
        for i, (axis, lo, hi) in enumerate(zip("XYZ", (-4.1, .001, -37), (4.1, 6, 12))):
            center = float(frame.findtext(axis, "nan"))
            radius = sum(abs(float(frame.findtext(f"R{i}{j}", "nan"))) * h for j, h in enumerate(half))
            if not isfinite(center) or not isfinite(radius):
                raise ValueError(f"Invalid walking route bounds for {name}")
            if center + radius <= lo or center - radius >= hi:
                break
        else:
            raise ValueError(f"Blocked walking route at {name}")


def cell_center(index):
    x = 32 + 40 * (index // 16) + 10 * (index % 4)
    return (-x if index % 16 < 8 else x, 0, 5 if index % 8 < 4 else 19)


def check_terraces(workspace, count):
    if count not in (16, 32, 48, 64):
        raise ValueError("Review courtyard layout")
    for ring in range(count // 16):
        for side in (-1, 1):
            name = ("", "Outer", "Far", "Village")[ring] + f"Terrace{side}"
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


def check_connections(model):
    """Require a path to Core through touching yaw-only boxes after check_cell."""
    boxes = {}
    for part in model.findall("Item"):
        props = part.find("Properties")
        name = props.findtext("string[@name='Name']")
        if name == "Origin":
            continue
        frame = props.find("CoordinateFrame[@name='CFrame']")
        size = props.find("Vector3[@name='size']")
        x, y, z, c, s = (float(frame.findtext(k)) for k in ("X", "Y", "Z", "R00", "R02"))
        w, h, d = (float(size.findtext(k))/2 for k in "XYZ")
        boxes[name] = (x, y, z, h, ((c, -s, w), (s, c, d)))

    def radius(axes, dx, dz):
        return sum(abs(dx*u + dz*v)*extent for u, v, extent in axes)

    def touches(a, b):
        x, y, z, h, axes = a
        u, v, w, k, other = b
        if abs(y-v) > h+k+.0001:
            return False
        # Separating axis test on both sets of horizontal face normals.
        for dx, dz, _ in axes + other:
            distance = abs((x-u)*dx + (z-w)*dz)
            if distance > radius(axes, dx, dz) + radius(other, dx, dz) + .0001:
                return False
        return True

    stack = [boxes.pop("Core")]
    while stack:
        current = stack.pop()
        for key, box in list(boxes.items()):
            if touches(current, box):
                stack.append(boxes.pop(key))
    if boxes:
        model_name = model.findtext("Properties/string[@name='Name']")
        raise ValueError(f"{model_name} detached from Core: {', '.join(sorted(boxes))}")
