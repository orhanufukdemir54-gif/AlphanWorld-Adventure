extends SceneTree
const MAIN := preload("res://main.tscn")
func _initialize() -> void:
	call_deferred("_check")

func _check() -> void:
	if FileAccess.file_exists("user://alphan_progress.cfg"):
		push_error("Startup regression requires an isolated empty save directory")
		quit(1)
		return
	var game = MAIN.instantiate()
	root.add_child(game)
	if not game.menu_open or game.hero != null or game.world_ready:
		push_error("Initial menu must not build the neighborhood")
		quit(1)
		return
	game._menu_settings()
	for child in game.get_children():
		if child is Window:
			child.queue_free()
	await process_frame
	game._enter_adventure(true)
	game._enter_adventure(false)
	if not game.world_loading or not game.menu_open:
		push_error("Loading must block duplicate entry")
		quit(1)
		return
	await game.adventure_ready
	if not game.world_ready or game.menu_open or not is_instance_valid(game.hero) or game.coins.size() != 8:
		push_error("Neighborhood must be ready after entering")
		quit(1)
		return
	if not FileAccess.file_exists("user://alphan_progress.cfg"):
		push_error("New adventure did not create its expected save")
		quit(1)
		return
	game._show_menu()
	await process_frame
	game._enter_adventure(false)
	if game.menu_open or game.world_loading or game.coins.size() != 8:
		push_error("Returning to gameplay must reuse the same neighborhood")
		quit(1)
		return
	print("ADVENTURE_BOOT_REGRESSION_OK")
	quit(0)
