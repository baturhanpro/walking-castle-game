extends Control

const ProgressStoreScript = preload("res://scripts/progress_store.gd")
const ProgressionServiceScript = preload("res://scripts/progression_service.gd")
const MergePuzzleSessionScript = preload("res://scripts/merge_puzzle_session.gd")
const ContentValidatorScript = preload("res://scripts/content_validator.gd")
const FLIGHT_CONFIG_PATH := "user://walking_castle_flight.cfg"

var story_catalog: Dictionary = {}
var puzzle_catalog: Dictionary = {}
var localization_catalog: Dictionary = {}
var translations: Dictionary = {}
var active_locale := "tr"
var progression
var puzzle_session
var active_puzzle: Dictionary = {}
var status_key := "ui.ready"
var fatal_error := ""
var auto_flight := true
var flight_progress := 0.0

var center_panel: CenterContainer
var panel: PanelContainer
var chapter_row: BoxContainer
var story_list: VBoxContainer
var puzzle_view: VBoxContainer
var puzzle_title: Label
var puzzle_instructions: Label
var board_row: GridContainer
var merge_button: Button
var status_label: Label
var reward_label: Label
var chapter_complete_label: Label
var flight_toggle: CheckButton
var flight_slider: HSlider

func _ready() -> void:
	_load_content()
	if fatal_error.is_empty():
		var validation_error := ContentValidatorScript.validate(story_catalog, puzzle_catalog, localization_catalog)
		if not validation_error.is_empty():
			fatal_error = validation_error
			push_error(validation_error)
	if fatal_error.is_empty():
		var progress_store = ProgressStoreScript.new()
		progression = ProgressionServiceScript.new(story_catalog, puzzle_catalog, progress_store)
		if not progression.error_message.is_empty():
			fatal_error = progression.error_message
		else:
			_activate_next_puzzle()
			status_key = "ui.chapter_complete" if active_puzzle.is_empty() else "ui.ready"
	_load_flight_preference()
	_build_ui()
	_refresh_view()
	get_window().size_changed.connect(_on_window_size_changed)
	_on_window_size_changed()

func _process(delta: float) -> void:
	if auto_flight:
		flight_progress = fmod(flight_progress + delta * 0.04, 1.0)
		if is_instance_valid(flight_slider):
			flight_slider.set_value_no_signal(flight_progress)

func _load_content() -> void:
	story_catalog = _load_json("res://data/stories.json")
	if not fatal_error.is_empty():
		return
	puzzle_catalog = _load_json("res://data/puzzles.json")
	if not fatal_error.is_empty():
		return
	localization_catalog = _load_json("res://data/localization-tr.json")
	if not fatal_error.is_empty():
		return
	for entry in localization_catalog.get("entries", []):
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var key := str(entry.get("key", ""))
		if not key.is_empty():
			translations[key] = entry

func _load_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		fatal_error = "Missing content file: %s" % path
		push_error(fatal_error)
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		fatal_error = "Could not open content file: %s" % path
		push_error(fatal_error)
		return {}
	var parser := JSON.new()
	var parse_error := parser.parse(file.get_as_text())
	file.close()
	if parse_error != OK or typeof(parser.data) != TYPE_DICTIONARY:
		fatal_error = "Invalid content JSON: %s" % path
		push_error("%s (%s)" % [fatal_error, parser.get_error_message()])
		return {}
	return parser.data

func _translate(key: String) -> String:
	var entry: Dictionary = translations.get(key, {})
	return str(entry.get(active_locale, entry.get("tr", key)))

func _build_ui() -> void:
	var background := ColorRect.new()
	background.color = Color("#17222b")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)

	center_panel = CenterContainer.new()
	center_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	center_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(center_panel)

	panel = PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	panel.add_theme_stylebox_override("panel", _panel_style())
	center_panel.add_child(panel)
	_update_responsive_width()

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 16)
	panel.add_child(margin)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	margin.add_child(content)

	var title := _make_label("ui.title", 28, Color("#f0d9a8"), true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(title)
	var subtitle := _make_label("ui.subtitle", 15, Color("#d1d8dc"))
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(subtitle)

	chapter_row = BoxContainer.new()
	chapter_row.add_theme_constant_override("separation", 20)
	content.add_child(chapter_row)

	var story_column := VBoxContainer.new()
	story_column.add_theme_constant_override("separation", 8)
	story_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chapter_row.add_child(story_column)
	story_column.add_child(_make_label("ui.story_heading", 21, Color("#f0d9a8"), true))
	story_list = VBoxContainer.new()
	story_list.add_theme_constant_override("separation", 8)
	story_column.add_child(story_list)

	var puzzle_column := VBoxContainer.new()
	puzzle_column.add_theme_constant_override("separation", 8)
	puzzle_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chapter_row.add_child(puzzle_column)
	puzzle_column.add_child(_make_label("ui.puzzle_heading", 21, Color("#f0d9a8"), true))
	puzzle_view = VBoxContainer.new()
	puzzle_view.add_theme_constant_override("separation", 10)
	puzzle_column.add_child(puzzle_view)

	puzzle_title = _make_label("", 19, Color("#f4ead4"), true)
	puzzle_view.add_child(puzzle_title)
	puzzle_instructions = _make_label("", 15, Color("#d1d8dc"))
	puzzle_view.add_child(puzzle_instructions)
	board_row = GridContainer.new()
	board_row.add_theme_constant_override("separation", 8)
	puzzle_view.add_child(board_row)
	merge_button = _make_button("ui.merge", 50)
	merge_button.pressed.connect(_on_merge_pressed)
	puzzle_view.add_child(merge_button)
	status_label = _make_label("", 14, Color("#f0d9a8"))
	puzzle_view.add_child(status_label)
	reward_label = _make_label("", 14, Color("#d1d8dc"))
	puzzle_view.add_child(reward_label)
	chapter_complete_label = _make_label("ui.chapter_complete", 18, Color("#f0d9a8"), true)
	chapter_complete_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(chapter_complete_label)

	content.add_child(_make_label("ui.flight_heading", 19, Color("#f0d9a8"), true))
	content.add_child(_make_label("ui.flight_description", 14, Color("#d1d8dc")))
	flight_toggle = CheckButton.new()
	flight_toggle.text = _translate("ui.auto_flight")
	flight_toggle.button_pressed = auto_flight
	flight_toggle.toggled.connect(_on_auto_flight_toggled)
	content.add_child(flight_toggle)
	content.add_child(_make_label("ui.flight_route", 14, Color("#d1d8dc")))
	flight_slider = HSlider.new()
	flight_slider.min_value = 0.0
	flight_slider.max_value = 1.0
	flight_slider.step = 0.01
	flight_slider.value = flight_progress
	flight_slider.editable = not auto_flight
	flight_slider.value_changed.connect(_on_flight_slider_changed)
	content.add_child(flight_slider)
	var manual_flight_button := _make_button("ui.manual_flight_step", 44)
	manual_flight_button.pressed.connect(_on_manual_flight_pressed)
	content.add_child(manual_flight_button)
	content.add_child(_make_label("ui.flight_non_gating", 13, Color("#aebbc2")))

	var reset_button := _make_button("ui.reset", 46)
	reset_button.pressed.connect(_on_reset_pressed)
	content.add_child(reset_button)
	_update_responsive_width()

func _refresh_view() -> void:
	if story_list == null:
		return
	for child in story_list.get_children():
		child.queue_free()
	if progression != null:
		for beat in progression.get_unlocked_story_beats():
			var card := PanelContainer.new()
			card.add_theme_stylebox_override("panel", _story_card_style())
			var card_content := VBoxContainer.new()
			card_content.add_theme_constant_override("separation", 5)
			card.add_child(card_content)
			card_content.add_child(_make_label(str(beat.get("dialogueKey", "")), 15, Color("#f4ead4")))
			var objective := "%s %s" % [_translate("ui.objective"), _translate(str(beat.get("objectiveKey", "")))]
			var objective_label := Label.new()
			objective_label.text = objective
			objective_label.add_theme_font_size_override("font_size", 13)
			objective_label.add_theme_color_override("font_color", Color("#c2ccd1"))
			objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			card_content.add_child(objective_label)
			story_list.add_child(card)

	var has_puzzle := not active_puzzle.is_empty() and puzzle_session != null
	puzzle_view.visible = has_puzzle
	chapter_complete_label.visible = not has_puzzle and progression != null and fatal_error.is_empty()
	if not fatal_error.is_empty():
		chapter_complete_label.text = fatal_error
		chapter_complete_label.visible = true
		puzzle_view.visible = false
	if not has_puzzle:
		if status_label != null:
			status_label.text = _translate(status_key)
		return

	puzzle_title.text = _translate(str(active_puzzle.get("titleKey", "")))
	puzzle_instructions.text = _translate(str(active_puzzle.get("instructionsKey", "")))
	for child in board_row.get_children():
		child.queue_free()
	for index in range(puzzle_session.cell_count()):
		var item_id: String = puzzle_session.get_cell(index)
		var cell_button := Button.new()
		cell_button.text = "—" if item_id.is_empty() else _translate(item_id)
		if puzzle_session.is_selected(index):
			cell_button.text = "◆ " + cell_button.text
		cell_button.custom_minimum_size = Vector2(0, 76)
		cell_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell_button.pressed.connect(_on_cell_pressed.bind(index))
		board_row.add_child(cell_button)
	merge_button.disabled = not puzzle_session.can_merge()
	status_label.text = _translate(status_key)
	var reward: Dictionary = active_puzzle.get("reward", {})
	var currency_id := str(reward.get("currencyId", ""))
	reward_label.text = "%s %s  •  %s %d" % [
		_translate("ui.reward"),
		str(reward.get("amount", 0)) + " " + _translate(currency_id),
		_translate("ui.current_balance"),
		progression.get_reward_balance(currency_id)
	]

func _on_cell_pressed(index: int) -> void:
	puzzle_session.select_cell(index)
	_refresh_view()

func _on_merge_pressed() -> void:
	var result: Dictionary = puzzle_session.try_merge_selected()
	if not bool(result.get("merged", false)):
		status_key = "ui.invalid_merge"
		_refresh_view()
		return
	var completion: Dictionary = result.get("completion", {})
	if completion.is_empty():
		_refresh_view()
		return
	if not progression.apply_completion_event(completion):
		fatal_error = progression.error_message
		if fatal_error.is_empty():
			fatal_error = "Progression rejected completion event: %s" % completion.get("eventId", "")
		push_error(fatal_error)
		_refresh_view()
		return
	_activate_next_puzzle()
	status_key = "ui.chapter_complete" if active_puzzle.is_empty() else "ui.puzzle_solved_next"
	_refresh_view()

func _activate_next_puzzle() -> void:
	active_puzzle = progression.get_next_available_puzzle()
	puzzle_session = null
	if not active_puzzle.is_empty():
		puzzle_session = MergePuzzleSessionScript.new(active_puzzle)

func _on_reset_pressed() -> void:
	if progression.reset_progress():
		fatal_error = ""
		_activate_next_puzzle()
		status_key = "ui.ready" if not active_puzzle.is_empty() else "ui.chapter_complete"
	else:
		fatal_error = progression.error_message
		push_error(fatal_error)
	_refresh_view()

func _load_flight_preference() -> void:
	var config := ConfigFile.new()
	var load_error := config.load(FLIGHT_CONFIG_PATH)
	if load_error == OK:
		auto_flight = bool(config.get_value("flight", "auto_enabled", true))
	elif load_error != ERR_FILE_NOT_FOUND:
		push_error("Could not load flight preference: %s" % error_string(load_error))

func _on_auto_flight_toggled(enabled: bool) -> void:
	auto_flight = enabled
	var config := ConfigFile.new()
	config.set_value("flight", "auto_enabled", auto_flight)
	var save_error := config.save(FLIGHT_CONFIG_PATH)
	if save_error != OK:
		push_error("Could not save flight preference: %s" % error_string(save_error))
	flight_slider.editable = not auto_flight

func _on_flight_slider_changed(value: float) -> void:
	if not auto_flight:
		flight_progress = value

func _on_manual_flight_pressed() -> void:
	if auto_flight:
		return
	flight_progress = fmod(flight_progress + 0.2, 1.0)
	flight_slider.value = flight_progress

func _update_responsive_width() -> void:
	if not is_instance_valid(center_panel) or not is_instance_valid(panel):
		return
	var viewport_width := get_viewport_rect().size.x
	if OS.get_name() == "Windows":
		viewport_width = float(get_window().size.x) / maxf(DisplayServer.screen_get_scale(), 1.0)
	_apply_responsive_layout(viewport_width)

func _on_window_size_changed() -> void:
	_update_responsive_width()

func _apply_responsive_layout(viewport_width: float) -> void:
	var wide_layout := viewport_width >= 900.0
	var horizontal_margin := 32.0 if viewport_width < 480.0 else 40.0
	var target_width := minf(maxf(viewport_width - horizontal_margin, 240.0), 1120.0 if wide_layout else 760.0)
	center_panel.custom_minimum_size.x = viewport_width
	panel.custom_minimum_size.x = target_width
	if is_instance_valid(chapter_row):
		chapter_row.vertical = not wide_layout
	if is_instance_valid(board_row):
		board_row.columns = 3 if wide_layout else 2

func _make_label(key_or_text: String, font_size: int, color: Color, bold := false) -> Label:
	var label := Label.new()
	label.text = _translate(key_or_text)
	label.add_theme_font_size_override("font_size", font_size)
	if bold:
		label.add_theme_color_override("font_color", color.lightened(0.08))
	else:
		label.add_theme_color_override("font_color", color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label

func _make_button(key: String, min_height: float) -> Button:
	var button := Button.new()
	button.text = _translate(key)
	button.custom_minimum_size = Vector2(0, min_height)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return button

func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#25343e")
	style.border_color = Color("#53636b")
	style.set_border_width_all(1)
	style.set_corner_radius_all(14)
	style.set_content_margin_all(4)
	return style

func _story_card_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#30414a")
	style.set_corner_radius_all(8)
	style.set_content_margin_all(10)
	return style
