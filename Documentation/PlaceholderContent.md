# Temporary first chapter

These original Turkish placeholders prove content integration. Replace prose and puzzle content independently while preserving the stable IDs and the shared contract.

The short chain is:

1. `story.windward-gate` — Ekin discovers matching echo shards at the Windward Gate. Merge two `item.echo-shard` pieces into `item.moon-key`; emit `event.puzzle.resonance-shards.completed`; reward 3 `reward.moon-coins`.
2. `story.lantern-bridge` — The Moon Key reveals the bridge. Merge two `item.wick` pieces into `item.lantern`; emit `event.puzzle.lantern-wick.completed`; reward 2 moon coins.
3. `story.cloud-observatory` — Ekin reaches the cloud observatory. Merge two `item.starglass` pieces into `item.star-signal`; emit `event.puzzle.starglass-signal.completed`; reward 4 moon coins.
4. `story.sky-garden` — The star signal wakes the cloud garden. Merge two `item.cloud-seed` pieces into `item.sky-bloom`; emit `event.puzzle.seed-vessel.completed`; reward 5 moon coins.
5. `story.first-light` — The first flower blooms; the chapter ends with new roads ahead.

Each puzzle is solved with one matching pair. Its data record declares the prerequisite story beat and reward; the preceding stable event unlocks the next story beat. Full dialogue, objective and puzzle instruction text live in `GodotPrototype/data/localization-tr.json`.
