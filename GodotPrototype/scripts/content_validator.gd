class_name ContentValidator
extends RefCounted

static func validate(stories: Dictionary, puzzles: Dictionary, localization: Dictionary) -> String:
	if typeof(stories.get("storyBeats", null)) != TYPE_ARRAY:
		return "Story catalog needs a storyBeats array."
	if typeof(puzzles.get("puzzles", null)) != TYPE_ARRAY:
		return "Puzzle catalog needs a puzzles array."
	if typeof(localization.get("entries", null)) != TYPE_ARRAY:
		return "Localization catalog needs an entries array."
	var beats: Array = stories.get("storyBeats", [])
	var puzzle_list: Array = puzzles.get("puzzles", [])
	var entries: Array = localization.get("entries", [])
	if beats.is_empty():
		return "Story catalog must contain at least one beat."
	if puzzle_list.is_empty():
		return "Puzzle catalog must contain at least one puzzle."
	if entries.is_empty():
		return "Localization catalog must contain entries."

	var story_ids := {}
	var initial_beat_found := false
	for beat in beats:
		if typeof(beat) != TYPE_DICTIONARY or str(beat.get("id", "")).is_empty():
			return "Every story beat needs a stable ID."
		var beat_id := str(beat["id"])
		if story_ids.has(beat_id):
			return "Duplicate story beat ID: %s" % beat_id
		story_ids[beat_id] = true
		initial_beat_found = initial_beat_found or bool(beat.get("initiallyUnlocked", false))
	if not initial_beat_found:
		return "Story catalog must contain an initially unlocked beat."

	var puzzle_ids := {}
	var event_ids := {}
	for puzzle in puzzle_list:
		if typeof(puzzle) != TYPE_DICTIONARY:
			return "Puzzle definitions must be objects."
		var puzzle_id := str(puzzle.get("id", ""))
		var event_id := str(puzzle.get("completionEventId", ""))
		if puzzle_id.is_empty() or event_id.is_empty() or str(puzzle.get("goalItemId", "")).is_empty():
			return "Every puzzle needs stable puzzle, completion-event, and goal-item IDs."
		if puzzle_ids.has(puzzle_id):
			return "Duplicate puzzle ID: %s" % puzzle_id
		if event_ids.has(event_id):
			return "Duplicate completion event ID: %s" % event_id
		puzzle_ids[puzzle_id] = true
		event_ids[event_id] = true
		if not story_ids.has(str(puzzle.get("prerequisiteStoryBeatId", ""))):
			return "Puzzle references an unknown prerequisite story beat: %s" % puzzle_id
		if typeof(puzzle.get("initialBoardItemIds", null)) != TYPE_ARRAY:
			return "Puzzle needs an initial board array: %s" % puzzle_id
		if typeof(puzzle.get("mergeRules", null)) != TYPE_ARRAY:
			return "Puzzle needs a merge rules array: %s" % puzzle_id
		if typeof(puzzle.get("reward", null)) != TYPE_DICTIONARY:
			return "Puzzle reward must be an object: %s" % puzzle_id
		var board: Array = puzzle["initialBoardItemIds"]
		var rules: Array = puzzle["mergeRules"]
		var reward: Dictionary = puzzle["reward"]
		if board.size() < 2 or rules.is_empty():
			return "Puzzle needs at least two board cells and one merge rule: %s" % puzzle_id
		if str(reward.get("currencyId", "")).is_empty() or int(reward.get("amount", -1)) < 0:
			return "Puzzle reward is invalid: %s" % puzzle_id
		for rule in rules:
			if typeof(rule) != TYPE_DICTIONARY:
				return "Puzzle merge rules must be objects: %s" % puzzle_id
			if str(rule.get("inputA", "")).is_empty() or str(rule.get("inputB", "")).is_empty() or str(rule.get("result", "")).is_empty():
				return "Puzzle merge rule is incomplete: %s" % puzzle_id

	var keys := {}
	for entry in entries:
		if typeof(entry) != TYPE_DICTIONARY or str(entry.get("key", "")).is_empty():
			return "Every localization entry needs a key."
		if str(entry.get("tr", "")).is_empty():
			return "Every localization entry needs Turkish text: %s" % entry.get("key", "")
		var key := str(entry["key"])
		if keys.has(key):
			return "Duplicate localization key: %s" % key
		keys[key] = true

	for beat in beats:
		var beat_id := str(beat["id"])
		var puzzle_id := str(beat.get("puzzleId", ""))
		if not puzzle_id.is_empty() and not puzzle_ids.has(puzzle_id):
			return "Story beat references an unknown puzzle: %s" % beat_id
		if typeof(beat.get("prerequisiteEventIds", null)) != TYPE_ARRAY:
			return "Story beat needs a prerequisiteEventIds array: %s" % beat_id
		var prerequisites: Array = beat.get("prerequisiteEventIds", [])
		for event_id in prerequisites:
			if not event_ids.has(str(event_id)):
				return "Story beat references an unknown completion event: %s" % beat_id
		for key in [str(beat.get("dialogueKey", "")), str(beat.get("objectiveKey", ""))]:
			if key.is_empty() or not keys.has(key):
				return "Story beat references a missing localization key: %s" % beat_id

	for puzzle in puzzle_list:
		var puzzle_id := str(puzzle["id"])
		var reward: Dictionary = puzzle["reward"]
		var required_references: Array = [
			str(puzzle.get("titleKey", "")),
			str(puzzle.get("instructionsKey", "")),
			str(puzzle.get("goalItemId", "")),
			str(reward.get("currencyId", ""))
		]
		for key in required_references:
			if str(key).is_empty() or not keys.has(str(key)):
				return "Puzzle references a missing localization key: %s -> %s" % [puzzle_id, str(key)]

		var references: Array = []
		for item_id in puzzle.get("initialBoardItemIds", []):
			if not str(item_id).is_empty():
				references.append(str(item_id))
		for rule in puzzle.get("mergeRules", []):
			references.append_array([str(rule.get("inputA", "")), str(rule.get("inputB", "")), str(rule.get("result", ""))])
		for key in references:
			if not keys.has(str(key)):
				return "Puzzle references a missing localization key: %s -> %s" % [puzzle_id, str(key)]
	return ""
