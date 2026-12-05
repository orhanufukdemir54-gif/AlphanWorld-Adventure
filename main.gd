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
	var label = Label.new()
	label.text = "ALPHAN WORLD | Adventure 0.1\nHareket etmek için ekranda sürükle"
	label.position = Vector2(24,24)
	add_child(label)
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
	hero.velocity.y -= 15*delta
	hero.move_and_slide()
	cam.position = cam.position.lerp(hero.position+Vector3(0,4,8),minf(delta*6,1))
	cam.look_at(hero.position)
