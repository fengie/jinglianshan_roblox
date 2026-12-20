# Component lab

## Courtyard kit

In CheckBench press F5 and select **Inspect 64 props** from spawn. Use **Prev** from TeaCounter to wrap to WindBell, **Turn** for a 45° step, then **Next** to return. **Back** restores the walk controls. Open the viewer again to resume at the same prop. Jump directly to **Craft** for DyeVat, **River Market** for FruitCart, **Road** for Waystone or **Shrine** for ShrineRoof. Select a name above the group tabs to jump straight to that prop. For example, choose **Shrine → Stone Pagoda**. The highlighted name tracks the preview. Each player sees one local copy. The viewer leaves the original and player camera alone. Inspect scale and collisions in the world separately.

In AssetBench, face the bridge and turn left for the market or right for the garden. Follow the brass inlays. In Explorer select a model and press F to frame it. Walk around the far side to see the second row from the front.

| Terrace | Along the river, nearest first | Behind the aisle, nearest first |
| --- | --- | --- |
| West | TeaCounter, HerbRack, RiceChest, CeramicStand | ScrollDesk, BookShelf, BellFrame, DrumStand |
| East | StoneSeat, IncenseTable, LotusBasin, ScreenWall | BambooGrove, RockGarden, BannerPole, PathBeacon |
| Outer west · Craft | DyeVat, SilkLoom, ThreadTree, ClothPress | PaperDryer, BrushPot, SealBench, PrintRack |
| Outer east · River Market | FruitCart, SteamTower, SpiceBins, NoodleBar | WellHouse, WaterTrough, RainChain, FishDryer |
| Far west · Road | Waystone, TrailSign, PackFrame, TravelChest | TeaFlask, RainCape, MapBoard, RestBench |
| Far east · Shrine | ShrineRoof, OfferingTray, VotiveWall, BronzeUrn | PrayerTree, StonePagoda, TempleGong, RibbonPillar |
| Village west | LatticeWall, MoonWindow, CourtyardDoor, CornerPost | TileFence, RainAwning, HouseFront, WatchTower |
| Farm east | RicePaddy, TeaBush, PersimmonTree, Trellis | GrainMill, StrawStack, SeedCart, WindBell |

Village pieces are static scenery. CourtyardDoor and HouseFront have solid cores. Do not use either as a walkable opening. WindBell has no audio or moving parts. Try **Farm → Wind Bell**, rotate it, resize, then select **Next** to wrap to Tea Counter.

These are static studies. The seat, bell, drum and stalls have no interaction scripts. Import only the models you need. Snap Origin to the floor, face +Z toward the viewer and leave 10 studs between centers on a straight grid. Keep a wider path for two players. Each prop has a simple solid Core. Decorative parts ignore queries, touch and collisions. Avoid using them as steps.

[Shared component checks](https://github.com/fengie/Heaven_Gamedev/blob/920ada3e9733d3f6ab1dd45fbb37a6cd146e141f/research/component-lab.md) apply at export and receipt. The adjacent studio_cells.py and studio_terraces.py are exact copies from that revision. Review updates together. Build art in courtyard.py. Keep the inventory in Check.client.luau and the receiving verifier in sync.

## Repeat in Studio

Press F5 in CheckBench. Look for 64 props in the PASS message. In a disposable copy turn off LotusBasin.Core.CanCollide, press F5 and expect a failure naming LotusBasin. Undo in edit mode and retry. In AssetBench duplicate ScrollDesk, move the copy, turn it 90 degrees and check the original. Try walking the aisle with a second avatar stopped at the tea counter. Record the first snag, confusing silhouette or unexpected collision, its distance and whether it repeats after reset.

On a narrow viewport with chat open, ask a tester to find the pagoda from spawn. Count presses and record the first wrong turn. Try a short landscape window and a narrow portrait window. Changing the window should keep the same model. In a disposable local test, remove StonePagoda after startup and select its name. Expect a retry message with the previous model intact. Restore the model, retry and check that Back preserves the last walk result. With chat and player list visible, check the title, all eight group buttons and Back for overlap. Try the entire Shrine button, including its top edge. With two players, keep one on Road and the other on Shrine. Turn one preview and check that the other stays unchanged. Leave the viewer and walk both decks. For comparison, open the [previous 48-prop bench](https://github.com/fengie/jinglianshan_roblox/releases/tag/studio-195b6096a654fc8a45fbfc9a256cf48fbdbcc0b8) separately.

## Bridge and lights

Open the shared CheckBench place in Studio or use **CheckBench.rbxlx** from [one release](https://github.com/fengie/jinglianshan_roblox/releases). Press F5. Expect a green PASS for independent lights, reset, pivots and bridge alignment. A missing banner is a failure.

At spawn select **Walk bridge and return** and leave movement controls idle. The avatar must walk over both decks in order to the far court and back. Look for **Walked both decks out and back**. If interrupted, return to spawn and retry. Stop with Shift+F5 and play again to check recovery. For a failure test in a disposable local copy, disable CanCollide on BridgeEnd > Deck. Alignment should still pass and the walk should fail. Reopen the unmodified place and repeat.

For [Server & Clients](https://create.roblox.com/docs/studio/testing-modes), set the count to **2** and wait for both players to appear. Before any input, verify two separate silhouettes and feet on the court from both views. Repeat after reset and rejoin. The initial PASS only covers components. Record overlap even if walking later separates the players. Leave one viewer idle with a rotated River preview. Walk with the other player. The viewer must stay at spawn, keep the same preview and be able to press Back and Walk without repositioning. Switch players, repeat after resetting a character and select **Walk again**. Stacking or carrying is a failure. CheckBench alone disables contact between avatars. Solo uses the center. Separate lanes apply only to two players.

Walk manually near both rails to check for snags. Record the tag, input device, first unexpected result and whether a restart clears it. Omit account details. Use **End Session** in the launching editor and confirm the server and both clients close. Close disposable copies and keep shared editors open.

| Studio place | Purpose | Keep out |
| --- | --- | --- |
| CheckBench | Start place for the private lab. Runs visual checks per client. | Rewards and progress |
| AssetBench | Script-free assembly and collision checks. Duplicate or rotate models in edit mode. | All scripts |
| Jinglianshan | Integrated route and multiplayer playtest. See [checklist](../PLAYTEST.md). | Lab scripts and fixtures |

## Reuse one piece

Unzip Models.zip. In a scratch place use File > Import Roblox Model for a single .rbxmx. Select the model in Workspace. Move or rotate the whole model with its invisible Origin as the primary part. Local forward is -Z and up is +Y. Place BridgeSpan and BridgeEnd at the same height and heading, 12 studs apart along local Z. Each deck is 10 studs wide. MountainGate, Pine and Maple stand alone.

LanternLit and LanternUnlit have no scripts. For optional visual control import Lantern.rbxmx into ReplicatedStorage and call the module from your own script.

```luau
local Lantern = require(game.ReplicatedStorage:WaitForChild("Lantern"))
local lamp = workspace:WaitForChild("LanternUnlit")
Lantern.setLit(lamp, true)
Lantern.setLit(lamp, false)
```

The caller owns the state. Use a LocalScript for personal cues. Keep shared progression on the server. Preserve Paper and Paper.Glow when editing. A malformed light fails before mutation.

## Map boundaries and recovery

* Keep the three [places](https://create.roblox.com/docs/production/publishing/publish-experiences-and-places) in a private test experience. Open the start place from Studio and select sibling places via Asset Manager > Places. Use a separate experience for production because [data stores](https://create.roblox.com/docs/cloud-services/data-stores) span places in one experience. Keep Studio access to live data off.
* Keep the mountain continuous while travel is seamless. Split a region into a place when profiling shows a loading problem or its session rules need independent servers. Each running server is an instance. For an isolated party reuse one destination place with a reserved server. Test [teleports](https://create.roblox.com/docs/projects/teleporting) in a published private test client, including failure and retry. No teleport is needed here.
* Keep source in Git. Build on one machine and test the same tag on another. Download SHA256SUMS.txt and compare the file with Get-FileHash. A GitHub release does not update Studio. Save a local backup of cloud edits first. Test new builds locally before updating the matching private place. Preserve the previous release for rollback. If checks fail, reopen the previous verified file and rerun them before restoring any cloud copy.
* Use [Team Create](https://create.roblox.com/docs/projects/collaboration) for intentional shared edits. Avoid simultaneous replacement of the same place. Defer [packages](https://create.roblox.com/docs/projects/assets/packages) until creator ownership is settled. Review package versions before updating maps.

From the repository root run the normal game build and verify.py first, then run `python -B bench/kit.py rojo` and `python -B bench/package.py` with Rojo 7.7.1. The [workflow](../.github/workflows/place.yml) pins the tools and publishes the three places, archive and manifest together.

Run `python -B tests/package.py` to test recovery. It changes loom anchoring, fish rack queries, desk touch, basin and lantern collision and adds an unintended object to the module in temporary copies. Each mismatch must name the file and leave the previous archive and checksums intact. Restoring the model must reproduce both files byte for byte. If packaging reports drift, keep your edits, update the source in `bench/courtyard.py`, `bench/kit.py` or `bench/Lantern.luau`, then rebuild both benches and the exports together.
