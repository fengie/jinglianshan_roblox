"""Check construction collision and keep the open gate and bridge lanes clear."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "bench"))
from kit import assemble, gate, model, node, part, span, validate_collision
from kunlun import bay, catalogue
from mounts import samples


def collision(piece, expected):
    props = piece["$properties"]
    assert props["CanCollide"] == props["CanQuery"] == expected
    assert not props["CanTouch"]


def clear_lane(component, half_width, half_depth, height):
    for key, child in component.items():
        if key.startswith("$") or child.get("$className") != "Part":
            continue
        props = child["$properties"]
        if not props["CanCollide"]:
            continue
        x, y, z, *rotation = props["CFrame"]
        rx, ry, rz = [
            sum(abs(rotation[axis * 3 + dimension]) * size / 2
                for dimension, size in enumerate(props["Size"]))
            for axis in range(3)
        ]
        intersects = (
            abs(x) < half_width + rx and abs(z) < half_depth + rz
            and y + ry > .0001 and y - ry < height
        )
        assert not intersects, f"{key} obstructs the walking lane"


def expect_failure(error, message, operation):
    try:
        operation()
    except error as failure:
        assert message in str(failure), str(failure)
    else:
        raise AssertionError(f"Expected {message}")


def check_policy():
    sample = model()
    create = (sample, "Block", (0, .5, 0), (1, 1, 1), "aaaaaa")
    expect_failure(TypeError, "solid", lambda: part(*create))
    sample["Omitted"] = node("Part", Anchored=True)
    expect_failure(ValueError, "/Omitted", lambda: validate_collision(sample))
    del sample["Omitted"]
    part(*create, solid=True)
    part(sample, "Adjacent", (1, .5, 0), (1, 1, 1), "aaaaaa", solid=True)
    part(sample, "Overlay", (0, .5, 0), (1, 1, 1), "bbbbbb", solid=False)
    validate_collision(sample)
    part(sample, "Duplicate", (0, .5, 0), (1, 1, 1), "aaaaaa", solid=True)
    expect_failure(ValueError, "coincides with solid /Block", lambda: validate_collision(sample))


def check_finish():
    from finish import finish, check_playable
    sample = model()
    props = part(sample, "Wall", (0,3,0), (12,6,.5), "ff1800", "Wood", solid=True)["$properties"]
    expect_failure(ValueError, "outside palette", lambda: check_playable(sample))
    finish(sample)
    check_playable(sample)
    props.update(CanQuery=False, CanCollide=False)
    expect_failure(ValueError, "structural collision", lambda: check_playable(sample))
    props.update(CanQuery=True, CanCollide=True, Material="SmoothPlastic")
    expect_failure(ValueError, "missing surface", lambda: check_playable(sample))
    expect_failure(ValueError, "explicit material", lambda: finish(sample))
    props["Material"] = "Wood"
    check_playable(sample)


def check():
    check_finish()
    check_policy()
    sample = model()
    collision(sample["Origin"], False)
    collision(part(sample, "Block", (0, .5, 0), (1, 1, 1), "aaaaaa", solid=True), True)
    for name, layers in samples().items():
        assert all(layer.solid == (name != "Pendant") for layer in layers), name

    assets, _ = assemble()
    for model_name, solid_name, detail_name in (
        ("TeaCounter", "Counter", "Fold0"),
        ("BellFrame", "Post1", "Origin"),
        ("ScreenWall", "Foot1", "Panel1"),
        ("LotusBasin", "Edge1", "Petal0_0"),
        ("LanternLit", "Post", "Stile0"),
        ("RockGarden", "Rock1", "Moss1"),
    ):
        collision(assets[model_name][solid_name], True)
        collision(assets[model_name][detail_name], False)

    tea = catalogue(7319)["Tea0"]
    collision(tea["TeaCounter_Counter"], True)
    collision(tea["TeaCounter_Fold0"], False)

    mountain = gate()
    collision(mountain["Lintel"], True)
    collision(mountain["Pendant1"], False)
    clear_lane(mountain, 2, 3, 7)
    for style in ("Gate", "Portal"):
        gateway = bay(style)
        collision(gateway["Lintel1"], True)
        clear_lane(gateway, 6, 15, 8)
    for endpoint in (False, True):
        bridge = span(endpoint)
        collision(bridge["Deck"], True)
        collision(bridge["Board0"], False)
        collision(bridge["Rail1_1"], True)
        clear_lane(bridge, 3, 6, 8)


if __name__ == "__main__":
    check()
    print("Component collision, decoration opt-outs, and gate and bridge clearance passed.")
