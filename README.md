# Attack — Campaign Preview

[Play Attack in your desktop browser](https://nirshlom.github.io/attack-game-web/). Clear **The Nest** and **The Outpost** to unlock **Relay Yard** (13 enemies across groups of 4, 4, and 5), then **Last Signal** (5 enemies in each courtyard, 15 total). In the later missions, clear each area and walk onto the marked east gate. Reach the beacon in the final courtyard to complete the campaign. Mission unlocks are stored in the browser when local storage is available.

This is the public, Git-versioned reviewer build: [github.com/nirshlom/attack-game-web](https://github.com/nirshlom/attack-game-web). Each published update should be generated from the Godot project, committed, and pushed with `scripts/sync_web_build.sh` in the parent workspace.

Open the published site in a desktop browser. Controls:

- `WASD` or arrow keys: move Jack
- Mouse: aim
- Left mouse button: fire
- `G`: throw a grenade
- `R`: reload or restart after the stage ends
- `Esc`: open Mission Select during play
- `I` or the **Inventory** button: pause and choose the Pistol, Pulse Caster, or Prism Blaster. Click a card or press `1`, `2`, or `3` while the board is open to equip and resume.
- Arrow keys and `Enter`: choose a menu action

For review, try advancing from the mission-complete screen, replaying a mission, and reopening the game in the same browser to check the unlock.
