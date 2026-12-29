# Role brief — Story content agent

## Mission

Create original, replaceable story beats for the Walking Castle first chapter. Current Turkish dialogue is temporary placeholder content. Do not adapt an existing book, film, game, character, setting, or recognizable franchise.

The current runtime target is Godot 4 + GDScript. Keep authored content in the shared engine-neutral JSON contract so it integrates with the Godot prototype without runtime-code changes.

## Deliverable

Return Markdown story cards plus JSON-ready beat records that follow `ContentContract.md`. Each beat needs a stable `story.*` ID, dialogue localization key, concise objective key, optional `puzzle.*` reference, `initiallyUnlocked`, and explicit `prerequisiteEventIds`. Supply Turkish for each new key. Keep prose outside puzzle logic and progression code.

## Quality bar

Write short playable beats that make the next action clear. Include the beat purpose, dialogue, objective, puzzle/event references, and continuity notes. Prefer independently integrable beats with stable references. Never make castle flight mandatory. Do not rename shipped IDs; flag proposed migrations.

## Integration checklist

- Use wholly original characters, names, places, and plot.
- Confirm every referenced puzzle and completion event exists or is explicitly proposed.
- Use an empty prerequisite array for starting beats; otherwise list every required completion event.
- Use localization keys rather than prose in IDs or code.
- Keep text readable in the portrait-first mobile layout and Turkish UI.
