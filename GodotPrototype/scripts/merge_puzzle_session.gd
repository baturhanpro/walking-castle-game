class_name MergePuzzleSession
extends RefCounted

var definition: Dictionary
var board: Array = []
var first_selection := -1
var second_selection := -1
var completion_emitted := false

func _init(puzzle_definition: Dictionary) -> void:
	definition = puzzle_definition
	board = definition.get("initialBoardItemIds", []).duplicate()

func cell_count() -> int:
	return board.size()

func get_cell(index: int) -> String:
	if index < 0 or index >= board.size():
		return ""
	return str(board[index])

func is_selected(index: int) -> bool:
	return first_selection == index or second_selection == index

func select_cell(index: int) -> void:
	if index < 0 or index >= board.size() or str(board[index]).is_empty():
		return

	if first_selection == index:
		first_selection = second_selection
		second_selection = -1
	elif second_selection == index:
		second_selection = -1
	elif first_selection < 0:
		first_selection = index
	else:
		second_selection = index

func can_merge() -> bool:
	if first_selection < 0 or second_selection < 0 or first_selection == second_selection:
		return false
	return not _find_rule(str(board[first_selection]), str(board[second_selection])).is_empty()

func try_merge_selected() -> Dictionary:
	if not can_merge():
		return {"merged": false, "completion": {}}

	var first_item := str(board[first_selection])
	var second_item := str(board[second_selection])
	var rule := _find_rule(first_item, second_item)
	board[first_selection] = str(rule["result"])
	board[second_selection] = ""
	first_selection = -1
	second_selection = -1

	var completion: Dictionary = {}
	if not completion_emitted and _contains_goal():
		completion_emitted = true
		completion = {
			"eventId": str(definition["completionEventId"]),
			"puzzleId": str(definition["id"])
		}
	return {"merged": true, "completion": completion}

func reset() -> void:
	board = definition.get("initialBoardItemIds", []).duplicate()
	first_selection = -1
	second_selection = -1
	completion_emitted = false

func _find_rule(item_a: String, item_b: String) -> Dictionary:
	for candidate in definition.get("mergeRules", []):
		var left := str(candidate.get("inputA", ""))
		var right := str(candidate.get("inputB", ""))
		if (left == item_a and right == item_b) or (left == item_b and right == item_a):
			return candidate
	return {}

func _contains_goal() -> bool:
	for item in board:
		if str(item) == str(definition.get("goalItemId", "")):
			return true
	return false
