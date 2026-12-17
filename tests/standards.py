"""Quality floors and per-piece budgets for the playable gallery XML."""

# Textured Roblox materials shipped by the kit, excluding Plastic, SmoothPlastic,
# Neon and Glass. Emissive and transparent trim cannot meet the surface floor.
SURFACES = {"512", "784", "800", "880", "1088", "1280", "1296", "1312"}
# Maximum visible and hidden geometry (excluding pivot), minimum and maximum solids.
LIMITS = {"Clear": (16,1,1), "Bay": (40,2,12), "Roof": (32,1,8), "Patch": (112,4,4)}
SPECIAL = {"LanternLit": 0, "LanternUnlit": 0, "BridgeEnd": 9, "BridgeSpan": 7, "MountainGate": 4}


def value(item, key):
    return item.findtext(f"Properties/*[@name='{key}']")


def child(parent, key):
    matches = [p for p in parent.findall("Item") if value(p,"Name")==key]
    assert len(matches)==1, (value(parent,"Name"),key)
    return matches[0]


def check(doc):
    scene = doc.find("Item[@class='Workspace']")
    towns(scene)
    for rack, count in (("Exhibits",71),("Kit",29)):
        models = child(scene,rack).findall("Item")
        assert len(models)==count, rack
        for model in models:
            name = value(model,"Name")
            assert model.get("class")=="Model", name
            pivot = child(model,"Origin")
            assert value(pivot,"Transparency")=="1" and value(pivot,"CanCollide")=="false", name
            pieces = [p for p in model.iter("Item") if p is not model and p is not pivot]
            if name in ("LanternLit","LanternUnlit"):
                glow, = [p for p in pieces if p.get("class")=="PointLight"]
                assert value(glow,"Enabled")==("true" if name=="LanternLit" else "false"), name
                assert float(value(glow,"Range"))<=12 and value(glow,"Shadows")=="false", name
                pieces.remove(glow)
            if rack=="Kit":
                kind = child(model,"Kind")
                assert kind.get("class")=="StringValue" and value(kind,"Value") in LIMITS, name
                pieces.remove(kind)
                category = value(kind,"Value")
                budget, least, most = LIMITS[category]
                base = child(model,"Ceiling" if category=="Roof" else "Floor")
                assert value(base,"CanCollide")=="true", name
            else:
                budget = 80
                least = most = SPECIAL.get(name,1)
            assert 1<=len(pieces)<=budget, (name,"parts",len(pieces))
            assert any(value(p,"Material") in SURFACES and float(value(p,"Transparency") or 0)<.5
                       for p in pieces), (name,"missing textured surface")
            solids = 0
            for part in [pivot,*pieces]:
                label = (name,value(part,"Name"))
                assert part.get("class")=="Part" and value(part,"Anchored")=="true", label
                assert value(part,"CanTouch")=="false", label
                collision = value(part,"CanCollide")
                assert collision in ("true","false") and value(part,"CanQuery")==collision, label
                solids += collision=="true"
            assert least<=solids<=most, (name,"solids",solids)


def vector(part,key):
    return tuple(float(part.findtext(f"Properties/*[@name='{key}']/{axis}")) for axis in "XYZ")


def towns(scene):
    root = child(scene,"PeakCourt")
    assert len(list(root.iter("Item"))) <= 1300, "Peak instance budget"
    trades = set()
    for name in ("High court","West peak","East peak","West pass","East pass"):
        district = child(root,name)
        trade = value(child(district,"Trade"),"Value")
        child(child(scene,"Exhibits"),trade)
        trades.add(trade)
        floor = child(district,"Court")
        assert value(floor,"CanCollide")=="true"
        x,y,z = vector(floor,"CFrame")
        w,h,d = vector(floor,"size")
        assert w>=896 and d>=832
        ground = y+h/2
        services = []
        for item in district.findall("Item[@class='Part']"):
            key = value(item,"Name")
            assert value(item,"Anchored")=="true" and value(item,"CanTouch")=="false"
            assert value(item,"Material") not in (None,"256","272"), (name,key)
            if item.find("Item[@class='ProximityPrompt']") is not None:
                prompt = child(item,"Service")
                assert float(value(prompt,"MaxActivationDistance"))>=12
                assert value(prompt,"RequiresLineOfSight")=="false"
                services.append(value(prompt,"ActionText"))
            if value(item,"CanCollide")!="true" or item is floor:
                continue
            # Rotated extents must leave six 48-stud strides plus a 16-stud buffer per end.
            a,b,c = vector(item,"CFrame")
            size = vector(item,"size")
            frame = item.find("Properties/CoordinateFrame")
            rx,ry,rz = [sum(abs(float(frame.findtext(f"R{i}{j}")))*size[j]/2 for j in range(3))
                        for i in range(3)]
            if b+ry>ground+.1 and b-ry<ground+36:
                assert max(abs(a-x)-rx,abs(c-z)-rz)>=160, (name,key,"intrudes")
        assert sorted(services)==["Check time","Next peak","Start crossing"]
    assert len(trades)==5
    decks = [p for p in root.findall("Item[@class='Part']") if value(p,"Name").startswith("Span")
             and vector(p,"size")[2]>1]
    assert len(decks)==6 and all(vector(p,"size")[2]>=74 and value(p,"CanCollide")=="true" for p in decks)
