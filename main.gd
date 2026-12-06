extends Node3D
var hero: CharacterBody3D
var cam: Camera3D
var axis := Vector2.ZERO
var finger := -1
var start := Vector2.ZERO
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
	_build_landmarks()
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
	var movement = (axis + Input.get_vector("ui_left","ui_right","ui_up","ui_down")).limit_length()
	hero.velocity.x = movement.x*5
	hero.velocity.z = movement.y*5
	if hero == null or cam == null:
		return
	hero.velocity.y -= 15*delta
	hero.move_and_slide()
	cam.position = cam.position.lerp(hero.position+Vector3(0,4,8),minf(delta*6,1))
	cam.look_at(hero.position)
