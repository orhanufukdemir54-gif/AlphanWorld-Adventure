extends SceneTree
const MAIN := preload("res://main.tscn")
const PROGRESS := "user://alphan_progress.cfg"
const BACKUP := "user://alphan_progress.cfg.bak"
var problems := 0

func _initialize() -> void:
	call_deferred("_verify")

func expect(value: bool, label: String) -> void:
	if not value:
		problems += 1
		push_error(label)

func _verify() -> void:
	if OS.get_environment("ADVENTURE_ISOLATED_SAVE_TEST") != "1" or FileAccess.file_exists(PROGRESS) or FileAccess.file_exists(BACKUP):
		push_error("Save regression must run with a fresh, isolated user directory")
		quit(2)
		return
	var legacy := ConfigFile.new()
	legacy.set_value("progress", "lesson", 2)
	legacy.set_value("progress", "worlds", [1, 1, 3, 99, "bad"])
	legacy.set_value("progress", "xp", 125)
	legacy.set_value("pet", "bond", 35)
	legacy.set_value("school", "attempts", 4)
	legacy.set_value("school", "correct", 3)
	legacy.set_value("school", "review", 1)
	expect(legacy.save(PROGRESS) == OK, "legacy fixture written")
	var game = MAIN.instantiate()
	root.add_child(game)
	expect(game.lesson_index == 2 and game.adventure_xp == 125 and game.pet_bond == 35, "legacy save restored")
	expect(game.world_completed == [1, 3], "invalid and duplicate worlds filtered")
	game._new_adventure()
	expect(game.lesson_index == 2 and game.adventure_xp == 125, "new game does not reset before confirmation")
	var confirmation: ConfirmationDialog
	for child in game.get_children():
		if child is ConfirmationDialog and child.title == "Yeni macera başlatılsın mı?":
			confirmation = child
	expect(confirmation != null, "reset confirmation exists")
	if confirmation != null:
		confirmation.canceled.emit()
	expect(game.school_attempts == 4 and game.school_correct == 3 and game.school_review == 1, "school stats loaded")
	var workshop = game.brick_workshop
	workshop.open()
	var brick_key := String(workshop.buttons.keys()[0])
	workshop._select(2)
	workshop._paint(brick_key)
	workshop._save()
	workshop._close()
	var quiz := ConfirmationDialog.new()
	game.add_child(quiz)
	game._school_answer(true, game.lesson_index, false, quiz)
	expect(game.lesson_index == 3 and game.school_attempts == 5 and game.school_correct == 4, "correct answer increases school progress")
	expect(game.adventure_xp == 150, "school XP awarded")
	game.queue_free()
	await process_frame
	game = MAIN.instantiate()
	root.add_child(game)
	expect(game.lesson_index == 3 and game.school_attempts == 5 and game.school_correct == 4, "school progress survived reopening the scene")
	game.brick_workshop.open()
	expect(game.brick_workshop.cells.get(brick_key + ",0", -1) == 2, "saved design survived reopening the scene")
	game.brick_workshop._close()
	game.adventure_xp = 0
	game._load_progress()
	expect(game.adventure_xp == 150, "new progress reloaded")
	game.adventure_xp = 175
	expect(game._save_progress() == OK, "existing backup replaced on subsequent save")
	var corrupt := FileAccess.open(PROGRESS, FileAccess.WRITE)
	if corrupt == null:
		expect(false, "corrupt fixture opened")
	else:
		corrupt.store_string("[not-valid")
		corrupt.close()
	expect(game._has_saved_progress(), "resume remains available with corrupt primary")
	game.adventure_xp = 0
	game._load_progress()
	expect(game.adventure_xp == 150, "backup recovered")
	expect(game._save_progress() == OK, "primary recovered without discarding backup")
	var recovered := ConfigFile.new()
	expect(recovered.load(BACKUP) == OK and recovered.get_value("progress", "xp", -1) == 150, "backup not replaced by corrupt primary")
	game.queue_free()
	await process_frame
	if problems == 0:
		print("SAVE_REGRESSION_OK")
	quit(0 if problems == 0 else 1)
