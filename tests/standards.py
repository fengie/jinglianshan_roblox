"""Quality floors and per-piece budgets for the playable gallery XML."""

# Textured Roblox materials shipped by the kit, excluding Plastic, SmoothPlastic,
# Neon and Glass. Emissive and transparent trim cannot meet the surface floor.
SURFACES = {"512", "784", "800", "880", "1088", "1280", "1296", "1312"}
# Per-piece geometry and structural budgets. Exact role parity checked separately.
LIMITS = {"Clear": (16,1,1), "Bay": (40,17,20), "Roof": (32,3,26), "Patch": (112,4,25)}
SPECIAL = {"LanternLit": 10, "LanternUnlit": 10, "BridgeEnd": 9, "BridgeSpan": 7,
           "SwallowGate": 5, "ReedScreen": 7, "MountainGate": 19, "Maple": 1, "Pine": 1}


def value(item, key):
    return item.findtext(f"Properties/*[@name='{key}']")


def child(parent, key):
    matches = [p for p in parent.findall("Item") if value(p,"Name")==key]
    assert len(matches)==1, (value(parent,"Name"),key)
    return matches[0]


def mounted_parts(scene):
    """Measure installed contacts independently of the building recipes."""
    from collections import defaultdict

    def boxes(folder):
        result = defaultdict(list)
        for item in folder.findall("Item[@class='Part']"):
            props = item.find("Properties")
            tag = value(item,"Name").rstrip("0123456789")
            if tag not in {"Apron","Side","Front","Rear","Curb","Lamp","Gallery","Pillar","Plaza","Court","Capital","Bracket",
                           "Eave","Column","Dais","Lintel","Fringe","Chain","Cap","Silk","Arm","Valance"}:
                continue
            x,y,z,w,h,d = [float(props.findtext(key+"/"+a))
                           for key in ("CoordinateFrame","Vector3") for a in "XYZ"]
            result[tag].append((x,z,y-h/2,y+h/2,w,d,props))
        return result

    def close(a,b):
        return abs(a-b)<.001

    def runs(parts,n,count):
        groups = defaultdict(list)
        for p in parts:
            groups[p[:2]].append(p)
        assert len(groups)==count, (count,len(groups))
        for key,group in groups.items():
            group.sort(key=lambda p:p[2])
            assert len(group)==n, key
            for before,after in zip(group,group[1:]):
                assert close(before[3],after[2]), ("gap or overlap",key)
            yield group

    def seat(p,bases,overhead=False):
        x,z = p[:2]
        assert any(abs(x-b[0])+p[4]/2<=b[4]/2+.001 and abs(z-b[1])+p[5]/2<=b[5]/2+.001
                   and close(p[3 if overhead else 2],b[2 if overhead else 3]) for b in bases), ("mount",x,z)

    lake = child(scene,"MirrorLake")
    ground = boxes(child(lake,"Ground"))
    for foot,light,cap in runs(ground["Lamp"],3,6):
        seat(foot,ground["Curb"])
        assert foot[4]<light[4]<cap[4] and foot[5]<light[5]<cap[5]
    for group in runs(ground["Pillar"],4,12):
        seat(group[0],ground["Plaza"])
        seat(group[-1],ground["Gallery"],True)
    sky = boxes(child(lake,"Horizon"))
    assert all(p[-1].findtext("bool[@name='CanCollide']")=="true" for p in sky["Pillar"])
    bases = {cap[:2] for cap in sky["Capital"]}
    posts = [p for p in sky["Pillar"] if p[:2] in bases]
    for shaft,cap in runs(posts+sky["Capital"],2,30):
        seat(shaft,sky["Court"])
        seat(cap,sky["Eave"],True)
    peak = child(scene,"PeakCourt")
    courts = []
    for folder in peak.findall("Item[@class='Folder']"):
        parts = boxes(folder)
        if not parts["Court"]:
            continue
        courts.extend(parts["Court"])
        for shaft,cap in runs(parts["Pillar"]+parts["Bracket"],2,12):
            seat(shaft,parts["Court"])
            seat(cap,parts["Eave"],True)
    assert len(courts)==5
    aprons = boxes(peak)["Apron"]
    assert len(aprons)==8
    decks = [p for p in peak.findall("Item[@class='Part']") if value(p,"Name").startswith("Span")
             and float(p.findtext("Properties/Vector3/Z"))>4]
    ends = []
    for deck in decks:
        props = deck.find("Properties")
        cf = props.find("CoordinateFrame")
        if abs(float(cf.findtext("R20")))<.1:
            continue
        for side in (-1,1):
            half = float(props.findtext("Vector3/X"))/2-1
            point = tuple(float(cf.findtext(a))+side*half*float(cf.findtext(f"R{i}0"))
                          for i,a in enumerate("XYZ"))
            ends.append((point,cf))
    assert len(ends)==8
    for x,z,_,top,length,width,props in aprons:
        cf = props.find("CoordinateFrame")
        u,v = (float(cf.findtext(k)) for k in ("R00","R20"))
        assert length>=84 and width>=74 and abs(v)*length > abs(u)*width
        court, = [c for c in courts if close(c[3],top+.06)
                  and abs(c[0]-x)+(abs(u)*length+abs(v)*width)/2<=c[4]/2
                  and close(abs(c[1]-z),c[5]/2)]
        side = 1 if z>court[1] else -1
        end, = [(p,d) for p,d in ends if abs(p[0]-x-side*u*length/2)<.01
                and abs(p[2]-z-side*v*length/2)<.01 and close(p[1]+1,top)]
        assert close(float(end[1].findtext("R02")),-v) and close(float(end[1].findtext("R22")),u)
        ends.remove(end)
    assert not ends
    river = child(scene,"RiverCourt")
    hall = boxes(child(river,"Hall"))
    rear, = hall["Rear"]
    assert len(hall["Side"])==len(hall["Front"])==2
    for wall in hall["Side"]:
        front, = [f for f in hall["Front"] if abs(f[0]-wall[0])<(f[4]+wall[4])/2]
        assert close(wall[1]-wall[5]/2,rear[1]+rear[5]/2), ("rear seam",wall[:2])
        assert close(wall[1]+wall[5]/2,front[1]-front[5]/2), ("front seam",wall[:2])
    for group in runs(hall["Column"]+hall["Bracket"],5,12):
        seat(group[0],hall["Dais"])
        seat(group[-1],hall["Lintel"],True)
    for label,count in [("Hall",14),("Square",2),("EastBank",6),("WestBank",6),("NearEast",6),("NearWest",6)]:
        parts = boxes(child(river,label))
        locations = {p[:2] for p in parts["Chain"]}
        pendants = [p for tag in ("Chain","Fringe","Silk","Cap") for p in parts[tag] if p[:2] in locations]
        for group in runs(pendants,5,count):
            chain = group[-1]
            if label in ("Hall","Square"):
                seat(chain,parts["Lintel"]+parts["Arm"],True)
            else:
                # Intersect the suspension line with the underside of the pitched awning.
                roof, = [b for b in parts["Valance"] if abs(b[0]-chain[0])<b[4]/2]
                c,s = (float(roof[-1].findtext("CoordinateFrame/"+k)) for k in ("R11","R21"))
                dy = (-(roof[3]-roof[2])/2-s*(chain[1]-roof[1]))/c
                assert abs((chain[1]-roof[1]+s*(roof[3]-roof[2])/2)/c)<roof[5]/2
                assert close(chain[3],(roof[2]+roof[3])/2+dy)


def check(doc):
    scene = doc.find("Item[@class='Workspace']")
    towns(scene)
    shops(scene)
    from studio_cells import authored_colliders
    from kunlun import catalogue
    from finish import check_body, role, AIR
    kit = catalogue(7319)
    totals = {"Kit":0, "Workspace":0}
    for p in scene.iter("Item"):
        if p.get("class") not in {"Part","Seat","MeshPart","WedgePart","CornerWedgePart"}:
            continue
        label = value(p,"Name")
        solid = value(p,"CanCollide")
        assert solid in ("true","false") and solid == (value(p,"CanQuery") or "true"), label
        totals["Workspace"] += solid == "true"
        check_body(label,vector(p,"size"),solid=="true",label)
        if value(p,"Transparency")=="1" or role(label) in AIR:
            continue
        material = value(p,"Material")
        assert material not in (None,"256","272"), (label,"missing surface")
        if material != "288":
            color = int(value(p,"Color3uint8")).to_bytes(4,"big")[1:]
            assert max(color)<=232 and max(color)-min(color)<=72, (label,"outside palette")
    assert totals["Workspace"] <= 3000, totals
    courtyard = authored_colliders()
    for rack, count in (("Exhibits",73),("Kit",29)):
        models = child(scene,rack).findall("Item")
        assert len(models)==count, rack
        for model in models:
            name = value(model,"Name")
            assert model.get("class")=="Model", name
            joints(model)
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
                least = most = SPECIAL[name] if name in SPECIAL else sum(courtyard[name].values())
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
                if rack=="Kit":
                    assert (collision=="true") == kit[name][label[1]]["$properties"]["CanCollide"], label
                    totals["Kit"] += collision=="true"
                if rack=="Exhibits" and name in courtyard:
                    assert (collision=="true") == courtyard[name][label[1]], label
                solids += collision=="true"
            assert least<=solids<=most, (name,"solids",solids)
    assert totals["Kit"] <= 350, totals


def vector(part,key):
    return tuple(float(part.findtext(f"Properties/*[@name='{key}']/{axis}")) for axis in "XYZ")


def joints(model):
    """Box seams after serialization, including quarter-turned patch copies."""
    from itertools import combinations
    name = value(model,"Name")
    boxes = {}
    kind = next((value(p,"Value") for p in model.findall("Item[@class='StringValue']")
                 if value(p,"Name")=="Kind"),None)
    origin = vector(child(model,"Origin"),"CFrame")
    for p in model.findall("Item[@class='Part']"):
        key = value(p,"Name")
        if key=="Origin":
            continue
        frame = p.find("Properties/CoordinateFrame")
        axes = [abs(float(frame.findtext(f"R{i}{j}"))) for i in range(3) for j in range(3)]
        if any(.0001<x<.9999 for x in axes):
            continue  # A rotated box's outer bounds are not its faces.
        size = vector(p,"size")
        bounds = []
        for i,x in enumerate(vector(p,"CFrame")):
            half = sum(axes[i*3+j]*size[j] for j in range(3))/2
            bounds.append((x-half,x+half))
        boxes[key] = bounds,(value(p,"Color3uint8"),value(p,"Material"))
    eps = .001
    for (a,(left,finish)),(b,(right,other)) in combinations(boxes.items(),2):
        if finish==other and kind not in ("Bay","Roof","Clear"):
            continue
        if any(min(i[1],j[1])-max(i[0],j[0])<=eps for i,j in zip(left,right)):
            continue  # Butt joints and edge contact have no shared volume.
        for axis,(i,j) in enumerate(zip(left,right)):
            for side in (0,1):
                if axis==1 and side==0 and abs(i[0]-origin[1])<=eps:
                    continue  # Underside seated on the floor.
                assert abs(i[side]-j[side])>eps,(name,a,b,"coplanar","XYZ"[axis],side)
    if kind=="Bay":
        def join(a,b):
            for i,j in zip(boxes[a][0],boxes[b][0]):
                assert min(i[1],j[1])+eps>=max(i[0],j[0]),(name,a,b,"gap")
        for i in (-1,1):
            for j in (-1,1):
                suffix = f"{i}_{j}"
                post = "Post"+suffix
                join("Floor","Foot"+suffix)
                for key in ("Foot","Band","Bracket"):
                    join(post,key+suffix)
                join(post,"Lintel"+str(j))
                join("Rail"+str(i),"Lintel"+str(j))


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
        seats = district.findall("Item[@class='Seat']")
        assert len(seats)==6
        for side in (-1,1):
            for offset in (187,280,373):
                a = x+side*offset
                aisle(district,a,z+266,z+320,ground,8)
                seat, = [s for s in seats if vector(s,"CFrame")== (a+18,ground+1,z+314)]
                assert all(value(seat,k)=="true" for k in ("CanTouch","Anchored","CanCollide"))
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

def aisle(room,x,z0,z1,ground,half_width):
    # Sweep a standing avatar and side clearance from outside to the room.
    for item in room.findall("Item"):
        if value(item,"CanCollide")!="true":
            continue
        a,b,c = vector(item,"CFrame")
        size = vector(item,"size")
        frame = item.find("Properties/CoordinateFrame")
        rx,ry,rz = [sum(abs(float(frame.findtext(f"R{i}{j}")))*size[j]/2 for j in range(3))
                    for i in range(3)]
        if b+ry<=ground+.1 or b-ry>=ground+8 or abs(a-x)>=half_width+rx:
            continue
        assert c+rz<=min(z0,z1) or c-rz>=max(z0,z1), (value(room,"Name"),value(item,"Name"),x)


def shops(scene):
    river = child(scene,"RiverCourt")
    for bank,side in (("EastBank",1),("WestBank",-1),("NearEast",1),("NearWest",-1)):
        row = child(river,bank)
        z,start = (184,158) if bank.startswith("Near") else (32,58)
        hatches = [i for i in row.findall("Item") if value(i,"Name").startswith("ServingHatch")]
        assert len(hatches)==3
        for offset in (67,106,145):
            x = -640+side*offset
            aisle(row,x-3,start,z,0,4)
            hatch, = [h for h in hatches if vector(h,"CFrame")== (x+8,7.5,z)]
            assert value(child(hatch,"Service"),"ActionText")=="Raise shutter"
            assert value(hatch,"CanCollide")=="false"
