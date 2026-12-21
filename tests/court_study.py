"""Exercise the gallery composition without launching Studio."""
import json
import math
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from build import LANDINGS, gallery

lab = gallery()
world = lab["Workspace"]
x,y,z = LANDINGS["High court"]
assert lab["ServerStorage"]["SessionOnly"]["$properties"]["Value"] is True
assert "HerbStudy" in lab["StarterPlayer"]["StarterPlayerScripts"]
assert "CultivationWorld" not in lab["StarterPlayer"]["StarterPlayerScripts"]
loom = json.loads(lab["ReplicatedStorage"]["SunLoom"]["$properties"]["Value"])
assert 180 < len(loom) <= 240
for u,v,depth,w,h,d,angle,tint in loom:
    assert all(map(math.isfinite, (u,v,depth,w,h,d,angle)))
    assert min(w,h,d)>0 and -438+104*(depth+d/2)<-400 and len(bytes.fromhex(tint))==3
assert "SunLoom" not in world["PeakCourt"]
# The gallery keeps its service prompts alongside the herb study.
assert any("Service" in desk for district in world["PeakCourt"].values()
           if isinstance(district, dict) for desk in district.values() if isinstance(desk, dict))

assert "Gallery" in lab["StarterPlayer"]["StarterPlayerScripts"]
assert "Exhibits" in world
print("PASS one gallery with session-only High Court and non-contact landmark")
