# Role brief — Story content agent

> **Historical brief:** the current target is Godot 4.8; see [`../../Documentation/StoryAgentBrief.md`](../../Documentation/StoryAgentBrief.md) for the active brief.

## Mission

Create original, replaceable story beats for the Walking Castle slice. The current Turkish story is temporary placeholder content; do not adapt an existing book, film, game, character, setting, or recognizable franchise.

## Deliverable

Return Markdown story cards plus proposed JSON-ready beat records that follow `ContentContract.md`. Each beat needs a stable `story.*` ID, dialogue localization key, concise objective key, optional `puzzle.*` reference, `initiallyUnlocked`, and explicit `prerequisiteEventIds`. Supply Turkish text for all new keys; keep text outside puzzle logic. Keep prerequisite chains understandable and never make flight mandatory.

## Quality bar

Write short, playable beats that make the next action clear. Include the beat's purpose, dialogue, objective, required puzzle/event IDs, and any continuity notes. Prefer independently integrable beats with stable references. Do not alter progression code or silently rename existing IDs; flag proposed migrations.

## Integration checklist

- Use original characters, names, places, and plot.
- Confirm every referenced puzzle and completion event exists or is explicitly proposed.
- Use an empty prerequisite array when a beat is a starting point; otherwise list every required event.
- Provide localization keys, not prose embedded in IDs or code.
- Review UI-length constraints and Turkish diacritics.
