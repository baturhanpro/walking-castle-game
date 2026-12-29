# Walking Castle — historical Unity prototype

> **Historical/reference only:** this Unity + C# prototype predates the current Godot 4.8 + GDScript implementation. The current entry point is [`../GodotPrototype`](../GodotPrototype/README.md), with current product notes and agent briefs in [`../Documentation`](../Documentation/README.md). This folder is retained for reference and is not the current game target.

An additive Unity + C# prototype for a mobile-first story-and-merge loop.

## Run this historical reference

For historical review only, open this folder in Unity 2022.3 LTS or newer, create or open any scene (an empty scene is fine), and press **Play**. A runtime bootstrap creates the UI; no scene wiring or imported art is required.

The UI uses Unity's immediate-mode GUI so this proof can be inspected without prefabs or external assets. It is touch-friendly, uses a portrait-first centered panel, and adapts to wider landscape screens. The optional flight route can advance on autopilot or by hand and is independent of story completion.

## Structure

- `Assets/Scripts/Runtime/` — content models, deterministic merge rules, event-based/idempotent progression, and the runtime UI.
- `Assets/Resources/Content/` — stable-ID story, puzzle, and localization JSON.
- `Assets/Tests/Editor/` — focused Unity Test Framework tests for merge completion and progression.
- `Documentation/` — product/architecture notes, content contract, and actionable Story, Puzzle, and Art/Graphics agent briefs.

The merge engine emits a completion event only. `ProgressionService` separately validates and applies that event, persists its processed ID, unlocks eligible beats, and grants the configured reward once. Story prose is referenced only by localization keys; puzzle logic contains no story text.

## Historical validation status

At the time this historical reference was validated, Unity and a .NET SDK were unavailable, so the Unity editor/test runner could not be executed. The C# merge/progression classes were compiled and smoke-tested through the available PowerShell runtime; JSON and cross-reference checks also passed. See `Documentation/ContentContract.md` for the original Unity-specific contract.
