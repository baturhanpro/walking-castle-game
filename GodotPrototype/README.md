# Walking Castle — Godot first chapter

The current prototype targets **Godot 4 + GDScript**. It uses the original stable-ID chapter JSON: five Turkish story beats, four quick deterministic merge puzzles, explicit completion events and rewards, saved progress/reset, and an optional automatic/manual castle flight route that never gates the story.

## Run

Open `GodotPrototype/project.godot` in Godot 4 and press **F5** (the main scene is configured), or run `scenes/main.tscn` directly with **F6**. The scene builds a responsive Control-based UI at runtime; no imported assets are required. Select a matching pair and choose **Seçilenleri birleştir** to advance. Progress is saved under `user://walking_castle_progress.json`; **İlerlemeyi sıfırla** restarts the first chapter. Flight assistance is saved separately under `user://walking_castle_flight.cfg`.

The default viewport is 390 × 844 portrait-first, but orientation is not locked. Story and puzzle sections stack on narrow screens; tablet landscape expands the viewport and places them side by side in a centered width-capped panel with 16 px phone gutters. The page scrolls on short/mobile displays, and the merge board uses two touch-sized columns on phones versus three on wider screens.

## Validation

The dependency-free GDScript smoke test covers the content contract, merge completion, four-step unlock order, out-of-order rejection, reload idempotency, reward total, and reset:

```powershell
$godot = 'C:\path\to\Godot_v4-stable_win64_console.exe'
& $godot --headless --path GodotPrototype --script res://tests/test_progression.gd
& $godot --headless --path GodotPrototype --script res://tests/test_ui_layout.gd
```

The headless editor import/parse check and a short launch of the main scene use:

```powershell
& $godot --headless --path GodotPrototype --editor --quit
& $godot --headless --path GodotPrototype --quit-after 3
```

Validated with portable Godot `4.8.stable.official.6b1d9928d`. The GDScript smoke test passed, the headless editor import/parse passed, and the main scene launched headlessly. Nothing was installed.
