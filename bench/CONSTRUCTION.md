# Kunlun construction kit

This is a kit of interchangeable pieces and a sizing experiment. Districts,
ecology and layouts are provisional. No settlement, story, combat or rank
progression is installed in the main game.

## Component study

Run the reviewed Toolbox lookup for tools and findings. Check the original
sources and active work. When evidence is missing, research the specific gap
before choosing a rule. In the authorized game development parent, follow
research/art-direction.md and run `python -B art_study.py --help`. Keep the
private comparison there. If unavailable, leave style acceptance open.

Select one use, one camera and one cue that must survive. Isolate the part
with its sockets, contact proxy, open volume and cheapest fallback. Check
front, side and back in outline, then light and shade, then motion. Break
the connection and restore the previous working version. Only then assemble
two pieces and repeat the test in the real route.

| Component | First comparison | Reject |
| --- | --- | --- |
| Hair and sleeve | Compare preview and worn R6 with the same pose, face opening and hand reach. Turn, move, remove and reapply. | A default face showing through, a hidden hand, missing marks or increasing instance count |
| Trunk and crown | Hold the path fixed. Compare the main fork and open sky gap across adjacent seeds and a quarter turn. | Placement changes while every crown repeats, floating foliage or a blocked route |
| Bay and eave | Keep purpose fixed through a width change. Join a rotated neighbor and traverse twice. | A new unrelated function, flicker at a post, or a decorative shell replacing a usable room |

Use variety.py only after filtering for compatibility. Replay identical seeds,
then perturb one field and confirm unrelated choices stay fixed. Compare weak
device frame tails, memory after removal and server cost under matching load.
Record the first failed or unknown check. Retain the cheaper version until
a real comparison justifies extra cost. Send a sanitized counterexample,
repair and retest to the parent before promoting a rule.

## Try it in Studio

Open **KunlunKit**. In Edit, expand Workspace â†’ Kit. Duplicate entire Models.
Set Move to 16 studs and Rotate to 90 degrees. Move **two** increments to the
next cell, **one** increment up per floor. Pivots sit at the walking surface.
The separate ZIP contains 29 script-free models at the origin.

Play near the spawn and tap E or click **Swap assembly**. Compare three
heights, check the center opening, then cycle back. Stop to discard the
preview and restore the rack. Swaps are shared within a test server. Use a separate local Play
session for independent previews. No persistent writes.

## Compose a prop or court

Run from the repository root. The brief follows one branch of [the design tree](design.py). Use the same command with a fresh output path to build a checked Studio model. Rojo must be on PATH or supplied with `--rojo`.

```sh
python -B bench/design.py TeaCounter --seed 42
python -B bench/design.py TeaCounter --seed 42 --out Guest.rbxmx
python -B bench/design.py grove --town "High court" --seed 7319
```

All 64 courtyard names have a family and export. TeaCounter, ScrollDesk, BookShelf and CeramicStand vary the serving position, tool side, bindings and vase profiles respectively. The other 60 retain their authored geometry. The court brief prints local tree centers and heights for each side. The five towns use the same function. The default seed is 7319.

For a fixed prop, add the builder to `courtyard.collection`, its name to `NAMES` and one family in `FAMILIES`. For a variable prop, give it a dedicated leaf under its family instead, register it in `VARIANTS`, and consume its `layout` in the builder. For a new environment, branch below `map` and share its placement function with the brief. Add a geometry assertion to `composition()` in `tests/kunlun.py`. Keep a passing seed and model for recovery.

Use the same short decision path for a cup, a stall or a district.

1. Name the action a newcomer should recognize. Lock contacts, affordances, scale, camera clearance and approach first.
2. Establish the large silhouette at arrival. Preserve a balanced frame around important openings. Group secondary shapes by use on approach. Give the close view one specific trace of activity, such as a cup drawn toward a guest.
3. Choose from safe slots with a stable seed per parent, child and decision. Repeat related shapes, leave a pause and vary one accent. Keep the exception out of joints, travel lanes and interaction targets. Reuse geometry before buying extra detail.
4. Render the same path as a short author brief and as production geometry. Reject missing leaves, duplicate owners, drifting neighbors and broken supports. Test a reroll and restore the original. Do this at build time.
5. Compare old and new in alternating order at equal camera, lighting and speed. Ask what players noticed first and what they can do. Record recognition, wrong turns, preference and frame cost separately. Retain the simpler option if readability or movement regresses. Keep untested taste claims open.

[Scene grammar](https://pubmed.ncbi.nlm.nih.gov/33429218/) motivates grouping by use. [Symmetry preferences](https://www.mdpi.com/2073-8994/16/11/1478) depend on object category. [Complexity preferences](https://pubmed.ncbi.nlm.nih.gov/27047359/) vary across viewers. These findings motivate hypotheses. They supply no magic ratio or guaranteed reward. [Wanting and liking](https://sites.lsa.umich.edu/berridge-lab/wp-content/uploads/sites/743/2019/10/Berridge-Robinson-TINS-2003.pdf) are distinct. A longer look can mean confusion.

## Build rules

| Layer | Contract |
| --- | --- |
| Cell | 32 Ã— 32 studs, +Z facade. Quarter turns. Floor occupies the two studs below the pivot. |
| Circulation | Two courts and five roads. Road letters give exits before rotation. N points toward âˆ’Z. Match the exits manually. |
| Structure | Eight bays. Gallery is open, Gate and Portal have a 16-stud opening. Door is closed scenery. Bay height is 14 plus two studs for the next slab. |
| Cap | Five terminal roofs fit over bays. Stack bays first, cap last. |
| Patch | Nine examples across three palettes. Keep a quadrant free. Use at grade outside protected cells. |
| Assembly | Reserve circulation first, place supports, then add roofs and decoration. One assembly owns one empty work area. |

The 96 Ã— 96 test square fits three 30-stud diameters with six studs left.
This is a starting scale for testing, not proof of good combat spacing.
Walk a diagonal, turn the camera at the gate and compare a 160 Ã— 160
reservation before choosing city dimensions. Try two clients at opposite
edges. Record obstruction, traversal time and apparent emptiness separately.

## Reusable builder

Use in Studio Edit in an **empty** area. This example creates one removable
Assembly outside the sample rack. Do not run twice at the same origin.
The tool tracks its own placements only. It cannot detect manually moved
pieces or other assemblies. Delete the generated Assembly to roll back.

```lua
local kit = workspace.Kit
local plan = require(game.ServerStorage.Snap).new(workspace,CFrame.new(512,0,0))
assert(plan.reserve(0,0,1))
for x=-1,1 do
    for z=-1,1 do assert(plan.put(kit.Court,x,z)) end
end
assert(plan.put(kit.Portal,0,-2))
assert(plan.put(kit.Gallery,0,-2,1))
assert(plan.put(kit.Hip,0,-2,2))
assert(plan.put(kit.Tea0,2,0,0,1))
```

The last two arguments are level and quarter turns. Check the returned
model or failure reason. No automatic replacement. Keep the previous
assembly until its replacement passes.

## Reproduce or vary

Run `python -B bench/kunlun.py rojo 7319` then `python -B tests/kunlun.py`.
The optional integer is the world seed. Keep stable district, cluster and
slot IDs. Each child uses the first 64 bits of SHA-256 over compact JSON
[parent seed, layer name, local identifiers...]. The biome restricts goods
and trees, district biases orientation, cluster chooses handedness and a
starting trade, consecutive slots cycle complementary trades, and the
patch revision changes detail offsets and turns. Pass a different revision
only to the target patch. Do not derive IDs from generation order.

Use the matching Kunlun.sha256 for these two artifacts. Keep the original
game and prop manifests separate. To recover, open the prior verified
kit or rebuild with the same seed and source revision.

## Mountain morning

Press **L** during Play to compare the morning with a flat daylight
reference, then press **L** again to restore it. This changes only your
client. **E** still swaps the assembly. Stop returns to the editable rack.

The reusable builder in [morning.py](morning.py) provides the Lighting
node. Use it once per place. Warm sun separates vermilion from blue-gray
shade. A single [Atmosphere](https://create.roblox.com/docs/environment/atmosphere)
gives distance haze and one mild color correction softens saturation.
This approximates valley mist without local fog volumes, stacked transparent
planes, animated particles or a per-frame lighting script. Leave rendering
quality to the player. Shadows and haze vary with graphics settings.

The two Play-only ridges are sightline targets for the spawn view. Their
28 opaque wedges have no collision, touch, queries or shadows. They are
scaled for short draw distances and should stay out of playable terrain.
Check both layers through the open Gallery and the strip of light through
Portal. Inspect the eave shadow on the rack in Edit. Compare at a fixed
camera on target hardware before adopting the preset in a game. Record
frame times separately from visual observations.

## Cloud pass and festival gate

Start Play at the Portal. Press **V** for the framed vista. Use **C** to
remove both the high cloud deck and low ribbons, then restore them. **L**
isolates the morning treatment. Press **V** again to regain the walk
camera before **E** swaps the gate. Check that the lanterns disappear
with the Portal and return when it cycles back. Stop restores the rack.

The portal is an isolated study of a prosperous mortal town. The approach
should feel generous enough for a procession, with a strong central roof
and smaller lived-in edges. Vary the trade, textiles and lantern rhythm
along the edges. Keep the center open. Reserve the impossible scale for
the landscape beyond the town. This is original fantasy art direction.
It does not specify a historical dynasty, a ruler or a canonical town.

| Reference | Decision and check |
| --- | --- |
| [Fan Kuan and the scale of a mountain](https://smarthistory.org/neo-confucianism-fan-kuan-travelers-by-streams-and-mountains/) | Separate the foreground, pine ridge and distant summits. Remove clouds to check that the mountain profile stands on its own. |
| [The Met on realms of immortals](https://www.metmuseum.org/exhibitions/listings/2017/streams-and-mountains/exhibition-themes) | Push blue-green stone into pale sky. Hide sections of peaks with long curling bands of white so they appear to continue far below. |
| [Ceremonial architecture](https://smarthistory.org/the-forbidden-city/) | Borrow the axial approach and strong color hierarchy. Give this civic landmark vermilion posts, teal swept eaves and a thin gold edge. Keep full gilding exceptional. |
| [Commerce in the Qingming scroll](https://video.afe.easia.columbia.edu/teaching-guides/song-dynasty-module-guide-teaching-guide/) | Give ordinary streets equal attention. Pair shop light and hanging silk at the gate. Later test varied trades beside the approach without occupying the court. |

Use [one sky layer under Terrain](https://create.roblox.com/docs/environment/clouds).
The seven fixed banks in CloudPass are opaque stylized scenery for a
single sightline. They do not simulate local volumetric scattering or
support flight through them. No added fog particles, local lights or
continuous camera updates. Festival is a detachable Portal overlay
authored for this assembly origin. It is excluded from standalone models.
Keep unrelated lighting and cloud controls independent.

The [lighting study](#mountain-morning) above describes the preceding
two-ridge baseline. CloudPass replaces those targets with three depth
bands. Compare the same vista with and without clouds on a short viewport.
Check the actual walk camera as well. For rollback reopen the
[previous workshop](https://github.com/fengie/jinglianshan_roblox/releases/tag/studio-4e1a4cc16470cab21278b850adb76dd4156005b5).

## Five peaks and the protective formation

In KunlunKit, press Play and select **G Sect**. Use **F** to remove the
formation, **C** to clear the mist, then restore both. Use **Tab** if the
player list covers a seal. Select **G Return**, try **E** at the gate and
compare **V** for the mortal approach. Stop restores the rack.

The [Zhu Xian World landscape study](https://zxsj.wanmei.com/m/news/gamenews/20241226/254338.shtml)
treats precipices, cloud seas and paths as one composition.
[The sect formation example](https://news.17173.com/z/ynxy/morelist/01272021/114139630.shtml)
suggests making the protected territory visible. Our original study uses
the distance between halls as a measure of power. Two low courts mark
the threshold, two flank the ascent, and the highest hall crowns the axis.
Twelve seals trace one boundary across the empty air between them.

Narrow the viewport to roughly three units wide by four high. Check that
both outer roofs fit and the central cliff continues below the frame.
Press **H Court** and follow both incoming bridges up to the ranks.
Repeat in landscape. The package checks projected landmarks at 3:4.
Check cloud cover and interface overlap in Studio. Look for the
highest roof tip and two blocks of disciples framing a clear approach.
Follow the gold rails from the lower terraces. Each main ascent opens
from 24 units between rails into a 32-unit aisle. The side bridges keep
9 units. Check that both corners meet stone through the mist and that
the broad paths still lead the eye to the upper hall at sunset.
These widths describe the study before display scaling.
Use **B** to hide and restore the ranks without moving the camera.
Compare the same lighting and graphics setting. Ask another viewer what
looks large and where they would walk before explaining the scene.
Try H again for the peaks, then G to return. Re-enter after hiding the
ranks and check that the wide view and both groups return.

Reuse summit, hall, crossing, assembly and array independently in sect.py. In Studio,
inspect ReplicatedStorage > PeakCourt. Each wing, the high court, cloud sea
and formation can be isolated. These are non-colliding skyline studies.
The 29 snap pieces remain separate. No faction, story event, map scale or
gameplay effect is implied.

At the first camera distance Studio showed two roofs and cut off the
bridges. Scaling the geometry and camera together to 40% restored all five
courts. Check this again at low graphics. Look for continuous bridge ends,
a tall central silhouette and clear gaps with the array off. The workshop
keeps 538 static parts outside Workspace until selected. The two rings
and halo use 60 fewer pieces to pay for 30 two-part silhouettes. Ranks
inherit robe and height choices from the workshop seed. Their centers
stay fixed around a 32-unit aisle before the 40% display scale. These
are distant scale cues without NPC behavior. They still cost
memory and replication. Profile before placing them in a traversable map.

## River court

Play the workshop and press M. Walk from the near bank or press B on the
center line for a guided crossing. B stops a walk in progress. From the
dais B walks back. H toggles the overview. M returns to the workshop.
Compare the avatar against the 32-stud bridge, 344 by 160 paving, 52-stud
stair and 14-stud column spacing. Shopfronts frame a clear central lane.
The canal has a solid decorative surface. Houses and hall are exteriors.
The peaks are backdrop geometry. This is an isolated scale study.

## Applying variation to a new family

Use bench/variety.py at build time. Give each feature a permanent key or
signed grid coordinate. Derive children from the closest shared parent.
Choose the regional palette once, cycle the important silhouettes per
street and pick details by field name. Keep the walking envelope fixed.
For example, a garden can use the same system as houses, peaks and patches.

    district = Scope(7319).child("region","Tea").child("district",7)
    terrace = district.child("terrace",-3)
    stone = district.pick("stone",("slate","granite"))
    tree = terrace.cycle("species",slot,("pine","plum","cypress"))
    height = terrace.child("tree",slot,revision).pick("height",range(8,13))

Keep palette order stable and record seed, generator revision and overrides.
In river.py, study(7319,{("east",1):1,("ridge",-3):2}) rebuilds two slots.
Omit the overrides to recover the original. A new draw can repeat a value.
Generate just the requested slots with house_plan and peak_plan for previews.
Before scaling a family, test bounds across seeds, reordering, independent
rerolls, replay, exported collision and a real walk both ways. Measure client
cost before loading multiple districts together. The workshop loads one.

## Mirror lake

The river study verified clearance but its solid canal cannot test ripples.
Use a shallow [terrain water](https://create.roblox.com/docs/reference/engine/classes/Terrain#WaterReflectance)
basin for this independent study. Compare it from shore and above at low
and high graphics. Water reflectance is a rendering input, with no guarantee
that nearby buildings appear as exact mirror images.

Reuse the summit and hall builders, seeded scopes and a single
[atmosphere](https://create.roblox.com/docs/environment/atmosphere).
Keep the clear fighting floor separate from edge traffic. Layer opaque
cloud banks with sparse local mist at waterfall feet and cliff breaks.
[Overdraw guidance](https://create.roblox.com/docs/performance-optimization/improve)
motivates a bounded effect count and no stacked transparent floor sheets.
Use a fixed shore camera to compare the amber and blue light on identical
geometry. Verify the walk separately from the composition.

In Play, K visits the causeway. B from the center walks to the water,
stops a walk in progress or walks back from shore. H toggles a fixed view
with stylized reflections. Walk sideways after leaving H. Look for the two
low lanterns between the falls and their amber strokes shifting on the water.
The upper windows can project onto dry land at avatar height. Only strokes
inside the basin are shown. The client reuses up to 48 strokes, checks
camera translation at most 24 times per second and disconnects on exit.
T switches dawn and dusk. C switches the cloud banks and
spray. F switches the floor seal and halo. K returns to the workshop.
Stop Play to discard the temporary water, effects and figures.

Keep 128 by 128 studs clear inside the plaza. Disciple lanes run 68 studs
either side of center. These six local figures are ambient animation only.
They have no collision, dialogue or shared behavior. Ten localized emitters
run during a visit with a nominal ceiling of 180 live particles. Compare
the formation with C and F off, check the gallery sightlines, walk both
ways, then check K restores the workbench prompt. Test two real clients
before accepting movement comfort for a group. Static geometry still
replicates. Profile before repeating the district in a larger map.

## Build from components

Start with a mount, then a component, then an assembly. Give the component one local origin, a finish palette and explicit contact planes. The assembly owns placement, spacing and the surrounding support. Use the same recipe in the isolated model and each building. Edit a repeated part in its recipe. Regenerate every consumer before accepting it.

[Mounted components](mounts.py) exports CurbLamp, ArcadeColumn, TownColumn, HallColumn, PalaceColumn and Pendant. Run from the repository root with a new target path.

```sh
python -B bench/mounts.py CurbLamp --out CurbLamp.rbxmx
```

Inspect from above and below. The Origin is at the bottom center. Core names the first course for connection checks. Collision follows the actual layer. A curb lamp seats on an existing curb. A pendant needs a suspension point. Fit a column between the finished floor and the underside of the beam. Choose the shaft length from the remaining span after reserving the base and head. Reject impossible spans. For a new family, add an isolated sample and check its final contacts in the assembled XML independently of the recipe. Restore one bad seam in a disposable copy and require rejection before restoring the good fit.

## Joints and trim

Give each exposed surface one owner. End a post inside its footing and beam, keep a band proud of its support and join rail ends to the lintel. Inspect from overhead, underneath and at grazing angles while moving. Recheck a rotated copy and the seam with the next floor.

Choose collision when creating each piece. Use `solid=True` for floors, guards,
walls and physical cores. Use `solid=False` for finish layers and effects that
players should pass through. Solid pieces also answer spatial queries. Seats
explicitly enable touch for sitting. The build rejects missing or inconsistent
collision flags and identical solid boxes under the same parent. Check required
clearances between separately placed models and inspect angled or overlapping
surfaces in Studio.

The gallery, workshop and model tests use tests/standards.py on serialized parts. It checks axis-aligned boxes including quarter turns. It flags overlapping faces of unlike finishes and also identical finishes on structural tiles. Contact without shared volume is valid. Undersides on the floor, oblique details, moving parts and joins between separate models still need inspection. Restore a flush post cap and shorten a rail in disposable copies. Require both failures and clean recovery before shipping.

## Inspect contacts in motion

Check seams between neighboring models after assembly. A bridge apron owns only the space outside the court. The rear and front walls own the corners and the side walls end against them. Keep independent checks for shared faces and missing support. Break a join in a disposable copy and prove both rejection and restoration.

For every new walkable join, extend [the motion sweep](../tests/movement.luau) with both approaches, a shoulder-width obstruction and a clear control lane. Walk, then dash. Record clearance above the actual surface, lateral deflection, reverse steps, stalls and frame time. Inspect at grazing camera angles for texture flicker. Repair rendering, physics or frame pacing according to which test fails. A still view cannot approve a moving contact.

## Kunlun during the Chaotic Era

Build inhabited, guarded places. Dark timber frames the entrance, tile roofs
break the skyline, pale stone picks out the crossing, and a small warm lamp
marks the occupied bay. Save emissive color for light and active formations.
Check the silhouette against mist and the same red against both stone and
shadow. Compare [Albers on relative color](https://yalebooks.yale.edu/book/9780300146936/interaction-of-color/)
and [the three depths in the Met landscape](https://www.metmuseum.org/art/collection/search/40002).
These are art references. Keep private story sources outside the build.

Give each new body an explicit native material, contact policy and clear route.
Compile the palette once with finish.py. Unknown plastic bodies fail. The
playable checks cover every exported body, including assembled scenery. Mark
structural roles even for thin posts. A new nonblocking detail at least 3
studs long and .3 thick needs review for backing, motion or softness. Test a
paired false collision/query mutation, a flat material and an oversaturated
color. Keep all three failures and recovery in verify.py.

Solid roof horns and loaded patches cost more contacts. Check the exact roles,
350 rack solids and 3,000 world solids maximum. Avoid new per-frame material
work. Use one RicePaper effect. Compare T presets at player height, run through
a gate and return, and check movement against the same route before shipping.
