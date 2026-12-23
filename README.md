# Liberty Park

A 3D game set in Liberty Park, Salt Lake City, on a Sunday afternoon in July 2000. Made in Godot 4.8 with GDScript.

- Open this folder in Godot 4.8 and press F5 to play. Controls are on the title screen; `README.txt` ships with the downloads.
- `scripts/`, `shaders/`, `assets/`: the game.
- `tools_dev/`: scripted play tests. Example: `godot --headless --path . -- --play --only=walk,ferris,boat,bongo`
- `asset_tools/`: the scripts that made the people, trees, map, sounds and animals. Their paths point at the machine they ran on (`/home/user/...`) and need editing before you rerun them.
- `docs/SOURCES.md`: where everything came from, the licenses, and what to check before a Steam release.
- Setting `Game.trip` between 0 and 1 is the hook for the trip, which is not built yet.
