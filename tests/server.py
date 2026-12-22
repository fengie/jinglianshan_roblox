import argparse
import json
from pathlib import Path
import subprocess
import sys
import tempfile

here = Path(__file__).resolve().parent
sys.path.insert(0, str(here.parent))

parser = argparse.ArgumentParser(description="Run offline Luau tests, optionally replaying shipped actor modules.")
parser.add_argument("luau", nargs="?", default="luau")
parser.add_argument("--place", type=Path, help="Replay a built gallery from the matching Git checkout root")
args = parser.parse_args()
if args.place:
    if Path.cwd().resolve() != here.parent:
        parser.error("Run from the original checkout root. Pass the absolute gallery path to --place.")
    try:
        # Do not discover a parent repository or trust a build environment's GIT_DIR.
        revision = subprocess.check_output(
            ["git", "--git-dir=.git", "--work-tree=.", "rev-parse", "--verify", "HEAD"],
            cwd=here.parent, stderr=subprocess.PIPE, text=True, timeout=10).strip()
    except (OSError, subprocess.SubprocessError):
        parser.error("Cannot verify Git HEAD. Keep the export for building. With Git installed, run "
                     "tests/server.py from the original checkout at the reviewed revision with "
                     "--place pointing to the absolute gallery path. Do not clone into scratch.")

from build import gallery, LANDINGS
if args.place:
    from verify import replay_scripts
    try:
        modules = replay_scripts(args.place, revision)
    except FileNotFoundError:
        parser.error("Gallery file missing. Check the absolute path passed to --place.")
    except ValueError as error:
        parser.error(f"{error}. Preserve the file and retry with the intact gallery for {revision}.")
else:
    modules = {name: (here.parent / "bench" / f"{name}.luau").read_text(encoding="utf8")
               for name in ("Actors", "Schedule", "Flow", "Profiles", "Ledger", "Attire", "Residents", "PreviewCamera")}


def destinations():
    """Drive the server with the browser's keys and the actual rack pivots."""
    tree = gallery()
    rows = tree["ReplicatedStorage"]["Catalogue"]
    seen = set()
    for label, row in rows.items():
        if label.startswith("$"):
            continue
        for name in row["$properties"]["Value"].split("|")[2:]:
            assert name not in seen and name not in ("Lake", "Home")
            seen.add(name)
            rack, = [r for r in ("Kit", "Exhibits") if name in tree["Workspace"][r]]
            model = tree["Workspace"][rack][name]
            x, y, z = model["Origin"]["$properties"]["CFrame"][:3]
            stand = name + "Stand" in tree["Workspace"]
            yield f'{{{json.dumps(name)}, {rack.lower()}, vector.create({x},{y},{z}), {json.dumps(stand)}}},'
    assert seen


for source, case in [("src/Pilgrimage","server"), ("src/Cultivation","valley"), ("bench/Peers","peers"),
                     ("bench/LightCheck","views")]:
    side = "client" if case == "views" else "server"
    script = (here.parent / f"{source}.{side}.luau").read_text(encoding="utf8")
    if case == "valley":
        marker = "local last=os.clock()"
        assert script.count(marker) == 1
        script = script.replace(marker, "inspect=function() return online,offline,order,bindings,vault,token end\n"+marker)
    fixture = (here / f"{case}.luau").read_text(encoding="utf8")
    if case == "views":
        wardrobe = (here.parent / "bench/Wardrobe.client.luau").read_text(encoding="utf8")
        # Include the neighbouring controls even when the doubles omit combat and travel.
        controls = [
            script[script.index("local formButton="):script.index("\nend\nlocal gate = button")],
            script[script.index("local launch = button"):script.index("local close = button")],
            wardrobe[wardrobe.index("local function box"):wardrobe.index("task.defer(")],
        ]
        assert fixture.count("-- GALLERY_CONTROLS") == 1
        fixture = fixture.replace("-- GALLERY_CONTROLS", "\n".join(controls))
        shortcut = wardrobe[wardrobe.index('game:GetService("UserInputService").InputBegan'):wardrobe.index("local messages=")]
        assert fixture.count("-- WARDROBE_SHORTCUT") == 1
        fixture = fixture.replace("-- WARDROBE_SHORTCUT", shortcut)
    if case == "server":
        client = (here.parent / "src/Wayfinder.client.luau").read_text(encoding="utf8")
        layout = client[client.index("local function fitObjective()"):client.index("panel.BackgroundTransparency")]
        assert fixture.count("-- OBJECTIVE_LAYOUT") == 1
        fixture = fixture.replace("-- OBJECTIVE_LAYOUT", layout)
    if case == "valley":
        client = (here.parent / "src/Disciple.client.luau").read_text(encoding="utf8")
        start = client.index("local warnings={}")
        effect = client[start:client.index("player.CharacterAdded:Connect", start)]
        assert fixture.count("-- EFFECT_SOURCE") == 1
        fixture = fixture.replace("-- EFFECT_SOURCE", effect)
    assert fixture.count("-- SERVER_SOURCE") == 1
    with tempfile.NamedTemporaryFile("w", dir=here, suffix=".luau", encoding="utf8", delete=False) as f:
        f.write(fixture.replace("-- SERVER_SOURCE", script))
    try:
        subprocess.run([args.luau, f.name], check=True)
    finally:
        Path(f.name).unlink()

# Exercise the local gallery callbacks in the same offline Luau run.
client = (here.parent / "bench/Check.client.luau").read_text(encoding="utf8")
inventory = client[client.index("local courtyard ="):client.index("local function run()")]
handlers = client[client.index("local inspectText = browse.Text"):client.index("button.Activated:Connect")]
fixture, browser = (here / "gallery.luau").read_text(encoding="utf8").split("-- MAIN GALLERY")
with tempfile.TemporaryDirectory() as directory:
    fit = (here.parent/"bench/Fit.server.luau").read_text(encoding="utf8")
    arrivals = fit[fit.index("-- Workshop arrivals"):fit.index("-- Studio sample")]
    path = Path(directory) / "arrivals.luau"
    simulation = (here/"arrivals.luau").read_text(encoding="utf8")
    stops = "".join(f'["{i:02} {name}"]=vector.create({x},{y},{z}),'
                    for i,(name,(x,y,z)) in enumerate(LANDINGS.items(),1))
    for marker, code in [("-- ARRIVALS", arrivals), ("-- STOPS", stops), ("-- DESTINATIONS", "\n".join(destinations()))]:
        assert simulation.count(marker) == 1
        simulation = simulation.replace(marker, code)
    path.write_text(simulation, encoding="utf8")
    subprocess.run([args.luau, str(path)],check=True)
    light = (here.parent/"bench/LightCheck.client.luau").read_text(encoding="utf8")
    frame = light[light.index("    local function frameCourt("):light.index("    local function enter(t)")]
    assert light.count("frameCourt(detail,home,t.district.Trade.Value)") == 1
    court = Path(directory) / "court.luau"
    court.write_text((here/"court.luau").read_text(encoding="utf8").replace("-- FRAME",frame),encoding="utf8")
    subprocess.run([args.luau, str(court)],check=True)
    subprocess.run([sys.executable,"-B",str(here/"collision.py")],check=True)
    sampler, actors, source = modules["Schedule"], modules["Actors"], modules["Flow"]
    dependency = 'require(script.Parent:WaitForChild("Actors"))'
    assert source.count(dependency) == 1
    flow = source.split("-- Runtime")[0].replace(dependency, "(function()\n"+actors+"\nend)()")
    simulation = Path(directory) / "actors.luau"
    actor_fixture = (here/"actors.luau").read_text(encoding="utf8")
    for name in ("Profiles", "Ledger", "Attire"):
        marker = "-- MODULE " + name
        assert actor_fixture.count(marker) == 1
        actor_fixture = actor_fixture.replace(marker, modules[name])
    simulation.write_text(flow + "\nlocal Schedule=(function()\n" + sampler + "\nend)()\n"
                          + source[source.index("function Flow.runTrail"):source.index("local run=game")]
                          + actor_fixture, encoding="utf8")
    subprocess.run([args.luau, str(simulation)], check=True)
    if args.place:
        print(f"Offline actor replay passed for {revision} using shipped Actors, Schedule and Flow rules.")
    weather = light
    flow += weather[weather.index("-- Cloud motion"):weather.index("local layer")]
    flow += weather[weather.index("-- Advect"):weather.index("local function windField")]
    fx = Path(directory) / "flow.luau"
    fx.write_text((here/"flow.luau").read_text().replace("-- FLOW RULES",flow),encoding="utf8")
    subprocess.run([args.luau,str(fx)],check=True)
    subprocess.run([args.luau,str(here/"profiles.luau")],check=True)
    rules, adapter = (here.parent/"bench/Sect.server.luau").read_text(encoding="utf8").split("-- Studio gallery adapter")
    duties = Path(directory) / "duties.luau"
    doubles = (here/"residents.luau").read_text(encoding="utf8").split("local Schedule =")[0]
    driver = doubles + (here/"duties.luau").read_text(encoding="utf8")
    driver = driver.replace("-- STATIONS",adapter.split("-- Replace the field trial")[0])
    duties.write_text(driver.replace("-- RULES",rules).replace("-- SCHEDULE",sampler),encoding="utf8")
    subprocess.run([args.luau,str(duties)],check=True)
    people_test = Path(directory) / "residents.luau"
    presenter = modules["Residents"]
    points,faces,controls = json.loads((here.parent/"bench/portrait.json").read_text())
    # Keep the moving ribbons separate from facial controls and their roots pinned.
    for start in (838,881,1268,1311):
        strand=set(range(start,start+21))
        panels=[t for t in faces if strand.intersection(t[:3])]
        assert len(panels)==19 and all(set(t[:3])<=strand and t[3] in (0x28243e,0x1b172d) for t in panels)
        assert not strand.intersection(row[0] for row in controls)
        assert points[start-1][1]==2150 and points[start+19][1]<-1000
    gradient = presenter[presenter.index("local function complexion"):presenter.index("local function makePortrait")]
    gradient += """
local p = {910,-510,1230}
local warm = complexion(p,0xffc9a5)
assert(warm==complexion({-910,-510,1230},0xe99779))
assert(warm==complexion(p,0xf2a084))
assert(bit32.extract(warm,8,8)+30 < bit32.extract(complexion({0,580,1660},0xffc9a5),8,8))
assert(complexion(p,0x24c3b0)==0x24c3b0)
assert(complexion({720,-285,1647},0x20bbac)>complexion({720,-95,1647},0x20bbac))
"""
    people_test.write_text(gradient,encoding="utf8")
    subprocess.run([args.luau,str(people_test)],check=True)
    step = presenter[presenter.index("local function form("):presenter.index("function residents.close")]
    assert light.index("residents.step(motions") < light.index("if elapsed < 1/24")
    assert light.index("residents.step(if #ranks") < light.index("if elapsed < (if activeTown")
    test = (here/"residents.luau").read_text(encoding="utf8")
    people_test.write_text(test.replace("-- SAMPLER",sampler).replace("-- RULES",actors).replace("-- STEP",step),encoding="utf8")
    subprocess.run([args.luau, str(people_test)],check=True)
    cycle = light[light.index("-- Shared 18 minute"):light.index("skyLight = function()")]
    sky_test = Path(directory) / "sky.luau"
    sky_test.write_text("""
local routes,atLake=true,false
local lighting,grade,clouds,mist = {},{},{},{}
local Color3 = {fromHex=function(hex)
    assert(#hex==6 and tonumber(hex,16))
    return {Lerp=function(self,b,t) assert(t>=0 and t<=1) return self end}
end}
""" + cycle + """
local prior
for tick=0,4320 do
    local time=tick/4
    applySky(time)
    assert(lighting.ClockTime==time%1080/45)
    assert(mist.Density>=.36 and mist.Density<=.45)
    assert(grade.Contrast>0 and grade.Contrast<.2)
    if prior then assert(math.abs(lighting.Brightness-prior)<.025) end
    prior = lighting.Brightness
end
for index,hour in {17.55,0,6.42,12} do
    preview=index
    applySky(720)
    assert(lighting.ClockTime==hour)
end
atLake=true
preview=0
applySky(540)
assert(lighting.ClockTime==12 and lighting.EnvironmentSpecularScale==.88)
atLake=false
applySky(540)
assert(lighting.EnvironmentSpecularScale<.88)
print("Solar day, midnight continuity, preview hold and lake exit passed")
""",encoding="utf8")
    subprocess.run([args.luau, str(sky_test)],check=True)
    key_test = Path(directory) / "exhibit.luau"
    source = light[light.index("    -- One local, unshadowed key"):light.index("    local litFestival")]
    key_test.write_text((here/"exhibit.luau").read_text().replace("-- KEY",source.replace("(pivot.Position-eye).Magnitude","vector.magnitude(pivot.Position-eye)")),encoding="utf8")
    subprocess.run([args.luau,str(key_test)],check=True)
    mirror = light[light.index("local rippleConnection"):light.index("local function restore()")]
    mirror += light[light.index("local function project("):light.index("-- Shared 18 minute")]
    ripple = Path(directory) / "ripples.luau"
    ripple.write_text((here/"ripples.luau").read_text(encoding="utf8").replace("-- MIRROR",mirror),encoding="utf8")
    subprocess.run([args.luau,str(ripple)],check=True)
    fit = Path(directory) / "snap.luau"
    source = (here.parent/"bench/Snap.luau").read_text(encoding="utf8")
    fit.write_text((here/"snap.luau").read_text(encoding="utf8").replace("-- SNAP",source),encoding="utf8")
    subprocess.run([args.luau,str(fit)],check=True)
    camera = Path(directory) / "preview_camera.luau"
    camera.write_text((here / camera.name).read_text(encoding="utf8").replace("-- CAMERA", modules["PreviewCamera"]), encoding="utf8")
    subprocess.run([args.luau, str(camera)], check=True)
    case_path = Path(directory) / "gallery.luau"
    case_path.write_text(fixture.replace("-- INVENTORY", inventory).replace("-- HANDLERS", handlers), encoding="utf8")
    subprocess.run([args.luau, str(case_path)], check=True)

    main = (here.parent / "bench/Gallery.client.luau").read_text(encoding="utf8")
    controls = main[main.index("-- A narrow phone"):main.index("-- Build the entrance")]
    tree = gallery()
    rows = []
    for key, part in tree["Workspace"]["Exhibits"]["SteamTower"].items():
        if not key.startswith("$") and part["$className"] == "Part":
            rows.append(f'tower[{json.dumps(key)}]={part["$properties"]["CFrame"][1]}')
    for label, row in tree["ReplicatedStorage"]["Catalogue"].items():
        if label.startswith("$"):
            continue
        value = row["$properties"]["Value"]
        rows.append(f'addRow({json.dumps(label)}, {json.dumps(value, ensure_ascii=False)})')
        for name in value.split("|")[2:]:
            entry = tree["Workspace"]["Kit"].get(name)
            kind = entry["Kind"]["$properties"]["Value"] if entry else None
            rows.append(f'addItem({json.dumps(name)}, {json.dumps(kind) if kind else "nil"})')
    case_path.write_text(browser.replace("-- ROWS", "\n".join(rows)).replace("-- CONTROLS", controls), encoding="utf8")
    subprocess.run([args.luau, str(case_path)], check=True)

    # The standalone VM exits at the Studio guard. Check the guarded code too.
    luau = Path(args.luau)
    analyzer = luau.with_name("luau-analyze" + luau.suffix)
    probes = Path(directory) / "probes"
    probes.mkdir()
    names = {"flight", "movement", "weather", "tour", "parkour"}
    names.update(p.stem for p in here.glob("*.luau") if ":IsStudio()" in p.read_text(encoding="utf8"))
    (probes/".luaurc").write_text(json.dumps({"globals": [
        "game", "workspace", "task", "Enum", "CFrame", "Vector3", "Instance", "RaycastParams", "Color3", "Vector2"
    ]}), encoding="utf8")
    paths = []
    for name in sorted(names):
        source = here / (name + ".luau")
        copy = probes / source.name
        copy.write_bytes(source.read_bytes())
        paths.append(copy)
        subprocess.run([luau, source], check=True)
    subprocess.run([analyzer, *paths], check=True)
    print("Studio probes analyzed offline, live trials still required", sorted(names))
    for side, source in [("client", light), ("server", (here.parent/"bench/Fit.server.luau").read_text(encoding="utf8"))]:
        _, probe = source.split("-- Studio sample")
        if side == "client":
            probe = light[light.index("local function browsing()"):light.index("local routes =")] + probe
        test = (here/"performance.luau").read_text(encoding="utf8")
        path = Path(directory) / f"{side}.luau"
        path.write_text(test.replace("-- SAMPLE",probe), encoding="utf8")
        subprocess.run([args.luau, str(path)],check=True)
