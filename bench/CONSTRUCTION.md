# Kunlun construction kit

This is a kit of interchangeable pieces and a sizing experiment. Districts,
ecology and layouts are provisional. No settlement, story, combat or rank
progression is installed in the main game.

## Try it in Studio

Open **KunlunKit**. In Edit, expand Workspace → Kit. Duplicate entire Models.
Set Move to 16 studs and Rotate to 90 degrees. Move **two** increments to the
next cell, **one** increment up per floor. Pivots sit at the walking surface.
The separate ZIP contains 29 script-free models at the origin.

Play near the spawn and tap E or click **Swap assembly**. Compare three
heights, check the center opening, then cycle back. Stop to discard the
preview and restore the rack. Swaps are shared within a test server. Use a separate local Play
session for independent previews. No persistent writes.

## Build rules

| Layer | Contract |
| --- | --- |
| Cell | 32 × 32 studs, +Z facade. Quarter turns. Floor occupies the two studs below the pivot. |
| Circulation | Two courts and five roads. Road letters give exits before rotation. N points toward −Z. Match the exits manually. |
| Structure | Eight bays. Gallery is open, Gate and Portal have a 16-stud opening. Door is closed scenery. Bay height is 14 plus two studs for the next slab. |
| Cap | Five terminal roofs fit over bays. Stack bays first, cap last. |
| Patch | Nine examples across three palettes. Keep a quadrant free. Use at grade outside protected cells. |
| Assembly | Reserve circulation first, place supports, then add roofs and decoration. One assembly owns one empty work area. |

The 96 × 96 test square fits three 30-stud diameters with six studs left.
This is a starting scale for testing, not proof of good combat spacing.
Walk a diagonal, turn the camera at the gate and compare a 160 × 160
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
