"""Check the local game composition without launching Studio."""
import os
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from game import main_game
from build import gallery
from towns import landings
from place_origin import label

place = main_game()
world = place["Workspace"]
assert set(world) == {"$className", "$properties", "PeakCourt", "Terrain", "Start"}
assert set(place["ReplicatedStorage"]) == {"$className", "Actors", "Flow", "Attire", "CharacterSheet"}
assert set(place["ServerScriptService"]) == {"$className", "Sect", "Profiles", "Ledger"}
assert place["ServerStorage"]["SessionOnly"]["$properties"]["Value"] is True
assert label("JinglianshanGame", os.environ.get("GITHUB_SHA"))[0] in place["ServerStorage"]
start = world["Start"]["$properties"]
x, y, z = landings()["High court"]
assert start["CFrame"][:3] == [x, y-3.9, z]
court = world["PeakCourt"]["High court"]["Court"]["$properties"]
assert abs(x-court["CFrame"][0]) + 8 < court["Size"][0]/2
assert abs(z-court["CFrame"][2]) + 8 < court["Size"][2]/2
assert abs(start["CFrame"][1]-.1 - (court["CFrame"][1]+court["Size"][1]/2)) < 1e-6
assert any(name.startswith("Span") for name in world["PeakCourt"])
for district in world["PeakCourt"].values():
    if isinstance(district, dict):
        for desk in district.values():
            if isinstance(desk, dict):
                assert "Service" not in desk

lab = gallery()
assert "Exhibits" in lab["Workspace"] and "Kit" in lab["Workspace"]
assert "Gallery" in lab["StarterPlayer"]["StarterPlayerScripts"]
assert "SessionOnly" not in lab["ServerStorage"]
assert label("Jinglianshan", os.environ.get("GITHUB_SHA"))[0] in lab["ServerStorage"]
print("PASS game and gallery composition, floor clearance, separate identity, persistent-store hold")
