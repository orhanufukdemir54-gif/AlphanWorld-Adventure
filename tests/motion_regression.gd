extends SceneTree

const MAIN := preload("res://main.tscn")

func _initialize() -> void:
	call_deferred("_check")

func _frames(count: int) -> void:
	for i in count:
		await physics_frame

func _touch(game: Node, start: Vector2, target: Vector2) -> void:
	var down := InputEventScreenTouch.new()
	down.position = start
	down.index = 1
	down.pressed = true
	game._unhandled_input(down)
	var drag := InputEventScreenDrag.new()
	drag.index = down.index
	drag.position = target
	drag.relative = target - start
	game._unhandled_input(drag)

func _release(game: Node) -> void:
	var up := InputEventScreenTouch.new()
	up.index = 1
	up.pressed = false
	game._unhandled_input(up)

func _need(pass_test: bool, message: String) -> bool:
	if not pass_test:
		push_error(message)
		quit(1)
	return pass_test

func _check() -> void:
	var game = MAIN.instantiate()
	root.add_child(game)
	game._enter_adventure(true)
	await game.adventure_ready
	await _frames(10)
	if not _need(game.hero_clips.size() == 4 and game.hero_motion == &"idle", "Imported node-track locomotion not active"):
		return
	var left := game.hero_model.find_child("HipL", true, false) as Node3D
	var right := game.hero_model.find_child("HipR", true, false) as Node3D
	var arm := game.hero_model.find_child("ArmL", true, false) as Node3D
	if not _need(left != null and right != null and arm != null, "Missing rendered limb joints"):
		return
	var start: Vector3 = game.hero.position
	_touch(game, Vector2(95, 530), Vector2(95, 680))
	await _frames(22)
	var q := left.quaternion
	var qa := arm.quaternion
	var opposite := left.quaternion.angle_to(right.quaternion)
	await _frames(7)
	if not _need(game.hero.position.z > start.z + 1.0 and absf(game.hero.position.x - start.x) < 0.3 and game.hero_motion == &"walk", "Touch walk must follow the expected direction"):
		return
	if not _need(q.angle_to(left.quaternion) > 0.08 and qa.angle_to(arm.quaternion) > 0.08 and opposite > 0.18, "Legs and arms must visibly swing out of phase"):
		return
	var walk_speed: float = game.measured_speed
	_release(game)
	await _frames(12)
	if not _need(game.hero_motion == &"idle", "Releasing touch must return to idle"):
		return
	var run: Button = game.hud_controls["Koş"]
	run.toggled.emit(true)
	if not _need(run.button_pressed and run.text == "Yürü", "Run button must retain selection without a second finger"):
		return
	_touch(game, Vector2(95, 530), Vector2(95, 680))
	await _frames(29)
	if not _need(game.hero_motion == &"run" and game.measured_speed > walk_speed * 1.4, "Run must use a faster pose and movement"):
		return
	_release(game)
	await _frames(28)
	if not _need(game.hero_motion == &"idle" and game.sprint, "Run selection must survive releasing the stick, without idling in a running pose"):
		return
	game._show_menu()
	await _frames(2)
	if not _need(not game.sprint and run.text == "Koş" and not run.button_pressed, "Opening a menu must clear run selection"):
		return
	game.queue_free()
	await process_frame
	await process_frame
	print("ADVENTURE_TOUCH_MOTION_OK walk=",walk_speed)
	quit(0)
