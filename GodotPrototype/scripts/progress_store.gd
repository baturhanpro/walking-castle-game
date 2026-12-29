class_name ProgressStore
extends RefCounted

const SAVE_PATH := "user://walking_castle_progress.json"

var error_message := ""

func load_state() -> Dictionary:
	error_message = ""
	if not FileAccess.file_exists(SAVE_PATH):
		return {}

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		error_message = "Could not open saved progress: %s" % error_string(FileAccess.get_open_error())
		push_error(error_message)
		return {}

	var parser := JSON.new()
	var parse_error := parser.parse(file.get_as_text())
	file.close()
	if parse_error != OK or typeof(parser.data) != TYPE_DICTIONARY:
		error_message = "Saved progress is invalid JSON; it was left untouched."
		push_error("%s (%s)" % [error_message, parser.get_error_message()])
		return {}
	return parser.data

func save_state(state: Dictionary) -> bool:
	error_message = ""
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		error_message = "Could not write saved progress: %s" % error_string(FileAccess.get_open_error())
		push_error(error_message)
		return false

	file.store_string(JSON.stringify(state))
	var write_error := file.get_error()
	file.close()
	if write_error != OK:
		error_message = "Could not finish writing saved progress: %s" % error_string(write_error)
		push_error(error_message)
		return false
	return true
