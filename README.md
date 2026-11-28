# Attack — Campaign Preview

[Play Attack in your desktop browser](https://nirshlom.github.io/attack-game-web/). Start with **The Nest**. Completing it unlocks **The Outpost**, a four-enemy mission with visible mines. Progress is stored in the browser when local storage is available.

This is the public, Git-versioned reviewer build: [github.com/nirshlom/attack-game-web](https://github.com/nirshlom/attack-game-web). Each published update should be generated from the Godot project, committed, and pushed with `scripts/sync_web_build.sh` in the parent workspace.

Open the published site in a desktop browser. Controls:

- `WASD` or arrow keys: move Jack
- Mouse: aim
- Left mouse button: fire
- `G`: throw a grenade
- `R`: reload or restart after the stage ends
- `Esc`: open Mission Select during play
- Arrow keys and `Enter`: choose a menu action

For review, try advancing from the mission-complete screen, replaying a mission, and reopening the game in the same browser to check the unlock.
