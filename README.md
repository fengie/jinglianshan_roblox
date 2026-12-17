# Jinglianshan · The Last Lantern

[Download the Roblox Studio place](https://github.com/fengie/jinglianshan_roblox/releases/latest/download/Jinglianshan.rbxlx) · [Releases and checksums](https://github.com/fengie/jinglianshan_roblox/releases)

Open the downloaded place in [Roblox Studio](https://create.roblox.com/docs/studio/setup) and press **Play**. Use the on-screen prompts near the lanterns. Hold E on a keyboard. Walk toward the glow.

One flame buys a swift ascent, or enough light to cross the ridge. Listen for what the mountain has to say at the summit. Each player chooses independently. A fall returns you to the last checkpoint. Return at the summit to try the other route. Leaving ends the session. No purchases, saves or external assets.

This is an original Studio prototype. The download is an editable local place. The game has no public Roblox launch. [Playtest checklist](PLAYTEST.md) � [Performance and cleanup](PLAYTEST.md#performance-and-cleanup)

## Kunlun construction kit

[Workshop](https://github.com/fengie/jinglianshan_roblox/releases/latest/download/KunlunKit.rbxlx) · [29 pieces](https://github.com/fengie/jinglianshan_roblox/releases/latest/download/KunlunPieces.zip) · [Grid, assembly tool and seeded patches](bench/CONSTRUCTION.md)

Press Play and select **K Lake** for the [immortal court](bench/CONSTRUCTION.md#mirror-lake). **B** walks to the water, **H** frames the reflections, **T** changes the light and **K** returns.

Select **M Court** for the [river district](bench/CONSTRUCTION.md#river-court). Use **B Walk** to cross the bridge and climb the stairs, then **B** again to walk back. **H Vista** toggles the overview. **M** returns to the workshop.

Select **G Sect** for the [five summit courts](bench/CONSTRUCTION.md#five-peaks-and-the-protective-formation). Use **H Court** to look down the ceremonial aisle and **B** to compare with the disciples hidden.
Toggle the formation with **F** and the clouds with **C**. Return with **G** and tap **E** to swap the assembly at spawn. Stop to return to the editable kit.

## Component lab

The [courtyard kit](bench/README.md#courtyard-kit) adds 64 editable market, garden, craft, riverside, road, shrine, village and farm props to the seven bridge, lighting and landscape models. The main game stays separate.

[Press Play to run checks](https://github.com/fengie/jinglianshan_roblox/releases/latest/download/CheckBench.rbxlx) · [Script-free map](https://github.com/fengie/jinglianshan_roblox/releases/latest/download/AssetBench.rbxlx) · [Editable models](https://github.com/fengie/jinglianshan_roblox/releases/latest/download/Models.zip) · [Assembly and playtesting](bench/README.md)

## East bank · cultivation RPG

Cross the red bridge. Fight the floating embers beyond the tiled roofs. Face a target before starting a move. Aim locks on startup. Move more than nine studs and the cast breaks. Step out of the red warning before the ember strikes.

| Key | Action | Startup | Recovery | Radius | Base damage |
|---|---|---|---|---|---|
| Q | Petal, aim 10 studs ahead | 0.13 s | 0.31 s | 4 | 13 |
| F | Tide, sweep around you | 0.48 s | 0.78 s | 15 | 9 |
| R | Lotus, aim 14 studs ahead and hold | 0.34–1.54 s | 0.85 s | 3 | 25–59 |
| T | Ground leap | 0.09 s | 0.28 s | — | — |

B spends insight and ore to break through. Higher realms increase spirit damage. V inside the gold square enables duels against other volunteers. Leave to opt out. Duel damage is equal across realms. These are prototype balance choices.

Gather at the jade vein or win spirit fights. At the gold counter, found a personal sect, run a mine and hire a keeper. A running mine pays one silver per ore every 30 seconds when space and funds allow. Click Pause to stop. A keeper moves one ore into your stall each cycle, up to five. Set a price, list, browse and buy from other players. Repricing returns stock and offers one unit. Withdraw returns all stock. The server treasury starts at 1,200 silver and funds spirit rewards. Fees, mine costs and a rounded-down 10% sales tax return to it. No offline production. Leaving withdraws stock and cancels casts. The last 256 distinct offline characters on this server can reconnect with their progress. Older records expire and their silver goes back to the treasury. The server forgets everything when it shuts down.

This first region tests the combat and trading loop. Shared organizations, long-term saves, territorial play, world expansion, price stability and device performance remain open.

## Build

Use Python 3.11+, Rojo 7.7.1 and Luau 0.750. From this folder run:

```
luau tests/trial.luau
luau tests/dao.luau
python -B tests/server.py
python -B build.py
python -B verify.py
```

The builder also accepts a path to the Rojo binary. Open `dist/Jinglianshan.rbxlx`. Edit the generator and Luau sources to keep the next build reproducible. The release workflow checks each pinned tool download, compiles every script, walks both routes and inspects the packaged place. If a build fails, keep the last working download and compare its tag to main before reporting results.
