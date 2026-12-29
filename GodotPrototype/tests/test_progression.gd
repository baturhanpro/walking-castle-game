extends SceneTree

const ProgressionServiceScript = preload("res://scripts/progression_service.gd")
const MergePuzzleSessionScript = preload("res://scripts/merge_puzzle_session.gd")
const ContentValidatorScript = preload("res://scripts/content_validator.gd")

var failures := 0

class MemoryStore:
	extends RefCounted

	var saved_state: Dictionary = {}
	var error_message := ""

	func load_state() -> Dictionary:
		return saved_state.duplicate(true)

	func save_state(state: Dictionary) -> bool:
		saved_state = state.duplicate(true)
		return true

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var stories: Dictionary = _read_json("res://data/stories.json")
	var puzzles: Dictionary = _read_json("res://data/puzzles.json")
	var localization: Dictionary = _read_json("res://data/localization-tr.json")
	_check(not stories.is_empty() and not puzzles.is_empty() and not localization.is_empty(), "sample JSON loads")
	if failures > 0:
		_finish()
		return

	_check(ContentValidatorScript.validate(stories, puzzles, localization).is_empty(), "sample content references validate")
	var puzzle_list: Array = puzzles["puzzles"]
	var merge_session = MergePuzzleSessionScript.new(puzzle_list[0])
	merge_session.select_cell(0)
	merge_session.select_cell(1)
	var merge_result: Dictionary = merge_session.try_merge_selected()
	var completion: Dictionary = merge_result.get("completion", {})
	_check(bool(merge_result.get("merged", false)), "matching tiles merge")
	_check(str(completion.get("eventId", "")) == str(puzzle_list[0]["completionEventId"]), "merge emits configured stable event")
	_check(not bool(merge_session.try_merge_selected().get("merged", false)), "completion event cannot emit twice")

	var invalid_definition: Dictionary = puzzle_list[0].duplicate(true)
	invalid_definition["initialBoardItemIds"] = ["item.echo-shard", "item.wick", "item.echo-shard"]
	var invalid_session = MergePuzzleSessionScript.new(invalid_definition)
	invalid_session.select_cell(0)
	invalid_session.select_cell(1)
	_check(not bool(invalid_session.try_merge_selected().get("merged", false)), "non-matching pieces cannot merge")
	invalid_session.select_cell(2)
	_check(bool(invalid_session.try_merge_selected().get("merged", false)), "replacing a mismatched selection allows the matching pair")

	var store := MemoryStore.new()
	var progression = ProgressionServiceScript.new(stories, puzzles, store)
	_check(str(progression.get_next_available_puzzle().get("id", "")) == str(puzzle_list[0]["id"]), "first puzzle is available")
	_check(not progression.apply_completion_event({
		"eventId": puzzle_list[1]["completionEventId"],
		"puzzleId": puzzle_list[1]["id"]
	}), "out-of-order completion is rejected")

	for index in range(puzzle_list.size()):
		var expected: Dictionary = puzzle_list[index]
		_check(str(progression.get_next_available_puzzle().get("id", "")) == str(expected["id"]), "puzzle %d unlocks in order" % index)
		_check(progression.apply_completion_event({
			"eventId": expected["completionEventId"],
			"puzzleId": expected["id"]
		}), "puzzle %d completion is applied" % index)
		if index == 1:
			progression = ProgressionServiceScript.new(stories, puzzles, store)
			_check(str(progression.get_next_available_puzzle().get("id", "")) == str(puzzle_list[2]["id"]), "progress persists across service reload")
			_check(progression.get_reward_balance("reward.moon-coins") == 5, "reward balance persists across reload")
			_check(not progression.apply_completion_event({
				"eventId": puzzle_list[0]["completionEventId"],
				"puzzleId": puzzle_list[0]["id"]
			}), "reloaded completion cannot reward twice")

	_check(progression.get_next_available_puzzle().is_empty(), "all puzzles are complete")
	_check("story.first-light" in progression.state["unlockedStoryBeatIds"], "final story beat unlocks")
	_check(progression.get_reward_balance("reward.moon-coins") == 14, "configured rewards total 14")
	_check(not progression.apply_completion_event({
		"eventId": puzzle_list[3]["completionEventId"],
		"puzzleId": puzzle_list[3]["id"]
	}), "final completion remains idempotent")

	_check(progression.reset_progress(), "progress reset saves")
	_check(str(progression.get_next_available_puzzle().get("id", "")) == str(puzzle_list[0]["id"]), "reset restores first puzzle")
	_check("story.first-light" not in progression.state["unlockedStoryBeatIds"], "reset closes finale")
	_check(progression.get_reward_balance("reward.moon-coins") == 0, "reset clears rewards")
	_finish()

func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		_fail("missing JSON fixture: %s" % path)
		return {}
	var parser := JSON.new()
	var parse_error := parser.parse(FileAccess.get_file_as_string(path))
	if parse_error != OK or typeof(parser.data) != TYPE_DICTIONARY:
		_fail("invalid JSON fixture: %s" % path)
		return {}
	return parser.data

func _check(condition: bool, description: String) -> void:
	if not condition:
		_fail(description)

func _fail(description: String) -> void:
	failures += 1
	push_error("FAIL: %s" % description)

func _finish() -> void:
	if failures == 0:
		print("PASS: Godot story/puzzle content, ordered progression, persistence, rewards, idempotency, and reset.")
		quit(0)
	else:
		push_error("%d Godot smoke check(s) failed." % failures)
		quit(1)
