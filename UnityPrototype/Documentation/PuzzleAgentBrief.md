# Role brief — Puzzle content agent

> **Historical brief:** the current target is Godot 4.8; see [`../../Documentation/PuzzleAgentBrief.md`](../../Documentation/PuzzleAgentBrief.md) for the active brief.

## Mission

Design small deterministic merge puzzles that support story beats without embedding or controlling story prose/progression. A tester should understand the objective quickly and solve early puzzles quickly.

## Deliverable

Return Markdown puzzle cards and JSON-ready records following `ContentContract.md`: stable `puzzle.*` ID, title/instruction localization keys, `prerequisiteStoryBeatId`, unique stable `completionEventId`, `goalItemId`, initial board cells, unordered merge rules, and an explicit configured reward. Include Turkish copy for new keys and a short solution path.

## Quality bar

Puzzle rules must be deterministic and testable. Each puzzle declares a reachable goal and does not require random drops, paid items, or an external flight task. Puzzle code emits completion only; `ProgressionService` owns unlock/reward application. Do not hard-code story dialogue, reward side effects, or progression decisions into puzzle logic.

## Integration checklist

- Confirm IDs and references against the shared contract.
- Keep board size and solve path appropriate to the requested difficulty.
- Include at least one invalid/edge state to test when the implementation changes.
- Keep event IDs stable across content revisions; do not reuse a retired ID.
- Explain any proposed new mechanic before assuming it needs runtime code.
