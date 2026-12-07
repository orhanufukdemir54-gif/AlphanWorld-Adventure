extends CanvasLayer
# Independent creative workshop; does not modify adventure saves.
const SAVE_PATH = "user://brick_workshop.json"
const COLORS = [Color("#e74c3c"), Color("#3498db"), Color("#f1c40f"), Color("#2ecc71"), Color("#ecf0f1"), Color("#9b59b6")]
var cells: Dictionary = {}
var buttons: Dictionary = {}
var selected := 0
var erase := false
var panel: PanelContainer
var message: Label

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
	var palette := HBoxContainer.new()
	root.add_child(palette)
	for i in range(COLORS.size()):
		var b := Button.new()
		b.text = "■"
		b.modulate = COLORS[i]
		b.custom_minimum_size = Vector2(42, 38)
		b.pressed.connect(_select.bind(i))
		palette.add_child(b)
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
	if erase:
		cells.erase(key)
	else:
		cells[key] = selected
	_refresh()

func _refresh():
	for key in buttons:
		var b: Button = buttons[key]
		var style := StyleBoxFlat.new()
		style.bg_color = COLORS[int(cells[key])] if cells.has(key) else Color("#25364a")
		style.corner_radius_top_left = 4
		style.corner_radius_top_right = 4
		style.corner_radius_bottom_left = 4
		style.corner_radius_bottom_right = 4
		b.add_theme_stylebox_override("normal", style)
		b.add_theme_stylebox_override("hover", style)
		b.add_theme_stylebox_override("pressed", style)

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
				if buttons.has(key) and (data[key] is float or data[key] is int):
					var index := int(data[key])
					if index >= 0 and index < COLORS.size():
						cells[key] = index
	_refresh()
	message.text = "Atölye hazır"
