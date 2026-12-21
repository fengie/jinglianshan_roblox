"""A local main-game slice using the same peak-town components as the gallery."""
import sys

from build import SEED, package_place
from finish import finish, check_playable
from kit import node, pose, RGB, validate_collision
from morning import morning
from place_origin import add_origin
from towns import grounds, landings


def main_game():
    peaks = grounds(SEED)
    # The laboratory's timed crossing and relay prompts have no game equivalent yet.
    # The neighbouring towns remain reachable on foot over the generated bridges.
    for district in peaks.values():
        if isinstance(district, dict):
            for desk in district.values():
                if isinstance(desk, dict):
                    desk.pop("Service", None)
    finish(peaks)
    check_playable(peaks)
    x, y, z = landings()["High court"]
    world = node("Workspace", StreamingEnabled=False)
    world["PeakCourt"] = peaks
    world["Terrain"] = node("Terrain")
    world["Terrain"]["HighCloud"] = node("Clouds", Enabled=True, Cover=.56,
                                        Density=.48, Color=RGB("ffd2a0"))
    world["Start"] = node("SpawnLocation", Anchored=True, Neutral=True, Duration=0,
                          Size=[16, .2, 16], CFrame=pose(x, y-3.9, z),
                          Transparency=1, CanCollide=False)

    def modules(service, names):
        return {"$className": service, **{
            name.split(".")[0]: {"$path": f"../bench/{name}.luau"} for name in names
        }}

    storage = modules("ReplicatedStorage", ("Flow", "Actors", "Attire"))
    storage["CharacterSheet"] = node("RemoteEvent")
    starter = modules("StarterPlayerScripts", ("Schedule", "Residents", "Wardrobe.client"))
    starter["CultivationWorld"] = {"$path": "../game/World.client.luau"}
    tree = {
        "$className": "DataModel",
        "Workspace": world,
        "Lighting": morning(True),
        "StarterPlayer": {"$className": "StarterPlayer", "StarterPlayerScripts": starter},
        "ReplicatedStorage": storage,
        "ServerScriptService": modules("ServerScriptService", ("Sect.server", "Profiles", "Ledger")),
        "ServerStorage": {"$className": "ServerStorage", "SessionOnly": node("BoolValue", Value=True)},
    }
    add_origin(tree, "JinglianshanGame")
    validate_collision(tree)
    return tree


if __name__ == "__main__":
    package_place(sys.argv[1] if len(sys.argv) > 1 else "rojo",
                  main_game(), "main-game", "JinglianshanGame")
