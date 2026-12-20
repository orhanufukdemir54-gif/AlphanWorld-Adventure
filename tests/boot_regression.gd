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
	var prior_viewport_3d_state := root.disable_3d
	game._enter_adventure(true)
	game._enter_adventure(false)
	if not game.world_loading or not game.menu_open:
		push_error("Loading must block duplicate entry")
		quit(1)
		return
	await game.adventure_ready
	if root.disable_3d != prior_viewport_3d_state:
		push_error("Initial loading must restore the gameplay viewport")
		quit(1)
		return
	print("ADVENTURE_BOOT_VIEWPORT_RESTORED")
	if not game.world_ready or game.menu_open or not is_instance_valid(game.hero) or game.coins.size() != 8:
		push_error("Neighborhood must be ready after entering")
		quit(1)
		return
	if not game.adventure_music.playing or not is_equal_approx(game.adventure_music.volume_db, linear_to_db(0.70)):
		push_error("Default music gain not applied")
		quit(1)
		return
	game.effects_level = 0
	game.music_level = 35
	game._apply_audio_settings()
	game._play_reward_sound()
	game._signature_menu_click()
	if game.reward_sound.playing or is_instance_valid(game.menu_click) or not game.adventure_music.playing:
		push_error("Effects mute must leave music playing")
		quit(1)
		return
	game.effects_level = 85
	game.music_level = 0
	game._apply_audio_settings()
	game._play_reward_sound()
	if game.adventure_music.playing or not game.reward_sound.playing:
		push_error("Music mute must leave reward effects available")
		quit(1)
		return
	game._save_audio_settings()
	game.music_level = 70
	game.effects_level = 50
	game._load_audio_settings()
	if game.music_level != 0 or game.effects_level != 85:
		push_error("Audio settings did not survive reload")
		quit(1)
		return
	for part_name in ["NeighborhoodWalk", "SchoolApproach", "SchoolPortal"]:
		var detail := game.get_node_or_null(part_name) as MeshInstance3D
		if detail == null or detail.get_child_count() != 0:
			push_error("Wayfinding surface must be visible without introducing collision: " + part_name)
			quit(1)
			return
	var entrance := game.get_node_or_null("SchoolEntranceSign") as Label3D
	if entrance == null or entrance.text != "FATİH İLKOKULU" or not is_equal_approx(entrance.rotation.y, PI):
		push_error("School name must face the approach")
		quit(1)
		return
	print("ADVENTURE_WAYFINDING_OK")
	print("ADVENTURE_AUDIO_REGRESSION_OK")
	await process_frame
	game._layout_hud_controls()
	var safe := root.get_visible_rect().grow(-19)
	var placed := {}
	for key in ["Menü","Harita","Çanta","Görevler","Güç","Araç","Bıdık","Konuş","Kamera","Koş","Zıpla","Eve dön"]:
		var control: Button = game.hud_controls.get(key)
		if control == null or not safe.encloses(control.get_global_rect()):
			push_error("HUD action outside the safe gameplay frame: " + key)
			quit(1)
			return
		for prior in placed:
			if placed[prior].intersects(control.get_global_rect()):
				push_error("HUD actions overlap in %s: %s %s / %s %s" % [safe,prior,placed[prior],key,control.get_global_rect()])
				quit(1)
				return
		placed[key] = control.get_global_rect()
	print("ADVENTURE_HUD_SAFE_OK")
	if not FileAccess.file_exists("user://alphan_progress.cfg"):
		push_error("New adventure did not create its expected save")
		quit(1)
		return
	var navigation: Button = game.hud_controls["Eve dön"]
	navigation.pressed.emit()
	game._update_mission()
	if not game._is_at_home() or navigation.text != "Mahalleye çık" or not game.mission_label.text.contains("Ailenle konuş"):
		push_error("Home navigation must bring Alphan close enough to talk")
		quit(1)
		return
	game.hud_controls["Konuş"].pressed.emit()
	if not is_instance_valid(game.family_dialog) or game.family_visits != 1:
		push_error("Talking at home must open the family dialogue once")
		quit(1)
		return
	navigation.pressed.emit()
	if not game._is_at_home():
		push_error("Open dialogue must block travel")
		quit(1)
		return
	game.family_dialog.confirmed.emit()
	await process_frame
	game._update_mission()
	if not game.mission_label.text.contains("Okula git"):
		push_error("The first family conversation must point to school next")
		quit(1)
		return
	navigation.pressed.emit()
	if game._is_at_home() or navigation.text != "Eve dön" or game.world_index != 0:
		push_error("Leaving home must return to the neighborhood")
		quit(1)
		return
	game._update_school_controls()
	game._update_mission()
	if not game.mission_label.text.contains("aşağı") or game.hud_controls["Konuş"].text != "Konuş":
		push_error("School direction must point down from the neighborhood spawn")
		quit(1)
		return
	game.camera_yaw = PI
	game._update_mission()
	if not game.mission_label.text.contains("yukarı"):
		push_error("School direction must follow the camera")
		quit(1)
		return
	game.camera_yaw = 0
	game.hero.position = Vector3(0,1,18.0)
	game._update_school_controls()
	game._update_mission()
	if game.hud_controls["Konuş"].text != "Derse başla" or game.mission_marker.visible or game.school_wayfinding_signs[0].visible:
		push_error("School entrance must show the lesson action without blocking the view")
		quit(1)
		return
	await process_frame
	var card := game.mission_label.get_parent() as Panel
	if card.size.y > 82.0 or not safe.encloses(card.get_global_rect()) or card.mouse_filter != Control.MOUSE_FILTER_IGNORE or not game.mission_label.text.contains("Derse başla"):
		push_error("Lesson guidance must remain legible, compact and pass through touch: %s | %s | filter=%s | %s" % [card.get_global_rect(), safe, card.mouse_filter, game.mission_label.text])
		quit(1)
		return
	var font: Font = game.mission_label.get_theme_font("font")
	var font_size: int = game.mission_label.get_theme_font_size("font_size")
	for line in ["Eve dön · Aileni bul", "Ailenle konuş", "Okula git · Mahalleye çık", "Okula git · sağ alta çek", "Okula git · sol üste çek", "Derse başla’ya dokun", "Mahalleyi özgürce keşfet.", "MACERA TAMAMLANDI!"] + game.world_tasks:
		if font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x > game.mission_label.size.x:
			push_error("Compact mission text would be clipped: " + line)
			quit(1)
			return
	print("ADVENTURE_COMPACT_MISSION_OK")
	var lesson_button: Button = game.hud_controls["Konuş"]
	if not safe.encloses(lesson_button.get_global_rect()) or lesson_button.get_global_rect().intersects(game.hud_controls["Bıdık"].get_global_rect()):
		push_error("Lesson action must fit the HUD")
		quit(1)
		return
	lesson_button.pressed.emit()
	if not is_instance_valid(game.school_quiz):
		push_error("The visible lesson action must open the first question")
		quit(1)
		return
	game.school_quiz.canceled.emit()
	await process_frame
	navigation.pressed.emit()
	game._update_school_controls()
	if game.hud_controls["Konuş"].text != "Konuş" or not game._is_at_home() or game.family_visits != 1:
		push_error("Returning home must preserve the completed conversation")
		quit(1)
		return
	print("ADVENTURE_HOME_ROUNDTRIP_OK")
	print("ADVENTURE_SCHOOL_WAYFINDING_OK")
	game._show_menu()
	await process_frame
	game._enter_adventure(false)
	if game.menu_open or game.world_loading or game.coins.size() != 8:
		push_error("Returning to gameplay must reuse the same neighborhood")
		quit(1)
		return
	game.queue_free()
	await process_frame
	var legacy := ConfigFile.new()
	legacy.set_value("progress","lesson",2)
	legacy.set_value("progress","xp",145)
	legacy.set_value("school","grade",5)
	legacy.set_value("village","materials",7)
	legacy.set_value("pet","bond",12)
	const PRIMARY := "user://alphan_progress.cfg"
	const LEGACY := "user://alphan_progress.cfg.bak"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PRIMARY))
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://alphan_progress.backup.cfg"))
	if legacy.save(LEGACY) != OK:
		quit(1)
		return
	var bytes := FileAccess.get_file_as_bytes(LEGACY)
	game = MAIN.instantiate()
	root.add_child(game)
	if game.menu_buttons[0].disabled:
		push_error("Resume must recognize the legacy backup without a primary")
		quit(1)
		return
	game.menu_buttons[1].pressed.emit()
	var confirm: ConfirmationDialog
	for child in game.get_children():
		if child is ConfirmationDialog:
			confirm = child
	if confirm == null:
		push_error("Legacy save must trigger reset confirmation")
		quit(1)
		return
	confirm.canceled.emit()
	await process_frame
	if FileAccess.file_exists(PRIMARY) or bytes != FileAccess.get_file_as_bytes(LEGACY):
		push_error("Cancel must leave the backup unchanged")
		quit(1)
		return
	game.menu_buttons[0].pressed.emit()
	await game.adventure_ready
	if game.lesson_index != 2 or game.academic_grade != 5 or game.village_materials != 7 or game.pet_bond != 12:
		push_error("Legacy save must restore school, village and Bıdık")
		quit(1)
		return
	game._save_progress()
	var saved := ConfigFile.new()
	if saved.load(PRIMARY) != OK or int(saved.get_value("progress","lesson",-1)) != 2 or bytes != FileAccess.get_file_as_bytes(LEGACY):
		push_error("Save recovery must not overwrite the legacy backup")
		quit(1)
		return
	print("ADVENTURE_BOOT_REGRESSION_OK")
	quit(0)
