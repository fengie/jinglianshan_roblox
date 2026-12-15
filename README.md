# Jinglianshan · The Last Lantern

[Download the Roblox Studio place](https://github.com/fengie/jinglianshan_roblox/releases/latest/download/Jinglianshan.rbxlx) · [Releases and checksums](https://github.com/fengie/jinglianshan_roblox/releases)

Open the downloaded place in [Roblox Studio](https://create.roblox.com/docs/studio/setup) and press **Play**. Use the on-screen prompts near the lanterns. Hold E on a keyboard. Walk toward the glow.

One flame buys a swift ascent, or enough light to cross the ridge. Listen for what the mountain has to say at the summit. Each player chooses independently. A fall returns you to the last checkpoint. Return at the summit to try the other route. Leaving ends the session. No purchases, saves or external assets.

This is an original Studio prototype. The download is an editable local place. No Roblox experience has been published. [Playtest checklist](PLAYTEST.md)

## Build

Use Python 3.11+, Rojo 7.7.1 and Luau 0.750. From this folder run:

```
luau tests/trial.luau
python -B tests/server.py
python -B build.py
python -B verify.py
```

The builder also accepts a path to the Rojo binary. Open `dist/Jinglianshan.rbxlx`. Edit the generator and Luau sources to keep the next build reproducible. The release workflow checks each pinned tool download, compiles every script, walks both routes and inspects the packaged place. If a build fails, keep the last working download and compare its tag to main before reporting results.
