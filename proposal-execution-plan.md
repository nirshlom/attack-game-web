# Attack Game execution plan

**Status: Waiting for Nir to approve the plan.** Approving this plan starts proposal 01, the Outpost palette. Each subsequent proposal has its own review and approval. The numbers below refer to the [24 design proposals](game-ideas-for-kids.md). AG-005 remains declined.

## How each approval works

1. **Work on one proposal.** The lead records the proposal number, the relevant AG queue ID and Nir's approval in the [review queue](TODOs.txt). Reuse an existing matching entry or assign the next free AG ID. Other proposals stay on the roadmap. Scheduled runs follow the same decision record.
2. **Build one reviewable change.** Work in a clean Git worktree on a branch such as `proposal/01-outpost-palette`, based on the latest approved and merged version. Preserve local work in the shared checkout. The implementation and resource agents work only on the active proposal.
3. **Test the candidate.** Independent QA checks the editable Godot project and the matching browser export. It records the build, device, input, result, any pauses and any limits. The team fixes a failed check on the same branch and retests before handing it over.
4. **Notify Nir here and stop.** Give the proposal number, a plain-English summary, branch and commit, a playable candidate or instructions to open the exact export, and the QA result. Include a before-and-after image for art, or a short clip for movement. Name the next proposal. Ask for an explicit decision, for example **“Approve 01 and start 02,” “Revise 01,”** or **“Approve 01 and hold.”** While waiting, all agents stop work on this roadmap.
5. **Release the reviewed version.** On acceptance, the deployment agent hands the reviewed commit to Nir for the merge, following the project's existing Git workflow. After merge, it verifies the published GitHub Pages pack and repeats the defining check on the live game. Start the next proposal only after that verification and Nir's go-ahead for it. A request for changes reopens the same branch and triggers a fresh review. A decline or failed release leaves the next item on hold for direction.

## Who does what

| Role | Responsibility for the active proposal |
| --- | --- |
| Lead | Own the queue, scope, approval and handoff. Assign agents and resolve overlapping work. Send one review message to Nir. |
| Resource sub-agent | Identify reusable Godot art, code and tests. For new art or sound, record its source and license. Arrange the required browser or device checks, flag missing access early and compare pack size and play performance against the baseline when assets grow. |
| Implementation sub-agent | Make the agreed change in the tracked Godot source, using the resource agent's findings. Add a focused regression test when an existing test would miss a likely failure. |
| QA sub-agent | Test the candidate independently, including one failure or retry path and nearby features that might break. Distinguish observations on a real device from desktop simulation. Report any child feedback separately from technical results. |
| Deployment sub-agent | Own the export and Git handoff. Use this checkout's `scripts/export_web.py`. Check the diff, package the source, relevant tests, assets and matching export in the proposal commit, and push the review branch. After Nir merges, verify the live release. If it fails, report the affected commit and prepare a targeted fix or revert for review. |

Only the implementation agent edits gameplay source. The deployment agent owns generated export files. QA and resource work can run alongside development on the current item. For shared changes, QA runs the four-mission campaign, including saved unlocks and the Outpost supply-room round trip. Use the [existing playtest and release plan](playtest-plan.md) for the project checks.

## Delivery order and acceptance checks

Each row is one implementation, one review message and one stop. The first eight rows follow the proposed starting order across graphics, difficulty and mobile. Related changes build on the last accepted version, so Nir can judge both the individual change and the combined result.

| Order | Idea | First delivery and what QA will check |
| --- | --- | --- |
| 1 | **01 · Consistent colors** | Capture the existing Outpost at spawn, then change the grass, buildings, Jack's shoulder patch, hazard stripes and usable-door symbol. Compare the same view at 1280×720 and 900×600. Check that the door symbol predicts which shelter opens and that the hazard markings stay visible beside it. |
| 2 | **02 · Character shapes** | Give Jack and guards distinct bodies, clothing and equipment. Compare them at playing size in color and grayscale, facing several directions. Check that the visible body fits the space it can move through. |
| 3 | **03 · Feet and aim** | Animate standing, walking and side-stepping independently of aim. Record Jack moving left while aiming right, then stopping and turning. Check that his feet stop, his aim follows the pointer and movement speed stays consistent. |
| 4 | **05 · Solid-looking obstacles** | Give Outpost cover clear tops, sides and contact shadows. Trace a route from spawn to Supplies using a still image, then walk it. Compare the same yard with the original to review all four visual changes together. |
| 5 | **08 · Difficulty choice** | Add Relaxed, Standard and Challenge, starting the comparison in The Nest. Check attack spacing and how many guards act at once on each setting. Test existing saves, mission unlocks and changing pace between attempts. |
| 6 | **11 · First-shot warning** | Show a guard preparing its first shot, with more warning on Relaxed. Compare encounters from the same starting spot. Verify the cue appears before the shot and that breaking line of sight works during the warning. |
| 7 | **18 · Phone controls** | Deliver touch movement, aim, fire, actions, menus, inventory, pause and retry. First demonstrate The Nest through the Outpost unlock using only a phone. Then check interaction, later gates and the final beacon by touch across the campaign. Test releasing both thumbs and switching away from the browser. |
| 8 | **19 · Small-screen layout** | Adapt the status bar, view and button placement. On a small landscape phone, check both thumb areas, screen cutouts and approaching hazards. Repeat the Nest-to-Outpost route with the accepted controls and compare desktop layout. |
| 9 | **04 · Distinct environments** | Dress Cable Depot and Generator Court with recognizable machinery, materials and landmarks. Compare screenshots with titles hidden. Walk both main routes and inspect sightlines around the new art. |
| 10 | **06 · Moving scenery** | Add the swaying cable, workshop fan and leaves. Check them with Jack standing still and in a busy encounter. Compare frame times on the same device before and after, and check that moving scenery cannot hide a warning. |
| 11 | **07 · Hit feedback** | Give walls, metal and guards distinct reactions. Try each at the same distance. Check that a blocked shot shows its effect on the obstacle and that a hit on a guard gives only one response. |
| 12 | **10 · Guard patrols** | Give one Outpost guard a repeating route with visible stops and turns. Watch two laps, interrupt the route and retry the mission. Check for stuck movement near crates. |
| 13 | **09 · Gradual pressure** | Stage the first Relay Yard encounter in two pairs. Cross the arrival trigger, walk back over it and retry. The second pair should arrive once, and the exit should open only when the encounter is complete. |
| 14 | **12 · Dodgeable mines** | Add the raised lid, warning ring and delay. Compare stepping out with staying inside. Check one burst per mine, the damage boundary and reset on retry. |
| 15 | **13 · Depot trolley** | Build a crossing with a visible barrier, bell and alternate path. Test waiting, crossing behind the trolley, taking the detour, and pausing during a pass. Check its warning from both approaches. |
| 16 | **14 · Conveyor belt** | Move boxes and Jack along a marked belt in Generator Court. Step on, walk against it and step off at both edges. Check the landing, wall collisions and pause/resume. |
| 17 | **15 · Defeat tips** | Match one short tip to the recorded cause of defeat. Test different final hits, use Retry, then lose a different way. Check the new tip and one-press retry. |
| 18 | **16 · Visible gates** | Animate the gate opening and mark the route once a courtyard is clear. Test the locked state, final guard, section transition and last beacon. Check that the marker points to the correct destination. |
| 19 | **17 · Reload progress** | Show progress by the aim point and play a completion click. Test manual and empty-ammo reloads, inventory pauses and switching gear. The arc must agree with the moment firing becomes available. |
| 20 | **20 · Touch layout choices** | Add handedness, button sizes and a working preview. Move and interact in each layout, save it and reopen the game. Check for overlapping buttons on the smallest tested phone. |
| 21 | **21 · One-handed keyboard play** | Add keyboard aiming, target cycling and remapping. With the mouse set aside, choose a mission, switch targets, enter Supplies, use inventory and retry. Check that the selected target stays clear when a guard disappears. |
| 22 | **22 · Larger text** | Enlarge mission prompts, inventory cards and menu labels. Open the longest courtyard label and supply prompt on a small screen. Check wrapping, focus and button reach at both text sizes. |
| 23 | **23 · Steady screen** | Add a setting to suppress shake and soften bursts. Compare firing, mine warnings, blasts and damage with the setting on and off. Check that all danger cues remain readable in steady mode. |
| 24 | **24 · Visible sound cues** | Audit important sounds in the accepted build, including the trolley, gate and reload. Play the associated encounters muted and identify each event from its visible cue. Finish with a desktop and touch campaign check. |

## Evidence for the first review

For **01**, Nir receives two matched Outpost screenshots, the exact Git revision and a brief report on the markings, both shelter doors and a small-window check. An optional child-facing check is to show the revised yard at playing size and ask, “Where are you? What looks dangerous? Which door can you use?” Record what the child points to before offering a hint. Later reviews can use the same approach for movement, warning time and thumb reach. If a child or a physical phone was unavailable, say exactly which check is still open.
