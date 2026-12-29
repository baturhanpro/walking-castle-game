# Product and architecture notes

> **Historical Unity reference:** current product and architecture notes for the Godot 4.8 prototype live in [`../../Documentation/ProductAndArchitecture.md`](../../Documentation/ProductAndArchitecture.md).

## Slice goal

Prove a small, understandable first chapter: read original placeholder story beats, solve four quick deterministic merge puzzles, receive configured rewards, and unlock each next beat in sequence. Content must be replaceable by future Story and Puzzle contributors without rewriting progression code.

## Experience

- Mobile-first portrait presentation with touch-sized controls; wider tablet landscape screens use a centered responsive panel. No orientation lock.
- Puzzle merge is the dependable primary loop and the only gate in this slice.
- Castle flight remains an optional play layer. An automatic-flight assistance toggle is visible and saved separately; an independent looping route can also be advanced manually. Flight never affects story eligibility.
- Turkish is the initial UI and content language. Stable localization keys keep future locales independent from logic.
- Reset clears progression and restores the initial story beat and puzzle board.

## Runtime flow

`VerticalSliceBootstrap` loads and validates JSON, creates the next incomplete `MergePuzzleSession` whose story prerequisite is unlocked, and supplies an `IProgressStore` to `ProgressionService`. The puzzle emits a stable completion event; progression validates and applies it exactly once. Content-defined event prerequisites unlock each subsequent story beat and puzzle. The small optional flight route runs independently from story progression. The Unity UI is intentionally asset-free immediate-mode UI for quick inspection; future production UI/art can replace the view without changing content or progression services.

## Scope and non-goals

The story and art direction here are original temporary placeholders. This is not a full flight controller, production UI, save migration system, or content-authoring tool. No existing HTML demo or repository content is treated as the game or overwritten.
