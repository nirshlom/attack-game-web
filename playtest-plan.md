# Attack Game playtest and release plan

Write all suggestions, recommendations, and new or edited Markdown text in plain English. For game ideas, explain what happens today and what the player could do after the change. Use an example when it helps. Explain any technical term the reader needs.

The goal is a game a new player can learn, read under pressure, and want to replay. Use small releases so we can check whether a change actually improves that experience. The public desktop browser build is the baseline. The inventory handoff records a four-mission completion using repeated pauses. Record pause use whenever comparing difficulty across builds.

## Twice-daily review cycle

Keep the review moving while Nir handles Git merges. When a deployed change is verified, use that result to start the next playtest even if the local Git history is behind. If a step needs a decision or a merge, record what is waiting and continue any independent, approved work. Pause the whole workflow only when every available next step depends on the missing action.

Play encounters at normal speed by default. Use a planning pause only for a specific reason, such as checking what happens when Inventory opens during a reload. Record where the pause was used and why.

1. Read the current branch, remote status, [review queue](TODOs.txt), and Nir’s replies in the review chat. Assign each idea one permanent ID. When a run resumes or overlaps another, recheck the queue before editing or sending. Recover an existing entry by ID if delivery or Git sync was interrupted.
2. Apply decisions individually. Record the date and decision. For a decline, retain the idea and the reason given, or write “declined without a reason.” A request to revise keeps the same ID open. A clear approval releases only the described scope for implementation.
3. If the previous batch has open work, handle its decisions or continue its approved work. An unanswered proposal stays on standby indefinitely. Unchanged standby runs are silent. A blocked release keeps its place, with the specific failure and the next recovery action recorded once.
4. With the queue clear, play the current release. Record the build or pack, mission, starting state, input/device, route, use of Inventory, and result. Choose one player question before starting. Try a second route or replay the same encounter to find out whether the observation repeats. If the public game is unreachable, identify any local run as local. A source inspection alone cannot establish how the game feels.
5. Compare possible remedies. When the playtest supports two substantial changes, present both in the same run so Nir can decide on each independently. A run can also yield one proposal or none. Append each to the queue with evidence, benefit, proposed scope, effort, risk, and a test that could fail. Send the IDs and decisions requested to Nir in ChatGPT. Once sent, wait for review.

## Where to spend exploration time

Rotate these questions across sessions with a clear queue. They are research directions. A finding earns a place in the queue when it identifies a player problem worth solving.

| Player question | How to investigate it | Evidence to keep |
| --- | --- | --- |
| Can a new player read the first encounter? | Start The Nest in a fresh test profile. Watch the first movement, first incoming hit and first reload at normal speed. Repeat in a smaller window. | Which figure, threat or instruction was missed, at what size and at what moment? |
| Does the scenery help players choose a route? | Approach an Outpost shelter from two directions. Try what its doorway suggests. Compare the reward for the detour with the direct route. | Record the exact landmark, expected interaction, actual result and whether the route still serves the objective. |
| Does each mission teach something that carries into the next? | Alternate first-run and returning-player sessions. Replay a later courtyard, follow the east gate or beacon, and retry after failure. | Record where the next action became unclear, time spent searching and whether retry or reload preserved the expected unlock. |
| Would touch controls make this encounter playable? | Test the current build at phone dimensions. When available use a real touch device for movement, aiming and menus. Record the device used. | Distinguish layout issues from input limitations. Identify the first action a player cannot complete and a small prototype to test it. |
| Would different art, feedback or audio help the player act? | Identify one missed event. Compare a change in silhouette, contrast, animation or sound against the same busy scene. For an approved asset, examine it at actual gameplay size. | Record what became easier to recognize. For external art keep its source, license and attribution. For original or generated art retain its provenance. |
| Is the public build ready for a new player to keep playing? | Try a fresh browser load, a returning session, window resize, replay, and the next unlock. Revisit later missions after systemic changes. | Record browser/device, load or transition failures, visible stutter and lost progress. Distinguish measured timing from impressions. |

Prioritize changes players can feel during a mission. Play the same encounter two ways and record where the routes, objectives, enemy behavior or equipment choices produce different outcomes, or where they play out the same. Seek opportunities for a new objective, a distinct encounter, a meaningful trade-off or a reason to replay. For example, could an optional objective change how the next courtyard plays? For each proposal, describe the decision the player would gain and how a playtest would show that it matters. A larger idea can start with one complete encounter. Standalone wording and cosmetic polish belong in a review batch only when evidence shows they materially affect play.

## From approval to a verified release

1. Reproduce the starting behavior and translate the approved entry into observable pass/fail checks. Record “In progress” on that entry. Preserve unrelated working-tree edits.
2. Make the change in a Git-tracked Godot project. The editable project is now in `godot_alpha/` in this checkout alongside its public export. Use that copy for new work. Keep generated caches and private playtest builds outside Pages.
3. Check the Godot project starts cleanly and exercise the change through normal controls. Test the acceptance criteria, a failure or retry path, and adjacent mechanics such as inventory, mission state and unlocks. Test the exported Web build in a browser. Use a full campaign pass for changes shared across missions. Record actual outcomes and any untested platform.
4. Publish the matching export using the project's release workflow. Run this checkout’s `scripts/export_web.py` to copy only generated export files. The older parent-workspace script deletes files and exports the older source. Inspect the staged changes. Keep each approved change traceable through its own commit and push, including corresponding tests and export revisions.
5. Open the deployed Pages build and confirm that it loaded the expected pack. Repeat the defining acceptance check on the live game and verify an adjacent existing flow. A failed test, push or live check stays open with the evidence and retry point. On success, mark the item “Verified”, record source/export commit references, test outcomes and live game link, sync the queue, and send the result to the review chat. That closes the item.
