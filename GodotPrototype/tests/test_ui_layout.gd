extends SceneTree

var failures := 0
var app: Control

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	get_root().size = Vector2i(390, 844)
	app = load("res://scenes/main.tscn").instantiate()
	get_root().add_child(app)
	await process_frame
	app._apply_responsive_layout(390.0)
	await process_frame
	_check(app.chapter_row.vertical, "phone stacks story and puzzle")
	_check(app.board_row.columns == 2, "phone merge board uses two columns")
	_check(app.panel.size.x <= 358, "phone panel preserves the 16 px horizontal gutter")
	_check(app.chapter_row.size.x <= app.panel.size.x, "phone chapter content stays within panel")
	var scroll_container := app.get_child(1) as ScrollContainer
	_check(scroll_container.get_v_scroll_bar().max_value > 0, "phone can scroll to flight and reset controls")
	print("PHONE viewport=%s panel=%s chapter=%s board=%s" % [
		str(get_root().size),
		str(app.panel.size),
		str(app.chapter_row.size),
		str(app.board_row.size)
	])
	app._apply_responsive_layout(312.0)
	await process_frame
	_check(app.chapter_row.vertical, "high-DPI phone viewport remains stacked")
	_check(app.panel.custom_minimum_size.x == 280, "high-DPI phone panel preserves the 16 px gutter")
	app._apply_responsive_layout(1280.0)
	await process_frame
	_check(not app.chapter_row.vertical, "tablet landscape places story and puzzle side by side")
	_check(app.board_row.columns == 3, "tablet merge board uses three columns")
	_check(app.panel.custom_minimum_size.x == 1120, "tablet panel uses the wide-layout width cap")
	print("TABLET viewport=(1280, 800) panel_min=%s chapter_vertical=%s board_columns=%d" % [
		str(app.panel.custom_minimum_size),
		str(app.chapter_row.vertical),
		app.board_row.columns
	])
	app.queue_free()
	await process_frame
	if failures == 0:
		print("PASS: phone/tablet layout responds to viewport resize.")
		quit(0)
	else:
		push_error("%d responsive UI check(s) failed." % failures)
		quit(1)

func _check(condition: bool, description: String) -> void:
	if not condition:
		failures += 1
		push_error("FAIL: %s" % description)
