# Shared content and integration contract

> **Historical Unity-specific copy:** the authoritative engine-neutral contract for the current Godot 4.8 prototype is [`../../Documentation/ContentContract.md`](../../Documentation/ContentContract.md).

## Stable data contract

Runtime content is JSON with wrapper arrays so Unity `JsonUtility` can load it. IDs are case-sensitive, globally stable within their namespace, and must not be reused for a different meaning:

- Story beats: `story.*`
- Puzzles: `puzzle.*`
- Completion events: `event.*`
- Items: `item.*`
- Rewards/currencies: `reward.*`
- Localization: descriptive dot-separated keys

Each story beat declares `id`, `initiallyUnlocked`, `dialogueKey`, `objectiveKey`, `puzzleId` (empty when none), and `prerequisiteEventIds` (always an array; all listed events are required). A puzzle declares `id`, `prerequisiteStoryBeatId`, a unique stable `completionEventId`, `goalItemId`, deterministic `initialBoardItemIds` and `mergeRules`, localization keys, and an explicit `reward` (`currencyId`, nonnegative `amount`). Empty board cells are `""`. Merge rules are unordered pairs; the same pair always has the same result.

The story/puzzle relation is data-only: a story beat can reference a puzzle, while each puzzle names its prerequisite beat. Do not put narrative copy in a puzzle rule or progression code. Text is stored by locale in localization catalogs; Turkish is the current locale and `en` is reserved as a supported addition point.

## Event and progression boundary

1. `MergePuzzleSession` mutates its deterministic board and emits `PuzzleCompletionEvent` once when the configured goal item appears.
2. It does not grant rewards, unlock story, or save progression.
3. `ProgressionService.ApplyCompletionEvent` checks event/puzzle identity and the prerequisite story beat, records the stable event ID, marks the puzzle complete, grants its configured reward, then unlocks beats whose full event prerequisite list is satisfied.
4. Reapplying a processed event returns `false` and cannot grant a second reward. The Unity adapter persists the state in PlayerPrefs; reset initializes the original starting beat again.

Content authors may add story beats, puzzles, localization entries, merge rules, and reward definitions without editing progression logic. Keep completion event IDs unique. Do not rename shipped IDs without a migration. Validate all cross-references before integrating content. An optional flight feature must never be included in a story/puzzle prerequisite chain.

## Current sample flow

The sample first chapter has four ordered puzzles: `puzzle.resonance-shards` unlocks `story.lantern-bridge` and `puzzle.lantern-wick`; that unlocks `story.cloud-observatory` and `puzzle.starglass-signal`; that unlocks `story.sky-garden` and `puzzle.seed-vessel`; the final completion unlocks `story.first-light`. Each board takes one matching pair to solve. Rewards are configured per puzzle and each event is processed once.

## Localization

Add entries with stable keys and locale fields (`tr`, `en`, then additional locale codes as needed). Content definitions store keys, not translated prose. Missing translations should be caught during content review; the prototype displays the key rather than silently replacing missing content.
