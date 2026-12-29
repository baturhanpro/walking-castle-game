# Walking Castle

**Current prototype: Godot 4.8 + GDScript.** The playable project is in [`GodotPrototype`](GodotPrototype/README.md): an original Turkish first chapter with five story beats, four quick merge puzzles, stable completion events, one-time rewards, saved progression/reset, and optional manual or assisted castle flight that never gates the story.

The interface is portrait-first, touch-friendly, and adapts to tablet landscape without locking orientation. It is built with native Godot Controls and needs no imported assets.

## Run

Open `GodotPrototype/project.godot` in Godot 4 and press **F5**. From the repository root, run the content/progression smoke test with your Godot 4 console executable:

```powershell
$godot = 'C:\path\to\Godot_v4-stable_win64_console.exe'
& $godot --headless --path GodotPrototype --script res://tests/test_progression.gd
```

See [`Documentation`](Documentation/README.md) for product notes, the engine-neutral content contract, temporary chapter outline, and separate Story, Puzzle, and Art/Graphics role briefs.

[`UnityPrototype`](UnityPrototype/README.md) is retained as historical/reference work from the earlier engine experiment; Godot is the current target.