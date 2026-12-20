extends SceneTree

const MAIN := preload("res://main.tscn")
const SAVE := "user://alphan_progress.cfg"

func _initialize() -> void:
	call_deferred("_check")

func _require(ok: bool, message: String) -> bool:
	if not ok:
		push_error(message)
		quit(1)
	return ok

func _close_popup(game: Node) -> bool:
	for child in game.get_children():
		if child is AcceptDialog and child.visible and not child.is_queued_for_deletion():
			child.confirmed.emit()
			return true
	return false

func _check() -> void:
	if not _require(not FileAccess.file_exists(SAVE), "Use a new save directory"):
		return
	var game = MAIN.instantiate()
	root.add_child(game)
	game._enter_adventure(true)
	await game.adventure_ready
	if not _require(not game._trail_active(), "Trail must not interrupt the new game"):
		return
	game.family_visits = 1
	game.lesson_index = 1
	game.adventure_xp = 25
	game.village_materials = 2
	game.hero.position = Vector3(0,1,6.3)
	game._update_school_controls()
	game._update_mission()
	if not _require(game._trail_active() and game.trail_beacon.visible and not game._inspect_trail(), "Only the current clue can be examined"):
		return
	var font: Font = game.mission_label.get_theme_font("font")
	var font_size: int = game.mission_label.get_theme_font_size("font_size")
	for line in ["BIDIK’IN İZLERİ 2/3 • 20 m", "Mahalle yolu · sağ alta", "Okul önü · sol üste"]:
		if not _require(font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x <= game.mission_label.size.x, "Trail guidance must fit the mission card"):
			return
	for i in range(3):
		game.hero.position = game.TRAIL_POINTS[i] + Vector3.UP * 0.8
		game._update_school_controls()
		game._update_mission()
		if not _require(not game.mission_marker.visible and game.trail_beacon.visible and not game.mission_marker.no_depth_test, "Close trail clues must leave the HUD clear"):
			return
		var action: Button = game.hud_controls["Konuş"]
		if not _require(action.text == "İzi incele", "Expected contextual trail action"):
			return
		action.pressed.emit()
		if not _require(game.trail_stage == i+1 and _close_popup(game), "Expected next saved clue and dialog"):
			return
		await process_frame
		if i == 0:
			game.queue_free()
			await process_frame
			game = MAIN.instantiate()
			root.add_child(game)
			game._enter_adventure(false)
			await game.adventure_ready
			if not _require(game.trail_stage == 1 and game._trail_active(), "First clue must survive reopening"):
				return
		if not _require(not game._inspect_trail(), "Returning to the previous clue must not advance twice"):
			return
	if not _require(not game._trail_active() and not game.trail_beacon.visible, "Completing the chapter hides its marker"):
		return
	game.queue_free()
	await process_frame
	game = MAIN.instantiate()
	root.add_child(game)
	game._enter_adventure(false)
	await game.adventure_ready
	if not _require(game.trail_stage == 3 and game.lesson_index == 1 and game.adventure_xp == 25 and game.village_materials == 2, "Badge must persist without changing school rewards"):
		return
	print("ADVENTURE_BIDIK_TRAIL_OK")
	quit(0)
