class_name ProgressionService
extends RefCounted

var stories: Dictionary
var puzzles: Dictionary
var store
var state: Dictionary = {}
var error_message := ""

func _init(story_catalog: Dictionary, puzzle_catalog: Dictionary, progress_store) -> void:
	stories = story_catalog
	puzzles = puzzle_catalog
	store = progress_store
	state = store.load_state()
	if not store.error_message.is_empty():
		error_message = store.error_message
		return

	_normalize_state()
	_unlock_initial_beats()
	_save()

func get_unlocked_story_beats() -> Array:
	var unlocked: Array = []
	for beat in stories.get("storyBeats", []):
		if str(beat.get("id", "")) in state["unlockedStoryBeatIds"]:
			unlocked.append(beat)
	return unlocked

func get_next_available_puzzle() -> Dictionary:
	for beat in stories.get("storyBeats", []):
		var beat_id := str(beat.get("id", ""))
		var puzzle_id := str(beat.get("puzzleId", ""))
		if beat_id not in state["unlockedStoryBeatIds"] or puzzle_id.is_empty():
			continue

		var puzzle := _find_puzzle(puzzle_id)
		var prerequisite_id := str(puzzle.get("prerequisiteStoryBeatId", ""))
		if not puzzle.is_empty():
			if puzzle_id not in state["completedPuzzleIds"] and prerequisite_id in state["unlockedStoryBeatIds"]:
				return puzzle
	return {}

func is_puzzle_completed(puzzle_id: String) -> bool:
	return puzzle_id in state["completedPuzzleIds"]

func get_reward_balance(currency_id: String) -> int:
	return int(state["rewardBalances"].get(currency_id, 0))

func apply_completion_event(completion: Dictionary) -> bool:
	var event_id := str(completion.get("eventId", ""))
	if event_id.is_empty() or event_id in state["processedEventIds"]:
		return false

	var puzzle := _find_puzzle(str(completion.get("puzzleId", "")))
	if puzzle.is_empty() or str(puzzle.get("completionEventId", "")) != event_id:
		return false
	if str(puzzle.get("prerequisiteStoryBeatId", "")) not in state["unlockedStoryBeatIds"]:
		return false

	state["processedEventIds"].append(event_id)
	var puzzle_id := str(puzzle["id"])
	if puzzle_id not in state["completedPuzzleIds"]:
		state["completedPuzzleIds"].append(puzzle_id)

	var reward: Dictionary = puzzle.get("reward", {})
	var currency_id := str(reward.get("currencyId", ""))
	var amount := int(reward.get("amount", 0))
	state["rewardBalances"][currency_id] = int(state["rewardBalances"].get(currency_id, 0)) + amount
	_unlock_eligible_beats()
	return _save()

func reset_progress() -> bool:
	state = _empty_state()
	_unlock_initial_beats()
	return _save()

func _find_puzzle(puzzle_id: String) -> Dictionary:
	for puzzle in puzzles.get("puzzles", []):
		if str(puzzle.get("id", "")) == puzzle_id:
			return puzzle
	return {}

func _unlock_initial_beats() -> void:
	for beat in stories.get("storyBeats", []):
		if bool(beat.get("initiallyUnlocked", false)):
			var beat_id := str(beat["id"])
			if beat_id not in state["unlockedStoryBeatIds"]:
				state["unlockedStoryBeatIds"].append(beat_id)

func _unlock_eligible_beats() -> void:
	for beat in stories.get("storyBeats", []):
		var beat_id := str(beat.get("id", ""))
		if beat_id in state["unlockedStoryBeatIds"]:
			continue
		var prerequisites: Array = beat.get("prerequisiteEventIds", [])
		if prerequisites.is_empty():
			continue
		var all_complete := true
		for event_id in prerequisites:
			if str(event_id) not in state["processedEventIds"]:
				all_complete = false
				break
		if all_complete:
			state["unlockedStoryBeatIds"].append(beat_id)

func _normalize_state() -> void:
	if state.is_empty():
		state = _empty_state()
	for key in ["unlockedStoryBeatIds", "completedPuzzleIds", "processedEventIds"]:
		if typeof(state.get(key)) != TYPE_ARRAY:
			state[key] = []
	if typeof(state.get("rewardBalances")) != TYPE_DICTIONARY:
		state["rewardBalances"] = {}

func _empty_state() -> Dictionary:
	return {
		"unlockedStoryBeatIds": [],
		"completedPuzzleIds": [],
		"processedEventIds": [],
		"rewardBalances": {}
	}

func _save() -> bool:
	error_message = ""
	if not store.save_state(state):
		error_message = store.error_message
		return false
	return true
