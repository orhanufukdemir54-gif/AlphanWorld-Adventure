extends Node3D
var hero: CharacterBody3D
var cam: Camera3D
var axis := Vector2.ZERO
var finger := -1
var start := Vector2.ZERO
var cat: Node3D
var mother: Node3D
var father: Node3D
var status: Label
var stars := 0
var learned := false
var coins: Array[Node3D] = []
func _ready():
	var sun = DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-60,-30,0)
	var env = WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color.SKY_BLUE
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color.WHITE
	add_child(env)
	var floor_body = StaticBody3D.new()
	add_child(floor_body)
	floor_body.position.y = -0.5
	var floor_mesh = MeshInstance3D.new()
	floor_mesh.mesh = BoxMesh.new()
	floor_mesh.mesh.size = Vector3(60,1,60)
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color.FOREST_GREEN
	floor_mesh.material_override = mat
	floor_body.add_child(floor_mesh)
	var shape = CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(60,1,60)
	floor_body.add_child(shape)
	hero = CharacterBody3D.new()
	add_child(hero)
	hero.position.y = 1
	var body = MeshInstance3D.new()
	body.mesh = CapsuleMesh.new()
	hero.add_child(body)
	body.visible = false
	_person(hero, Color.DODGER_BLUE)
	var collider = CollisionShape3D.new()
	collider.shape = CapsuleShape3D.new()
	hero.add_child(collider)
	cam = Camera3D.new()
	add_child(cam)
	cam.current = true
	cam.position = Vector3(0,5,8)
	cam.look_at(hero.position)
	var hud = CanvasLayer.new()
	add_child(hud)
	var label = Label.new()
	label.text = "ALPHAN WORLD | Adventure 0.1\nHareket etmek için ekranda sürükle"
	label.position = Vector2(24,24)
	label.add_theme_font_size_override("font_size", 28)
	hud.add_child(label)
	status = label
	_build_landmarks()
	mother = _npc("Anne", Vector3(-3,0,-3), Color.PINK)
	father = _npc("Baba", Vector3(3,0,-3), Color.NAVY_BLUE)
	cat = Node3D.new()
	add_child(cat)
	cat.position = Vector3(1,0,1)
	_part(cat, Vector3(0,0.3,0), Vector3(0.4,0.45,0.75), Color.LIGHT_GRAY)
	_part(cat, Vector3(0,0.55,-0.4), Vector3(0.4,0.4,0.4), Color.WHITE)
	for i in range(2):
		_part(cat, Vector3(-0.14+i*0.28,0.83,-0.4), Vector3(0.12,0.22,0.12), Color.GRAY)
	for i in range(8):
		var coin = Node3D.new()
		add_child(coin)
		coin.position = Vector3(sin(i*2.4)*5,0.6,-2-i*2)
		_part(coin, Vector3.ZERO, Vector3(0.45,0.45,0.15), Color.GOLD)
		coins.append(coin)
	var jump = Button.new()
	jump.text = "Zıpla"
	jump.position = Vector2(1080,590)
	jump.size = Vector2(170,90)
	hud.add_child(jump)
	jump.pressed.connect(_jump)
	var interact = Button.new()
	interact.text = "Konuş / Görev"
	interact.position = Vector2(850,590)
	interact.size = Vector2(220,90)
	hud.add_child(interact)
	interact.pressed.connect(_talk)
func _part(parent: Node3D, at: Vector3, dimensions: Vector3, tint: Color):
	var m = MeshInstance3D.new()
	var b = BoxMesh.new()
	b.size = dimensions
	m.mesh = b
	var mat = StandardMaterial3D.new()
	mat.albedo_color = tint
	m.material_override = mat
	parent.add_child(m)
	m.position = at
func _person(parent: Node3D, tint: Color):
	_part(parent, Vector3(0,0.1,0), Vector3(0.65,0.75,0.38), tint)
	_part(parent, Vector3(0,0.72,0), Vector3(0.48,0.48,0.45), Color.PEACH_PUFF)
	_part(parent, Vector3(0,0.98,0), Vector3(0.5,0.13,0.46), Color.SADDLE_BROWN)
	for i in range(2):
		var side = -1.0 if i == 0 else 1.0
		_part(parent, Vector3(side*0.19,-0.58,0), Vector3(0.24,0.65,0.3), Color.DARK_SLATE_BLUE)
		_part(parent, Vector3(side*0.43,0.08,0), Vector3(0.18,0.65,0.22), Color.PEACH_PUFF)
func _npc(title: String, at: Vector3, tint: Color) -> Node3D:
	var n = Node3D.new()
	add_child(n)
	n.position = at + Vector3.UP
	_person(n,tint)
	var tag = Label3D.new()
	tag.text = title
	tag.position.y = 1.4
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	n.add_child(tag)
	return n
func _jump():
	if hero.is_on_floor():
		hero.velocity.y = 7
func _talk():
	if hero.position.distance_to(mother.position) > 4 and hero.position.distance_to(father.position) > 4:
		status.text = "Anne veya babana yaklaş. Altın: %d/8" % stars
		return
	if learned:
		status.text = "Harika Alphan! Altınları keşfet. %d/8" % stars
		return
	var quiz = ConfirmationDialog.new()
	quiz.title = "Aile görevi"
	quiz.dialog_text = "24 taş gerekiyor. 6 taşlık kaç paket almalıyız?"
	quiz.ok_button_text = "4 paket"
	quiz.cancel_button_text = "3 paket"
	add_child(quiz)
	quiz.confirmed.connect(func(): 
		learned = true
		status.text = "Doğru! 24 ÷ 6 = 4."
		quiz.queue_free())
	quiz.canceled.connect(func():
		status.text = "İpucu: 6 + 6 + 6 + 6 = 24. Tekrar dene!"
		quiz.queue_free())
	quiz.popup_centered(Vector2i(540,220))
func _build_landmarks():
	_box(Vector3(0,0.05,0), Vector3(3,0.1,45), Color.SANDY_BROWN)
	for i in range(6):
		var x = -8.0 if i % 2 == 0 else 8.0
		var z = -12.0 + i * 4.0
		_box(Vector3(x,1.5,z), Vector3(4,3,4), Color.BISQUE)
		_box(Vector3(x,3.2,z), Vector3(4.5,0.5,4.5), Color.FIREBRICK)
	for i in range(10):
		var x = -14.0 if i % 2 == 0 else 14.0
		var z = -18.0 + i * 4.0
		_box(Vector3(x,1,z), Vector3(0.6,2,0.6), Color.SADDLE_BROWN)
		var crown = MeshInstance3D.new()
		crown.mesh = SphereMesh.new()
		crown.scale = Vector3(2,2.5,2)
		var material = StandardMaterial3D.new()
		material.albedo_color = Color.DARK_GREEN
		crown.material_override = material
		add_child(crown)
		crown.position = Vector3(x,3,z)
func _box(at: Vector3, dimensions: Vector3, tint: Color):
	var mesh = MeshInstance3D.new()
	var geometry = BoxMesh.new()
	geometry.size = dimensions
	mesh.mesh = geometry
	var material = StandardMaterial3D.new()
	material.albedo_color = tint
	mesh.material_override = material
	add_child(mesh)
	mesh.position = at
func _input(event):
	if event is InputEventScreenTouch:
		if event.pressed and finger == -1:
			finger = event.index
			start = event.position
		elif not event.pressed and event.index == finger:
			finger = -1
			axis = Vector2.ZERO
	if event is InputEventScreenDrag and event.index == finger:
		axis = ((event.position-start)/90.0).limit_length()
func _physics_process(delta):
	if hero == null or cam == null:
		return
	var movement = (axis + Input.get_vector("ui_left","ui_right","ui_up","ui_down")).limit_length()
	hero.velocity.x = movement.x*5
	hero.velocity.z = movement.y*5
	if hero == null or cam == null:
		return
	hero.velocity.y -= 15*delta
	hero.move_and_slide()
	hero.position.x = clampf(hero.position.x,-27,27)
	hero.position.z = clampf(hero.position.z,-27,27)
	if cat != null:
		var target = Vector3(hero.position.x,0,hero.position.z)+Vector3(1,0,1)
		if cat.position.distance_to(target)>1:
			cat.position = cat.position.move_toward(target,delta*3)
	for coin in coins.duplicate():
		coin.rotate_y(delta*2)
		if hero.position.distance_to(coin.position)<1.2:
			coins.erase(coin)
			coin.queue_free()
			stars += 1
			status.text = "Alphan | Altın: %d/8" % stars
	cam.position = cam.position.lerp(hero.position+Vector3(0,4,8),minf(delta*6,1))
	cam.look_at(hero.position)
