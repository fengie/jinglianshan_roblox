# Jinglianshan · Kunlun component gallery

Open [Jinglianshan.rbxlx](https://github.com/fengie/jinglianshan_roblox/releases/latest/download/Jinglianshan.rbxlx) in Studio and press Play. The main place is a walkable catalogue. At the gate use **Browse 100 pieces** to rotate a model, read its construction rule and visit it at full scale. Reopen Browse and choose **To gate** to return.

| Collection | What to try |
| --- | --- |
| Eight courtyard wings | Compare 64 props from a tea counter to a votive wall. |
| Foundations | Inspect bridge segments, trees, gate and lantern states. |
| Paving, Bays and Roofs | Compare the grid and stack dimensions. Use the gate prompt to cycle three shared assemblies. |
| Tea, Highland and Orchard | Compare three seeded patches together. Turn the set and change the centre selection. |
| Large studies | Use Lake, Sect, Court and Vista for water, mountain formations, streets and distant silhouettes. |

See the [playtest](PLAYTEST.md), [model exports and isolated checks](bench/README.md) and [assembly and variation rules](bench/CONSTRUCTION.md). The main build draws both racks and the browser from the same libraries. Change the source model once, rebuild and check the full-size result.

## Build

Use Python 3.11+, Rojo 7.7.1 and Luau 0.750. Run `python -B build.py` then `python -B verify.py`. Open `dist/Jinglianshan.rbxlx`. The [release workflow](.github/workflows/place.yml) also builds the separate benches, checks exported models and runs regression tests including the retired prototype fixtures in src. Those gameplay scripts are excluded from the gallery.

The [previous main place](https://github.com/fengie/jinglianshan_roblox/releases/tag/studio-4c9309344d718fd90727b2bba614f231320715aa) remains available for recovery. A GitHub release and a Studio publication are separate steps.
