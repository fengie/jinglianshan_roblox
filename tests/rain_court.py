"""Check the actual export, including the projections of rotated roof timbers."""


def bounds(part):
    cf = part.find("Properties/CoordinateFrame")
    size = part.find("Properties/Vector3[@name='size']")
    for row, axis in enumerate("XYZ"):
        center = float(cf.findtext(axis))
        radius = sum(abs(float(cf.findtext(f"R{row}{i}"))) * float(size.findtext(a))
                     for i, a in enumerate("XYZ")) / 2
        yield center - radius, center + radius


def check(doc):
    # Detect a lost XML link even when both a missing ID and its Ref read as None.
    ids = [i.get("referent") for i in doc.iter("Item") if i.get("referent")]
    assert len(set(ids)) == len(ids)
    assert all(r.text in ids or r.text == "null" for r in doc.iter("Ref"))
    models = {p.findtext("Properties/string[@name='Name']"): p
              for p in doc.iter("Item") if p.get("class") == "Model"}
    previous = None
    for name in ("SwallowGate", "ReedScreen"):
        parts = {p.findtext("Properties/string[@name='Name']"): p
                 for p in models[name].findall("Item[@class='Part']")}
        origin = parts.pop("Origin")
        center = float(origin.findtext("Properties/CoordinateFrame/X"))
        edges, floor, solids = [], [], set()
        for key, p in parts.items():
            x, y, z = bounds(p)
            edges.extend(x)
            floor.append(y[0])
            if p.findtext("Properties/bool[@name='CanCollide']") == "true":
                solids.add(key)
                if x[0] < center+3 and x[1] > center-3 and y[0] < 7 and y[1] > 0:
                    assert name == "ReedScreen" and key in {"Sill", "Silk"}
        required = {"EastShaft", "WestShaft", "Lintel", "EastDeck", "WestDeck"}
        if name == "ReedScreen":
            required.update({"Sill", "Silk"})
        assert solids == required
        assert abs(min(floor)) < .0001
        assert abs(min(edges)-center+12) < .0001 and abs(max(edges)-center-12) < .0001
        west = list(bounds(parts["WestJoint"]))
        if previous:
            assert abs(previous[0][1] - west[0][0]) < .0001 and previous[1:] == west[1:]
        previous = list(bounds(parts["EastJoint"]))
