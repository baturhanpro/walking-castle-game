# Shared content and integration contract

This contract is engine-neutral. Runtime content is UTF-8 JSON with wrapper arrays, loaded by Godot 4 in the current prototype. The Story, Puzzle, and Art/Graphics roles work independently against these stable references; no role needs to alter progression code for new content.

## Stable IDs and schema

IDs are case-sensitive, stable, and must never be reused for a different meaning:

- Story beats: `story.*`
- Puzzles: `puzzle.*`
- Completion events: `event.*`
- Items: `item.*`
- Rewards/currencies: `reward.*`
- Localization: descriptive dot-separated keys

Each story beat declares `id`, `initiallyUnlocked`, `dialogueKey`, `objectiveKey`, `puzzleId` (empty when none), and `prerequisiteEventIds` (always an array; all listed events are required). A puzzle declares `id`, `prerequisiteStoryBeatId`, a unique stable `completionEventId`, `goalItemId`, deterministic `initialBoardItemIds` and `mergeRules`, localization keys, and an explicit `reward` (`currencyId`, nonnegative `amount`). Empty board cells are `""`. Merge rules are unordered pairs; the same pair always has the same result.

Story prose belongs in locale catalogs, never in puzzle rules or progression code. Turkish is the initial locale; localization entries may add `en` and other locale-code properties without changing IDs. Content must keep all cross-references resolvable.

## Event and progression boundary

1. The merge-puzzle session applies a deterministic merge and emits one `PuzzleCompletionEvent` using the configured event and puzzle IDs when the goal item appears.
2. Puzzle logic emits completion only; it does not unlock story, grant rewards, or save progression.
3. The progression service checks event/puzzle identity and the prerequisite story beat, records the stable event ID, marks the puzzle complete, grants its configured reward, then unlocks beats whose full event prerequisite list is satisfied.
4. Reapplying a processed event returns `false` and cannot grant another reward. The Godot adapter saves state under `user://`; reset restores the configured initial story beat and clears earned progress.

Content authors may add story beats, puzzles, localization entries, merge rules, and reward definitions without editing progression logic. Do not rename shipped IDs without a migration. Validate all references before integrating content. Castle flight, automatic or manual, must never appear in a story or puzzle prerequisite chain.

## Current sample flow

The first chapter has four ordered puzzles: `puzzle.resonance-shards` unlocks `story.lantern-bridge` and `puzzle.lantern-wick`; that unlocks `story.cloud-observatory` and `puzzle.starglass-signal`; that unlocks `story.sky-garden` and `puzzle.seed-vessel`; final completion unlocks `story.first-light`. Each board takes one matching pair to solve. Rewards are configured per puzzle and each event is processed once.

## Localization

Add stable keys with Turkish text and optional locale fields. Definitions store keys, not translated prose. Missing keys/references must be caught during content validation; the prototype displays the key rather than silently hiding missing content.
