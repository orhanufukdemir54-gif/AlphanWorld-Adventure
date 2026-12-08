extends CanvasLayer
# Independent creative workshop; does not modify adventure saves.
const SAVE_PATH = "user://brick_workshop.json"
const COLORS = [Color("#e74c3c"), Color("#3498db"), Color("#f1c40f"), Color("#2ecc71"), Color("#ecf0f1"), Color("#9b59b6")]
var cells: Dictionary = {}
var buttons: Dictionary = {}
var selected := 0
var level := 0
var preview: Node3D
var orbit: Node3D
var layer_label: Label
var erase := false
var panel: PanelContainer
var message: Label
var stock_label: Label
var reward_stock: int = 0
const STARTER_STOCK = 96

func _ready():
	layer = 30
	panel = PanelContainer.new()
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var root := VBoxContainer.new()
	panel.add_child(root)
	var heading := Label.new()
	heading.text = "Alphan • Tasarım Atölyesi"
	heading.add_theme_font_size_override("font_size", 24)
	root.add_child(heading)
	stock_label = Label.new()
	stock_label.add_theme_font_size_override("font_size", 22)
	root.add_child(stock_label)
	var palette := HBoxContainer.new()
	root.add_child(palette)
	for i in range(COLORS.size()):
		var b := Button.new()
		b.text = "■"
		b.modulate = COLORS[i]
		b.custom_minimum_size = Vector2(42, 38)
		b.pressed.connect(_select.bind(i))
		palette.add_child(b)
	var viewport_box := SubViewportContainer.new()
	viewport_box.custom_minimum_size = Vector2(0, 180)
	viewport_box.stretch = true
	root.add_child(viewport_box)
	var viewport := SubViewport.new()
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	viewport_box.add_child(viewport)
	preview = Node3D.new()
	viewport.add_child(preview)
	orbit = Node3D.new()
	viewport.add_child(orbit)
	var camera := Camera3D.new()
	orbit.add_child(camera)
	camera.position = Vector3(10, 12, 16)
	camera.look_at(Vector3.ZERO)
	camera.current = true
	var light := DirectionalLight3D.new()
	viewport.add_child(light)
	light.rotation_degrees = Vector3(-55, -35, 0)
	var controls := HBoxContainer.new()
	root.add_child(controls)
	layer_label = Label.new()
	controls.add_child(layer_label)
	for action in [["Kat -", _change_level.bind(-1)], ["Kat +", _change_level.bind(1)], ["Kamera ↻", _rotate_camera]]:
		var control := Button.new()
		control.text = action[0]
		control.pressed.connect(action[1])
		controls.add_child(control)
	var grid := GridContainer.new()
	grid.columns = 12
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(grid)
	for y in range(8):
		for x in range(12):
			var key := "%d,%d" % [x,y]
			var b := Button.new()
			b.custom_minimum_size = Vector2(24,24)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.size_flags_vertical = Control.SIZE_EXPAND_FILL
			b.pressed.connect(_paint.bind(key))
			grid.add_child(b)
			buttons[key] = b
	var actions := HBoxContainer.new()
	root.add_child(actions)
	for item in [["Silgi", _eraser], ["Kaydet", _save], ["Yükle", _load], ["Kapat", _close]]:
		var b := Button.new()
		b.text = item[0]
		b.pressed.connect(item[1])
		actions.add_child(b)
	message = Label.new()
	root.add_child(message)
	_load()
	panel.hide()

func open():
	_read_adventure_rewards()
	_refresh_stock()
	panel.show()

func _close():
	panel.hide()

func _select(index: int):
	selected = index
	erase = false
	message.text = "Renk seçildi"

func _eraser():
	erase = true
	message.text = "Silgi etkin"

func _paint(key: String):
	var full_key := "%s,%d" % [key, level]
	if erase:
		cells.erase(full_key)
	else:
		if not cells.has(full_key) and cells.size() >= _stock_capacity():
			message.text = "Parçaların bitti! Macera görevlerini tamamla veya bir parçayı geri al."
			return
		cells[full_key] = selected
	_refresh()
	_save()

func _refresh():
	for key in buttons:
		var b: Button = buttons[key]
		var style := StyleBoxFlat.new()
		var full_key := "%s,%d" % [key, level]
		style.bg_color = COLORS[int(cells[full_key])] if cells.has(full_key) else Color("#25364a")
		style.corner_radius_top_left = 4
		style.corner_radius_top_right = 4
		style.corner_radius_bottom_left = 4
		style.corner_radius_bottom_right = 4
		b.add_theme_stylebox_override("normal", style)
		b.add_theme_stylebox_override("hover", style)
		b.add_theme_stylebox_override("pressed", style)

	_refresh_preview()
	_refresh_stock()

func _change_level(delta: int):
	level = clampi(level + delta, 0, 7)
	_refresh()

func _rotate_camera():
	orbit.rotate_y(PI / 4.0)

func _refresh_preview():
	layer_label.text = "Kat %d / 8" % (level + 1)
	for child in preview.get_children():
		preview.remove_child(child)
		child.queue_free()
	for key in cells:
		var parts: PackedStringArray = String(key).split(",")
		if parts.size() != 3:
			continue
		var at := Vector3(int(parts[0]) - 5.5, int(parts[2]) * 0.65, int(parts[1]) - 3.5)
		var brick := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.96, 0.65, 0.96)
		brick.mesh = mesh
		var material := StandardMaterial3D.new()
		material.albedo_color = COLORS[int(cells[key])]
		brick.material_override = material
		preview.add_child(brick)
		brick.position = at
		var stud := MeshInstance3D.new()
		var cylinder := CylinderMesh.new()
		cylinder.top_radius = 0.24
		cylinder.bottom_radius = 0.24
		cylinder.height = 0.12
		stud.mesh = cylinder
		stud.material_override = material
		brick.add_child(stud)
		stud.position.y = 0.385

func _save():
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		message.text = "Kayıt başarısız"
		return
	file.store_string(JSON.stringify(cells))
	file.close()
	message.text = "Tasarım kaydedildi"

func _load():
	cells.clear()
	if FileAccess.file_exists(SAVE_PATH):
		var data = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
		if data is Dictionary:
			for key in data:
				var parts: PackedStringArray = String(key).split(",")
				var base_key := ",".join(parts.slice(0, 2))
				var z := int(parts[2]) if parts.size() == 3 else 0
				if buttons.has(base_key) and z >= 0 and z < 8 and (data[key] is float or data[key] is int):
					var index := int(data[key])
					if index >= 0 and index < COLORS.size():
						cells["%s,%d" % [base_key, z]] = index
	_refresh()
	message.text = "Atölye hazır"

func _read_adventure_rewards() -> void:
	var cfg := ConfigFile.new()
	if cfg.load("user://alphan_progress.cfg") != OK:
		return
	var worlds: Array = cfg.get_value("progress","worlds",[])
	var quests: Array = cfg.get_value("quests","earned",[])
	var unique_worlds := {}
	for index in worlds:
		if int(index) >= 1 and int(index) <= 8:
			unique_worlds[int(index)] = true
	var unique_quests := {}
	for key in quests:
		if str(key) in ["friend","student","explorer","scholar","guardian"]:
			unique_quests[str(key)] = true
	reward_stock = unique_worlds.size() * 5 + unique_quests.size() * 2

func _stock_capacity() -> int:
	return STARTER_STOCK + reward_stock

func _refresh_stock() -> void:
	if not is_instance_valid(stock_label):
		return
	stock_label.text = "Parça: %d/%d  •  Macera ödülü: +%d" % [maxi(0,_stock_capacity()-cells.size()),_stock_capacity(),reward_stock]
