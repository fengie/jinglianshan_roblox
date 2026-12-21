# Inside the gallery

Open **Jinglianshan.rbxlx** and press Play. In Browse kit choose Bridge span or Bridge end, then **Bridge checks**. Walk the two decks and return. Inspect a prop, change groups and close the viewer. Use **To gate** to exit. Revisit after respawn. With two local players leave one inspecting, walk the other over both decks and swap roles. Check for contact or displacement. The lantern test switches detached copies so the exhibits stay unchanged.

In Edit, duplicate a complete model from Workspace → Exhibits or [Kit](CONSTRUCTION.md). Keep its Origin and PrimaryPart together. To export just one model use `python -B bench/design.py WindBell --out WindBell.rbxmx` with Rojo on PATH. Import the model into the gallery.

Run `python -B build.py`, `python -B verify.py`, `python -B bench/package.py`, `python -B tests/package.py` and `python -B tests/kunlun.py` from the repository root. The release contains one gallery and its checksum. Preserve previous work outside dist before rebuilding. Restore the last verified gallery if inspection fails.
