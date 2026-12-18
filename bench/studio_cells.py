"""Validate directly placed, yaw-only props on a Studio assembly bench."""
from functools import lru_cache
from math import hypot, isfinite


@lru_cache(maxsize=1)
def authored_colliders():
    from courtyard import collection
    from kit import model, part

    return {
        name: {key: obj["$properties"]["CanCollide"]
               for key, obj in recipe.items() if not key.startswith("$")}
        for name, recipe in collection(model, part).items()
    }


def check_cell(model, center, radius=4, ceiling=12):
    name = model.findtext("Properties/string[@name='Name']")

    def expect(ok, reason):
        if not ok:
            raise ValueError(f"{name}: {reason}")

    expected = authored_colliders().get(name)
    expect(expected is not None, "unknown courtyard prop")
    seen = set()
    for part in model.findall("Item"):
        props = part.find("Properties")
        expect(props is not None and part.get("class") == "Part" and part.find("Item") is None,
               "use plain parts only")
        key = props.findtext("string[@name='Name']")
        expect(key and key not in seen, "missing or duplicate part")
        seen.add(key)
        expect(key in expected, f"unknown part {key}")
        expect(props.findtext("bool[@name='Anchored']") == "true", f"anchor {key}")
        for flag in ("CanCollide", "CanQuery", "CanTouch"):
            value = "true" if expected[key] and flag != "CanTouch" else "false"
            expect(props.findtext(f"bool[@name='{flag}']") == value, f"restore {key}.{flag}")

        def numbers(field, axes):
            result = [float(props.findtext(f"*[@name='{field}']/{axis}", "nan")) for axis in axes]
            expect(all(map(isfinite, result)), f"invalid {key} {field}")
            return result

        x, y, z = numbers("CFrame", "XYZ")
        w, h, d = numbers("size", "XYZ")
        expect(min(w, h, d) > 0, f"invalid {key} size")
        matrix = numbers("CFrame", [f"R{i}{j}" for i in range(3) for j in range(3)])
        c, _, s = matrix[:3]
        expect(abs(hypot(c, s)-1) < 1e-5 and
               all(abs(a-b) < 1e-5 for a,b in zip(matrix, (c,0,s,0,1,0,-s,0,c))),
               f"invalid yaw for {key}")
        if key == "Origin":
            expect((x,y,z) == center and c == 1 and s == 0 and
                   props.findtext("float[@name='Transparency']") == "1", "restore floor pivot")
            continue
        dx = abs(x-center[0]) + (abs(c)*w + abs(s)*d)/2
        dz = abs(z-center[2]) + (abs(s)*w + abs(c)*d)/2
        bottom = y-center[1]-h/2
        expect(max(dx,dz) <= radius+.0001 and bottom >= -.0001 and bottom+h <= ceiling+.0001,
               f"{key} outside cell")
        if key == "Core":
            expect(abs(bottom) <= .0001, "floating collider")
    expect(seen == expected.keys(), "missing authored parts")
