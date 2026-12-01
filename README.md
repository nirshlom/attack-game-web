# Attack — Campaign Preview

[Play Attack in your desktop browser](https://nirshlom.github.io/attack-game-web/). Clear **The Nest** and **The Outpost** to unlock **Relay Yard** (13 enemies across groups of 4, 4, and 5), then **Last Signal** (5 enemies in each courtyard, 15 total). In the later missions, clear each area and walk onto the marked east gate. Reach the beacon in the final courtyard to complete the campaign. Mission unlocks are stored in the browser when local storage is available.

This is the public, Git-versioned reviewer build: [github.com/nirshlom/attack-game-web](https://github.com/nirshlom/attack-game-web). The editable Godot project is in `godot_alpha/` in this checkout. Run `python3 scripts/export_web.py` from the repo root with Godot 4.7.2 and its Web templates installed. It refreshes the export while preserving the source and review queue. Run the shelter regression with `godot --headless --path godot_alpha --script "$PWD/tests/outpost_shelter.gd"`. Commit the tested source and matching export together, push, then verify the published game.

Open the published site in a desktop browser. Controls:

- `WASD` or arrow keys: move Jack
- Mouse: aim
- Left mouse button: fire
- `G`: throw a grenade
- `R`: reload or restart after the stage ends
- `E`: enter the marked lower-right shelter in The Outpost, use a medkit, collect the Arc Driver, or leave at the exit. Supplies refresh on a new mission attempt.
- `Esc`: open Mission Select during play
- `I` or the **Inventory** button: pause and choose the Pistol, Pulse Caster, or Prism Blaster. After finding the Arc Driver, it appears in slot `4`. Click an available card or press its number while the board is open to equip and resume.
- Arrow keys and `Enter`: choose a menu action

For review, try advancing from the mission-complete screen, replaying a mission, and reopening the game in the same browser to check the unlock.
