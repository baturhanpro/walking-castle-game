# Product and architecture notes

## Slice goal

Demonstrate a small, understandable first chapter: read original placeholder story beats, solve four quick deterministic merge puzzles, earn configured rewards, and unlock each next beat in sequence. Content must be replaceable by Story and Puzzle contributors without rewriting progression code.

## Experience

- Godot 4 + GDScript is the current prototype target. The earlier Unity implementation is retained separately as reference and is not migrated over or deleted.
- Mobile-first portrait layout with touch-sized controls; wider tablet landscape screens use a centered responsive panel and vertical scrolling. Do not hard-lock orientation.
- Merge is the dependable primary loop and only progression gate.
- Castle flight remains available as an optional play layer. Manual route progression and saved automatic-flight assistance are independent of story eligibility.
- Turkish is the initial UI/content language, organized by localization keys for future languages.
- Reset clears chapter progression and restores the initial beat and puzzle.

## Runtime flow

Godot loads the stable-ID JSON catalogs, validates references, and creates a deterministic merge session for the next incomplete puzzle whose prerequisite story beat is unlocked. The puzzle emits its configured completion event once. Progression separately validates/applies that event, persists the processed ID, grants the configured reward, and unlocks eligible beats. The optional flight control never participates in this flow.

The view is built from native Godot Controls with a portrait-first responsive center panel, tablet-friendly width cap, and scrolling for compact screens. It is kept independent of story/puzzle data and progression.

## Scope

Story and visual design are wholly original temporary placeholders. This is not a full flight simulator, production art pass, content-authoring tool, or save migration system. No existing demo or historic Unity work is removed.
