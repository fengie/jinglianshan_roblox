"""Check a built place directly. No Studio or gameplay claim."""
from pathlib import Path
import json
import hashlib
import math
import xml.etree.ElementTree as ET

def check(ok, reason):
    if not ok:
        raise SystemExit("ERROR " + reason)

contract = Path('contracts/playtest-v1.json').read_bytes()
pin = json.loads(Path('.heaven/domain.json').read_text(encoding='utf8'))
check(hashlib.sha256(contract).hexdigest()==pin['sha256'], "Contract drift")
check(pin['contract']=="playtest-receipt/v1","Review inherited receipt version")
place = Path("dist/Jinglianshan.rbxlx")
root = ET.parse(place).getroot()
# The editor migrates a missing legacy token on open, even before Play.
lights = root.findall("./Item[@class='Lighting']/Properties")
check(len(lights) == 1 and lights[0].findtext("token[@name='Technology']") == "1"
      and lights[0].findtext("token[@name='LightingStyle']") == "1",
      "Expected Voxel compatibility and Soft lighting on first open")
items = {item.findtext("Properties/string[@name='Name']"): item for item in root.iter("Item")}
for key, kind, suffix in (("Cultivation","Script",".server"),("Disciple","LocalScript",".client"),("Dao","ModuleScript",""),("Wayfinder","LocalScript",".client"),("Pilgrimage","Script",".server"),("Trial","ModuleScript","")):
    check(items[key].get("class")==kind and items[key].findtext("Properties/*[@name='Source']").strip()
          == Path("src/"+key+suffix+".luau").read_text(encoding='utf8').strip(), "Wrong packaged script " + key)
check(sum(i.get('class') in ('Script','LocalScript','ModuleScript') for i in root.iter('Item')) == 6,
      "Unexpected script")
check(items["Landing"].get("class") == "SpawnLocation","Missing spawn")
def vec(name, field="CFrame"):
    element = items[name].find("Properties/*[@name='"+field+"']")
    return tuple(float(element.findtext(k)) for k in "XYZ")
check(items["Pulse"].get("class")=="RemoteEvent","Missing action remote")
for zone in ("Bank","Crossing","Arena"):
    check(items[zone].findtext("Properties/bool[@name='CanCollide']")=="true",zone)
for obj in ("Market","Vein","Arena",*(f"Wisp{i}" for i in range(4))):
    x,y,z = vec(obj)
    check(30<x<160 and -87<z<57 and 0<=y<=4,"Off bank "+obj)
for index in range(4):
    steps = sorted([n for n in items if n.startswith(f"Step{index}_")], key=lambda n:int(n.split("_")[1]))
    check(len(steps)>10,"Missing path")
    last = None
    for name in steps:
        p = items[name].find("Properties")
        check(all(p.findtext("bool[@name='"+k+"']")=="true" for k in ("Anchored","CanCollide")), name)
        x,y,z = vec(name)
        if last:
            check(math.hypot(x-last[0],z-last[2]) < vec(name,"size")[2] and abs(last[1]-y)<1, "Gap at "+name)
        last = x,y,z
    for step, court in ((steps[0],index),(steps[-1],index+1)):
        check(math.dist(vec(step),vec("Court"+str(court)))<4, "Disconnected court")
for court, stations in enumerate([["Take"],["Fork","Carry","Spend"],["Pines"],["Falls"],["Summit","Bell","Return"]]):
    for name in stations:
        check(math.dist(vec(name), vec("Court"+str(court)))<11,"Station outside court "+name)
print("Place contents passed. Studio interaction remains unverified.")
Path("dist/SHA256SUMS.txt").write_text(hashlib.sha256(place.read_bytes()).hexdigest()+"  "+place.name+"\n", encoding="ascii")
