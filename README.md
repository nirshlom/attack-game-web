# Attack — Stage 2 Web Build

This repository contains the browser build of the Attack Stage 2 alpha.

This is the public, Git-versioned reviewer build: [github.com/nirshlom/attack-game-web](https://github.com/nirshlom/attack-game-web). Each published update should be generated from the Godot project, committed, and pushed with `scripts/sync_web_build.sh` in the parent workspace.

Open the published site in a desktop browser. Controls:

- `WASD` or arrow keys: move Jack
- Mouse: aim
- Left mouse button: fire
- `G`: throw a grenade
- `R`: reload or restart after the stage ends

The current build has four enemy fighters, visible proximity mines, a larger outpost, shelters, and stylized human figures. The game currently uses keyboard and mouse controls; mobile touch controls are not yet implemented.
