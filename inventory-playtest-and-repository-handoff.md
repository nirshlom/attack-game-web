# Inventory playtest and repository handoff

## What the playtest showed

In public release `78b85b9`, Codex completed all four missions in order: The Nest, The Outpost, Relay Yard, and Last Signal. Repeated use of Inventory was part of that run. Opening it with `I` or the HUD button froze the mission, so Codex could inspect the battlefield, choose a weapon, resume briefly, and open Inventory again. There was no cooldown or limit on how often it could pause.

The main takeaway is that the campaign was beatable **with repeated planning pauses**. Whether Codex can finish the same campaign with combat running continuously is still an open playtest question. The pause was useful for testing later missions, but it also gave public players unlimited time to make decisions under pressure.

The in-mission `Esc` menu exposed the same issue. Both Inventory and Mission Select take the game out of the `playing` state, and the game currently advances the mission only while that state is active. Changing Inventory alone would leave a second way to pause combat.

## Proposed behavior

| Context | Intended behavior |
| --- | --- |
| Public build, Inventory open | Combat continues at normal speed. The battlefield stays visible while the player chooses a weapon. Show “Choose a weapon · Combat continues.” |
| Public build, `Esc` menu open during a mission | Combat continues. Resume returns to the current state of the mission. The initial mission picker and post-mission screens stay idle. |
| Private Codex playtest build, Inventory open | Freeze the simulation at the exact instant Inventory opens. Allow repeated pauses without a cooldown and resume from the same instant. |

Use one gameplay implementation and a separate Godot Web export preset for the private playtest. Keep its output outside the directories published to GitHub Pages. The public build should have no URL parameter or hidden control that enables the pause.

## What to verify

- **Time and input:** Open and close Inventory repeatedly with a projectile in flight. In the public build, the projectile should keep moving and be able to hit Jack. Selecting a weapon should equip it once, and the same click should never fire it. Check both `I` and the HUD button, then test the in-mission `Esc` menu.
- **Mission outcomes:** If Jack dies, completes an objective, or reaches a section transition with a menu open, the game should process that outcome once. An old Equip or Resume action must not reopen the previous encounter.
- **Private playtest:** Open Inventory during a reload with a projectile in flight. Confirm that positions, HP, and reload time stay fixed across repeated pauses. Then play all four missions in the private build and verify the “CAMPAIGN COMPLETE” screen.

## Repository setup and status

We connected a new Codex chat to the existing `attack-game-web/` checkout on the Mac. The chat verified write access by creating, reading, and removing a temporary file. At handoff, the working tree was clean on `main`, tracking `origin/main`.

One detail matters for the next change: `attack-game-web/` contains the published web export. The editable Godot source is in the parent `attack_game/` workspace, including `godot_alpha/main.gd`. The parent had no Git metadata when inspected. The new chat verified write access to the web checkout only. To keep gameplay changes under version control, the Godot source also needs a Git-tracked home.

The completed playthrough described above used the existing public release. The live-menu change, private export, acceptance checks, and publication of an updated build remain pending.
