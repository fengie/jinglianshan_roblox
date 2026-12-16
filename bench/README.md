# Component lab

Open the shared CheckBench place in Studio or use **CheckBench.rbxlx** from [one release](https://github.com/fengie/jinglianshan_roblox/releases). Press F5. Expect a green PASS for independent lights, reset, pivots and bridge alignment. A missing banner is a failure.

At spawn select **Walk bridge and return** and leave movement controls idle. The avatar must walk over both decks in order to the far court and back. Look for **Walked both decks out and back**. If interrupted, return to spawn and retry. Stop with Shift+F5 and play again to check recovery. For a failure test in a disposable local copy, disable CanCollide on BridgeEnd > Deck. Alignment should still pass and the walk should fail. Reopen the unmodified place and repeat.

For [Server & Clients](https://create.roblox.com/docs/studio/testing-modes), set the count to **2** and wait for both players to appear. Start the upper avatar first if they stack. Leave the other idle. Check that the walker returns in its own lane and the idle player's result stays unchanged. Switch players and repeat, then select **Walk again**. Solo uses the center. Separate lanes apply only to two players.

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

Run `python -B tests/package.py` to test recovery. It changes a lantern collision and adds an unintended object to the module in temporary copies. Each mismatch must name the file and leave the previous archive and checksums intact. Restoring the model must reproduce both files byte for byte. If packaging reports drift, keep your edits, update the source in `bench/kit.py` or `bench/Lantern.luau`, then rebuild both benches and the exports together.
