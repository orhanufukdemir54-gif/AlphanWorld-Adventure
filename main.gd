extends Node3D
var menu_layer: CanvasLayer
var menu_open := true
var world_ready := false
var world_loading := false
var menu_status: Label
var menu_buttons: Array[Button] = []
var menu_shadows := true
var menu_music := true
var music_level := 70
var effects_level := 85
const AUDIO_SETTINGS_PATH := "user://adventure_audio.cfg"
var menu_click: AudioStreamPlayer
signal adventure_ready
const SAVE_PATHS := ["user://alphan_progress.cfg", "user://alphan_progress.backup.cfg", "user://alphan_progress.cfg.bak"]
var world_index := 0
var pet_bond := 0
var adventure_xp := 0
var power_cooldown := 0.0
var power_time := 0.0
var profile_label: Label
var family_visits := 0
# Optional neighborhood chapter; kept independent of existing school and XP.
const TRAIL_POINTS := [Vector3(0,0.2,13.2), Vector3(0,0.2,6.3), Vector3(0,0.2,-3.5)]
const TRAIL_PLACES := ["Okul önü", "Mahalle yolu", "Ev kapısı"]
const TRAIL_CLUES := ["Bıdık burada durmuş. Bir sonraki iz mahalle yolunda!", "İzler eve gidiyor. Son pati izini kapıda ara.", "Bıdık seni evde bekliyormuş!"]
var trail_stage := 0
var trail_beacon: Node3D
var family_dialog: AcceptDialog
var family_bubble: Label3D
var family_bubble_time := 0.0
var world_rewards: Array[Node3D] = []
var challenge_dialog: AcceptDialog
var reward_dialog: AcceptDialog
var reward_sound: AudioStreamPlayer
var adventure_music: AudioStreamPlayer
var world_completed: Array[int] = []
var world_tasks := ["", "Ormanın ışıklarını bul", "Çöl taşlarını topla", "Ay kristallerini keşfet", "Yıldızları topla", "Deney parçalarını bul", "Kelime yıldızlarını bul", "Tohumları topla", "Hikâye parçalarını bul"]
var world_zone: Node3D
var forest_animals: Array[Node3D] = []
var forest_clock := 0.0
var world_dialog: AcceptDialog
var destinations := ["Mahalle", "Orman", "Çöl", "Ay", "Matematik Krallığı", "Bilim Gezegeni", "İngilizce Macera Şehri", "Yaşam Vadisi", "Türkçe Hikâye Ormanı"]
var mission_label: Label
var map_view: Control
var map_player: ColorRect
var map_target: ColorRect
var mission_marker: Label3D
const SCHOOL_TARGET := Vector3(0.0, 1.0, 20.0)
var school_wayfinding_signs: Array[Label3D] = []
var hero: CharacterBody3D
var cam: Camera3D
var axis := Vector2.ZERO
var finger := -1
var camera_finger := -1
var camera_yaw := 0.0
var camera_distance := 6.5
var camera_focus := Vector3.ZERO
var camera_focus_ready := false
var stick_base: Panel
var stick_knob: Panel
var sprint := false
var start := Vector2.ZERO
var cat: Node3D
var hero_animation: AnimationPlayer
var hero_clips: Dictionary = {}
var hero_motion := &""
var run_control: Button
var measured_speed := 0.0
var hero_model: Node3D
var hero_rig: Skeleton3D
var gait_bones: Dictionary = {}
var gait_rest: Dictionary = {}
var gait_phase := 0.0
var gait_blend := 0.0
var hero_idle_phase := 0.0
var cat_animation: AnimationPlayer
var mother: Node3D
var father: Node3D
var status: Label
var stars := 0
var walk_time := 0.0
var patrol_time := 0.0
var daylight: DirectionalLight3D
var atmosphere: WorldEnvironment
var world_clock := 8.0
var pet_energy := 100.0
var pet_hunger := 20.0
var world_info: Label
var car: Node3D
var driving := false
var limbs: Array[Node3D] = []
var learned := false
var lesson_index := 0
var school_quiz: ConfirmationDialog
var school_review := 0
var school_feedback: AcceptDialog
var school_attempts := 0
var school_correct := 0
var subject_progress: Dictionary = {}
var academic_grade := 4
var academic_dialog: AcceptDialog
var lessons := [
	["Matematik", "24 taş gerekiyor. 6 taşlık kaç paket almalıyız?", "4 paket", "3 paket", "24 ÷ 6 = 4"],
	["Fen", "Lambanın yanması için devre nasıl olmalı?", "Kapalı devre", "Açık devre", "Kapalı devrede akım dolaşır."],
	["İngilizce", "Bıdık su istiyor. İngilizce su nedir?", "Water", "Milk", "Water = su."],
	["Hayat bilgisi", "Nereden karşıya geçmeliyiz?", "Yaya geçidi", "Araçların arasından", "Güvenli geçiş için yaya geçidini kullan."],
	["Türkçe", "Mutlu kelimesinin eş anlamlısı nedir?", "Sevinçli", "Üzgün", "Mutlu ve sevinçli yakın anlamlıdır."],
	["Matematik", "36 kitabı 4 rafa eşit dağıt. Her rafta kaç kitap olur?", "9", "8", "36 ÷ 4 = 9."],
	["Fen", "Buz ısındığında ne olur?", "Erir", "Donar", "Buz ısı alarak sıvı suya dönüşür."],
	["İngilizce", "Kütüphanede kitap arıyorsun. Kitap İngilizce nedir?", "Book", "Chair", "Book = kitap."],
	["Sosyal bilgiler", "Bir arkadaşın konuşurken ne yapmalısın?", "Dinlemeliyim", "Sözünü kesmeliyim", "Dinlemek karşılıklı saygıyı gösterir."],
	["Matematik", "Bir saatin dörtte biri kaç dakikadır?", "15", "25", "60 ÷ 4 = 15 dakika."],
	["Fen", "Bitkiler büyümek için hangisine ihtiyaç duyar?", "Su ve ışık", "Plastik", "Bitkiler su ve ışığa ihtiyaç duyar."],
	["Türkçe", "Hangisi soru cümlesidir?", "Nereye gidiyorsun?", "Okula gidiyorum.", "Soru cümlesi soru işaretiyle biter."],
	["İngilizce", "I am happy ne demektir?", "Mutluyum", "Yorgunum", "Happy = mutlu."],
	["Matematik", "125 + 275 kaç eder?", "400", "350", "125 + 275 = 400."],
	["Sosyal bilgiler", "Atıkları geri dönüşüm için nasıl ayırırız?", "Türlerine göre", "Hepsini karıştırarak", "Kağıt, cam ve plastik ayrı toplanabilir."],
	["Matematik","Köy yolunun 3/8'i yapıldı. Kalan kısmı nedir?","5/8","3/8","8/8 - 3/8 = 5/8."],
	["Fen","Dünya kendi ekseni etrafında dönünce ne oluşur?","Gece ve gündüz","Mevsimler","Bir dönüş yaklaşık 24 saat sürer."],
	["Türkçe","Bıdık yağmur başladığı için eve girdi. Eve girişinin nedeni nedir?","Yağmur","Acıkması","Çünkü yağmur başladı."],
	["İngilizce","Robotuna sola dön demek için ne söylersin?","Turn left","Turn right","Left sol, right sağ demektir."],
	["Sosyal bilgiler","Güneş hangi yönden doğar?","Doğu","Batı","Güneş doğudan doğar."],
	["İnsan hakları","Köy meclisinde herkesin fikri nasıl karşılanmalı?","Saygıyla dinlenmeli","Yalnızca başkan konuşmalı","Katılım ve eşitlik önemlidir."],
	["Trafik güvenliği","Bisiklet sürerken başını ne korur?","Kask","Atkı","Kask başı korur."],
	["Görsel sanatlar","Sarı ve mavi boya karışınca genellikle hangi renk oluşur?","Yeşil","Mor","Sarı ve mavi yeşil oluşturur."],
	["Müzik","Bir melodide düzenli vuruşlara ne denir?","Ritim","Renk","Ritim seslerin zaman düzenidir."],
	["Beden eğitimi","Spor öncesinde ne yapmalıyız?","Isınma","Aniden hızlı koşma","Isınma vücudu harekete hazırlar."],
	["Din kültürü","İhtiyacı olan komşumuza yardım etmek hangi davranıştır?","Yardımlaşma","Bencillik","Yardımlaşma güzel bir davranıştır."],
	["Matematik","6 metreye 4 metre bahçenin alanı kaç metrekaredir?","24","20","Alan = 6 × 4 = 24."],
	["Fen","Mıknatıs hangisini çeker?","Demir çivi","Tahta kaşık","Demir mıknatıstan etkilenir."],
	["Fen","Bir cismin kütlesini hangi araçla ölçeriz?","Terazi","Termometre","Terazi kütleyi ölçer."],
	["Matematik","Bir ev için 125 tuğla, okul için 375 tuğla gerekiyor. Toplam?","500","450","125 + 375 = 500."],
	["Matematik","48 metrelik çiti 6 eşit parçaya ayır. Her parça?","8 m","6 m","48 ÷ 6 = 8."],
	["Matematik","Bir karenin kenarı 9 m. Çevresi?","36 m","81 m","Çevre 4 × 9 = 36."],
	["Matematik","2500 gram kaç kilogram ve gramdır?","2 kg 500 g","25 kg","1000 gram bir kilogramdır."],
	["Fen","Dünya Güneş çevresindeki dolanımını yaklaşık ne kadar sürede tamamlar?","1 yıl","1 gün","Yaklaşık 365 gün sürer."],
	["Fen","Kayaçların ekonomik değeri olanlarına ne denir?","Maden","Bulut","Madenler ekonomik değeri olan doğal kaynaklardır."],
	["Fen","Hangi besin protein bakımından zengindir?","Yumurta","Şeker","Yumurta protein içerir."],
	["Fen","Pil, ampul ve kabloya ek olarak devreyi açıp kapatan parça?","Anahtar","Mıknatıs","Anahtar devreyi kontrol eder."],
	["Türkçe","Köyün yolları tertemizdi. Tertemiz sözcüğü neyi vurgular?","Temizliğin derecesini","Yolun uzunluğunu","Pekiştirme anlamı güçlendirir."],
	["Türkçe","Alphan kitap okudu ve not aldı. Kaç eylem var?","İki","Bir","Okudu ve aldı."],
	["İngilizce","Robotuna dur demek için hangi komutu verirsin?","Stop","Jump","Stop dur demektir."],
	["İngilizce","I can swim ne demektir?","Yüzebilirim","Koşabilirim","Swim yüzmek demektir."],
	["Sosyal bilgiler","Aile geçmişini öğrenmek için hangi kaynak yararlıdır?","Eski aile fotoğrafları","Hava tahmini","Fotoğraflar geçmişe dair kanıt sağlar."],
	["Sosyal bilgiler","Deprem sırasında bina içindeysen ne yapmalısın?","Çök, kapan, tutun","Merdivene koş","Güvenli yerde çök, kapan, tutun."],
	["İnsan hakları","Köyde anlaşmazlık olursa ilk ne yapılmalı?","Konuşarak çözüm aranmalı","Kavga edilmeli","Barışçıl çözüm herkesin hakkını gözetir."]
]
var coins: Array[Node3D] = []
var brick_workshop: CanvasLayer

func _ready():
	_load_audio_settings()
	_show_menu()
	print("ADVENTURE_MENU_READY ms=", Time.get_ticks_msec())

func _enter_adventure(fresh: bool) -> void:
	if world_loading:
		return
	if not world_ready:
		var start_ms := Time.get_ticks_msec()
		world_loading = true
		for button in menu_buttons:
			button.disabled = true
		await _boot_step("Mahalle hazırlanıyor…")
		# The menu covers the main viewport while the world is built.
		# Keep its separate 3D preview and the 2D progress display running.
		var boot_viewport := get_viewport()
		var previous_3d_state := boot_viewport.disable_3d
		boot_viewport.disable_3d = true
		await _build_world()
		boot_viewport.disable_3d = previous_3d_state
		world_ready = true
		world_loading = false
		print("ADVENTURE_WORLD_READY ms=", Time.get_ticks_msec(), " load_ms=", Time.get_ticks_msec() - start_ms)
	if fresh:
		_new_adventure()
	else:
		_close_menu()
	adventure_ready.emit()

func _boot_step(message: String) -> void:
	menu_status.text = message
	await get_tree().process_frame
	await get_tree().process_frame

func _build_world() -> void:
	var sun = DirectionalLight3D.new()
	add_child(sun)
	daylight = sun
	sun.shadow_enabled = menu_shadows
	sun.directional_shadow_max_distance = 45.0
	sun.rotation_degrees = Vector3(-48,-35,0)
	sun.light_color = Color(1.0,0.91,0.77)
	sun.light_energy = 1.25
	var env = WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_SKY
	var sky = Sky.new()
	var sky_material = ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.19,0.43,0.72)
	sky_material.sky_horizon_color = Color(0.82,0.88,0.94)
	sky.sky_material = sky_material
	env.environment.sky = sky
	env.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment.background_color = Color.SKY_BLUE
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.72,0.82,1.0)
	env.environment.ambient_light_energy = 0.72
	env.environment.fog_enabled = true
	env.environment.fog_light_color = Color(0.72,0.80,0.89)
	env.environment.fog_density = 0.003
	env.environment.adjustment_enabled = true
	env.environment.adjustment_saturation = 0.94
	add_child(env)
	atmosphere = env
	var floor_body = StaticBody3D.new()
	add_child(floor_body)
	floor_body.position.y = -0.5
	var floor_mesh = MeshInstance3D.new()
	floor_mesh.mesh = BoxMesh.new()
	floor_mesh.mesh.size = Vector3(60,1,60)
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.44,0.58,0.30)
	var noise = FastNoiseLite.new()
	noise.frequency = 0.035
	var texture = NoiseTexture2D.new()
	texture.width = 512
	texture.height = 512
	texture.noise = noise
	texture.seamless = true
	mat.albedo_texture = texture
	mat.uv1_scale = Vector3(18,18,18)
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
	cam.fov = 58.0
	add_child(cam)
	cam.current = true
	cam.position = Vector3(0,5,8)
	cam.look_at(hero.position)
	var hud = CanvasLayer.new()
	hud.hide()
	add_child(hud)
	var label = Label.new()
	label.text = "ALPHAN WORLD | V1.0 PREMIUM\nHareket etmek için ekranda sürükle"
	label.position = Vector2(24,24)
	label.add_theme_font_size_override("font_size", 28)
	hud.add_child(label)
	status = label
	await _boot_step("Mahalle hazırlanıyor…")
	_build_landmarks()
	mother = _npc("Anne", Vector3(-2,0,-7), Color.PINK)
	father = _npc("Baba", Vector3(2,0,-7), Color.NAVY_BLUE)
	mother.hide()
	father.hide()
	_bind_family_animation(mother)
	_bind_family_animation(father)
	cat = Node3D.new()
	add_child(cat)
	cat.position = Vector3(1,0,1)
	var cat_scene = load("res://Bidik_V1.glb") as PackedScene
	var cat_model = cat_scene.instantiate() as Node3D
	cat.add_child(cat_model)
	cat_model.rotation.y = PI
	cat_animation = cat_model.find_child("AnimationPlayer",true,false) as AnimationPlayer
	if cat_animation != null:
		print("BIDIK_ANIMATIONS ",cat_animation.get_animation_list())
	print("BIDIK_MODEL_READY")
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
	var pet = Button.new()
	pet.text = "Bıdık"
	pet.position = Vector2(650,590)
	pet.size = Vector2(180,90)
	hud.add_child(pet)
	pet.pressed.connect(_care_pet)
	world_info = Label.new()
	world_info.position = Vector2(24,110)
	world_info.add_theme_font_size_override("font_size",22)
	hud.add_child(world_info)
	await _boot_step("Ev hazırlanıyor…")
	_build_home()
	_apply_home_surface_upgrade()
	_build_my_life_room()
	_build_furniture_detail()
	_build_home_living_annex()
	brick_workshop = preload("res://my_life/brick_workshop.gd").new()
	add_child(brick_workshop)
	var workshop_sign := Label3D.new()
	workshop_sign.text = "Tasarım Atölyesi\nKonuş / Görev"
	workshop_sign.position = Vector3(2, 1.5, -8)
	workshop_sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(workshop_sign)
	await _boot_step("Park hazırlanıyor…")
	_build_park()
	_build_signature_park()
	_setup_park_ball()
	_setup_park_rides()
	_build_transport()
	_detail_neighborhood()
	_upgrade_neighborhood_streets()
	await _boot_step("Okul hazırlanıyor…")
	_build_school()
	_spawn_living_neighborhood()
	_spawn_ambient_traffic()
	_build_premium_landscape()
	var drive = Button.new()
	drive.text = "Araç"
	drive.position = Vector2(460,590)
	drive.size = Vector2(180,90)
	hud.add_child(drive)
	drive.pressed.connect(_toggle_car)
	var worlds_button = Button.new()
	worlds_button.text = "Dünyalar"
	worlds_button.position = Vector2(470,24)
	worlds_button.size = Vector2(180,64)
	hud.add_child(worlds_button)
	worlds_button.pressed.connect(_choose_world)
	_setup_adventure_hud(hud)
	_setup_mobile_controls(hud)
	_setup_progression(hud)
	_setup_story(hud)
	_setup_reward_sound()
	_setup_adventure_music()
	_upgrade_hud(hud)
	_setup_return_navigation(hud)
	_setup_premium_map(hud)
	_install_hud_layout(hud)
	_load_progress()
	_setup_memory_bird()
	_setup_sky_treasures()
	_setup_village()
	_setup_social_neighborhood()
	_apply_premium_outfit()
	assert(is_instance_valid(mother) and is_instance_valid(father) and is_instance_valid(cat) and is_instance_valid(car))
	assert(coins.size() == 8)
	hud.show()
func _show_menu():
	if is_instance_valid(menu_layer) and not menu_layer.is_queued_for_deletion():
		return
	menu_open = true
	get_window().content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	menu_buttons.clear()
	axis = Vector2.ZERO
	finger = -1
	menu_layer = CanvasLayer.new()
	menu_layer.layer = 20
	add_child(menu_layer)
	var bg := ColorRect.new()
	bg.color = Color("#101e32")
	menu_layer.add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var art := Control.new()
	bg.add_child(art)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.draw.connect(func():
		var w := art.size.x
		var h := art.size.y
		for i in range(32):
			var t := float(i)/32.0
			art.draw_rect(Rect2(0,h*t,w,h/32.0+1),Color("#0b1c33").lerp(Color("#4b7987"),t))
		# Keep sunset light beside the landscape, clear of the title.
		var sunset := Vector2(w*0.437,h*0.437)
		for i in range(6):
			art.draw_circle(sunset,h*(0.080-float(i)*0.005),Color(0.99,0.72,0.39,0.038))
		art.draw_circle(sunset,h*0.045,Color("#e0ab6f"))
		for i in range(32):
			var x := w*(0.025 + fposmod(float(i)*0.0713,0.472))
			var y := h*(0.030 + fposmod(float(i)*0.0929,0.37))
			art.draw_circle(Vector2(x,y),1.0+float(i%3)*0.26,Color(0.83,0.91,1.0,0.19+float(i%4)*0.065))
		for i in range(3):
			var y := h*(0.55+float(i)*0.13)
			var points := PackedVector2Array([Vector2(0,h),Vector2(0,y),Vector2(w*0.12,y-h*0.20),Vector2(w*0.28,y-h*0.04),Vector2(w*0.43,y-h*0.22),Vector2(w*0.61,y),Vector2(w,h),Vector2(0,h)])
			art.draw_colored_polygon(points,[Color("#526e7c"),Color("#365866"),Color("#203f4c")][i])
		# Layered riverside town silhouette, behind the title and character preview.
		var river := PackedVector2Array([Vector2(0,h*0.83),Vector2(w*0.51,h*0.72),Vector2(w*0.51,h),Vector2(0,h)])
		art.draw_colored_polygon(river,Color("#315f70"))
		for i in range(8):
			var x := w*(0.025+float(i)*0.06)
			var y := h*(0.72+0.025*sin(float(i)*2.0))
			var bw := w*0.048
			var bh := h*0.09
			art.draw_rect(Rect2(x,y-bh,bw,bh),Color("#d9c6a4"))
			art.draw_colored_polygon(PackedVector2Array([Vector2(x-bw*0.12,y-bh),Vector2(x+bw*0.5,y-bh-h*0.045),Vector2(x+bw*1.12,y-bh)]),Color("#794c46"))
			for j in range(2):
				art.draw_rect(Rect2(x+bw*(0.18+float(j)*0.45),y-bh*0.72,bw*0.19,bh*0.35),Color("#334956"))
		for i in range(12):
			var x := w*float(i)*0.043
			var y := h*(0.89+0.035*sin(float(i)*1.8))
			art.draw_line(Vector2(x,y),Vector2(x+w*0.035,y),Color(0.75,0.85,0.83,0.3),2)
		for i in range(24):
			var t := float(i)/24.0
			art.draw_rect(Rect2(w*0.51,h*t,w*0.49,h/24.0+1),Color("#122740").lerp(Color("#0c1728"),t))
		art.draw_line(Vector2(w*0.51,0),Vector2(w*0.51,h),Color("#b38c50"),2)
	)
	art.resized.connect(art.queue_redraw)
	var preview := SubViewportContainer.new()
	bg.add_child(preview)
	preview.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	var layout_preview := func():
		preview.position = bg.size * Vector2(0.035,0.52)
		preview.size = bg.size * Vector2(0.455,0.46)
	bg.resized.connect(layout_preview)
	layout_preview.call_deferred()
	preview.stretch = true
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var viewport := SubViewport.new()
	viewport.own_world_3d = true
	viewport.size = Vector2i(640,280)
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	viewport.msaa_3d = Viewport.MSAA_DISABLED
	preview.add_child(viewport)
	var stage := Node3D.new()
	viewport.add_child(stage)
	var camera := Camera3D.new()
	stage.add_child(camera)
	camera.position = Vector3(0,1.4,5.5)
	camera.look_at(Vector3(0,0.85,0))
	camera.current = true
	camera.fov = 42.0
	var light := DirectionalLight3D.new()
	stage.add_child(light)
	light.rotation_degrees = Vector3(-35,-30,0)
	light.light_energy = 1.5
	var fill := OmniLight3D.new()
	stage.add_child(fill)
	fill.position = Vector3(-2,2,3)
	fill.light_energy = 1.2
	_fill_menu_preview.call_deferred(stage)
	var emblem := TextureRect.new()
	var logo := Image.new()
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="240" height="240" viewBox="0 0 240 240"><circle cx="120" cy="120" r="108" fill="#142b42" stroke="#efc77d" stroke-width="5"/><circle cx="120" cy="120" r="92" fill="#315d70"/><circle cx="154" cy="76" r="24" fill="#f8d48b"/><path d="M30 153L89 67L123 118L150 91L210 153V184H30Z" fill="#91b6b2"/><path d="M30 164L90 112L132 164L174 129L210 164V190H30Z" fill="#244b50"/><path d="M83 180L120 87L157 180H139L120 130L101 180Z" fill="#fff0ca"/><path d="M108 158H132" stroke="#efc77d" stroke-width="8"/></svg>'
	if logo.load_svg_from_string(svg) == OK:
		emblem.texture = ImageTexture.create_from_image(logo)
	emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var brand := VBoxContainer.new()
	bg.add_child(brand)
	brand.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	var layout_brand := func():
		brand.position = bg.size * Vector2(0.045,0.045)
		brand.size = bg.size * Vector2(0.435,0.525)
	bg.resized.connect(layout_brand)
	layout_brand.call_deferred()
	brand.add_theme_constant_override("separation",8)
	emblem.custom_minimum_size = Vector2(0,105)
	brand.add_child(emblem)
	_signature_menu_label(brand,"ALPHAN WORLD",49,Color("#fff0ca"))
	_signature_menu_label(brand,"A D V E N T U R E",23,Color("#efc77d"))
	_signature_menu_label(brand,"Evinden başlayan büyük macera",21,Color.WHITE)
	var column := VBoxContainer.new()
	bg.add_child(column)
	column.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	var layout_column := func():
		column.position = bg.size * Vector2(0.56,0.13)
		column.size = bg.size * Vector2(0.39,0.82)
	bg.resized.connect(layout_column)
	layout_column.call_deferred()
	column.add_theme_constant_override("separation",12)
	_signature_menu_label(column,"MACERAN SENİ BEKLİYOR",22,Color("#efc77d"))
	_signature_menu_label(column,"Hoş geldin, Alphan!",34,Color.WHITE)
	var has_save := _read_progress() != null
	var has_files := _has_progress_files()
	var resume := _signature_menu_button(column,"▶  Maceraya devam et",true)
	resume.disabled = not has_save
	resume.pressed.connect(_enter_adventure.bind(false))
	var fresh := _signature_menu_button(column,"+  Yeni macera",not has_save)
	fresh.pressed.connect(func():
		if not has_files:
			_enter_adventure(true)
			return
		var confirm := ConfirmationDialog.new()
		_apply_dialog_theme(confirm)
		confirm.title = "Yeni macera"
		confirm.dialog_text = "Mevcut ilerlemen sıfırlanabilir. Devam etmek istiyor musun?"
		confirm.ok_button_text = "Yeni macera başlat"
		confirm.cancel_button_text = "Vazgeç"
		add_child(confirm)
		confirm.confirmed.connect(func(): 
			confirm.queue_free()
			_enter_adventure(true)
		)
		confirm.canceled.connect(confirm.queue_free)
		confirm.popup_centered(Vector2i(580,240))
	)
	_signature_menu_button(column,"Ayarlar",false).pressed.connect(_menu_settings)
	_signature_menu_label(column,"Canım oğluma, babasından sevgiyle…",16,Color("#b8c6d4"))
	_signature_menu_label(column,"SÜRÜM " + str(ProjectSettings.get_setting("application/config/version")),14,Color("#9aafc2"))
	menu_status = Label.new()
	menu_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu_status.add_theme_font_size_override("font_size", 18)
	column.add_child(menu_status)
	bg.modulate.a = 0.0
	create_tween().tween_property(bg,"modulate:a",1.0,0.45)

func _fill_menu_preview(stage: Node3D) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_instance_valid(stage) or world_loading:
		return
	for item in [["res://Alphan_Animated.glb",Vector3(-0.35,0,0),1.0],["res://Bidik_V1.glb",Vector3(0.9,0,0.3),0.7]]:
		var path: String = item[0]
		if ResourceLoader.load_threaded_request(path, "PackedScene") == OK:
			while ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				await get_tree().process_frame
				if not is_instance_valid(stage) or world_loading:
					return
			if not is_instance_valid(stage) or world_loading:
				return
			var packed := ResourceLoader.load_threaded_get(path) as PackedScene
			if packed:
				var model := packed.instantiate() as Node3D
				if model:
					stage.add_child(model)
					model.position = item[1]
					model.scale *= float(item[2])
					var motion := model.create_tween().set_loops()
					motion.tween_property(model,"rotation:y",0.15,2.5).set_trans(Tween.TRANS_SINE)
					motion.tween_property(model,"rotation:y",-0.15,2.5).set_trans(Tween.TRANS_SINE)

func _signature_menu_label(parent: VBoxContainer, value: String, font_size: int, tint: Color) -> void:
	var label := Label.new()
	label.text = value
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size",font_size)
	label.add_theme_color_override("font_color",tint)
	parent.add_child(label)

func _signature_menu_button(parent: VBoxContainer, value: String, primary: bool) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size.y = 66
	button.add_theme_font_size_override("font_size",24)
	for state in ["normal","hover","pressed","disabled","focus"]:
		var style := StyleBoxFlat.new()
		style.set_corner_radius_all(12)
		style.set_border_width_all(1)
		style.border_color = Color("#d8b16c") if primary else Color("#49647e")
		style.bg_color = Color("#d8b16c") if primary else Color("#20364e")
		if state == "hover":
			style.bg_color = style.bg_color.lightened(0.13)
		elif state == "pressed":
			style.bg_color = style.bg_color.darkened(0.16)
		elif state == "disabled":
			style.bg_color = Color("#29384a")
		elif state == "focus":
			style.bg_color = Color.TRANSPARENT
			style.set_border_width_all(2)
		button.add_theme_stylebox_override(state,style)
	button.pressed.connect(_signature_menu_click)
	for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		button.add_theme_color_override(state,Color("#172435") if primary else Color.WHITE)
	button.add_theme_color_override("font_disabled_color",Color("#8292a3"))
	parent.add_child(button)
	menu_buttons.append(button)
	return button

func _signature_menu_click() -> void:
	if effects_level == 0:
		return
	if not is_instance_valid(menu_click):
		menu_click = AudioStreamPlayer.new()
		menu_click.stream = load("res://audio/menu_click.wav")
		add_child(menu_click)
	menu_click.volume_db = _audio_db(effects_level) - 5.0
	menu_click.play()

func _audio_db(level: int) -> float:
	return linear_to_db(float(maxi(level, 1)) / 100.0)

func _load_audio_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(AUDIO_SETTINGS_PATH) != OK:
		return
	var music = cfg.get_value("audio", "music", 70)
	var effects = cfg.get_value("audio", "effects", 85)
	var enabled = cfg.get_value("audio", "music_enabled", true)
	music_level = clampi(music, 0, 100) if music is int else 70
	effects_level = clampi(effects, 0, 100) if effects is int else 85
	menu_music = enabled if enabled is bool else true

func _save_audio_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "music", music_level)
	cfg.set_value("audio", "effects", effects_level)
	cfg.set_value("audio", "music_enabled", menu_music)
	if cfg.save(AUDIO_SETTINGS_PATH) != OK:
		push_warning("Macera ses ayarları kaydedilemedi")

func _apply_audio_settings() -> void:
	if is_instance_valid(adventure_music):
		adventure_music.volume_db = _audio_db(music_level)
		if menu_music and music_level > 0:
			if not adventure_music.playing:
				adventure_music.play()
		elif adventure_music.playing:
			adventure_music.stop()
	if is_instance_valid(reward_sound):
		reward_sound.volume_db = _audio_db(effects_level)
		if effects_level == 0:
			reward_sound.stop()
	if is_instance_valid(menu_click):
		menu_click.volume_db = _audio_db(effects_level) - 5.0
		if effects_level == 0:
			menu_click.stop()

func _settings_slider(parent: VBoxContainer, label: String, value: int, change: Callable) -> HSlider:
	var caption := Label.new()
	caption.text = "%s: %d%%" % [label, value]
	parent.add_child(caption)
	var slider := HSlider.new()
	slider.max_value = 100
	slider.step = 1
	slider.value = value
	slider.custom_minimum_size = Vector2(360,32)
	slider.value_changed.connect(func(new_value):
		caption.text = "%s: %d%%" % [label, int(new_value)]
		change.call(int(new_value))
		_apply_audio_settings()
	)
	parent.add_child(slider)
	return slider


func _new_adventure():
	lesson_index = 0
	school_review = 0
	school_attempts = 0
	school_correct = 0
	learned = false
	adventure_xp = 0
	pet_bond = 0
	family_visits = 0
	trail_stage = 0
	world_completed.clear()
	pet_energy = 100
	pet_hunger = 20
	world_clock = 8
	_save_progress()
	_close_menu()
func _close_menu():
	axis = Vector2.ZERO
	finger = -1
	menu_open = false
	get_window().content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	menu_layer.queue_free()
func _menu_settings():
	var dialog := AcceptDialog.new()
	_apply_dialog_theme(dialog)
	dialog.title = "Macera ayarları"
	dialog.ok_button_text = "Tamam"
	var settings := VBoxContainer.new()
	settings.add_theme_constant_override("separation",18)
	dialog.add_child(settings)
	var toggle := CheckButton.new()
	toggle.text = "Dinamik gölgeler"
	toggle.button_pressed = menu_shadows
	toggle.toggled.connect(func(enabled):
		menu_shadows = enabled
		if is_instance_valid(daylight):
			daylight.shadow_enabled = enabled
	)
	settings.add_child(toggle)
	var music_toggle := CheckButton.new()
	music_toggle.text = "Macera müziği"
	music_toggle.button_pressed = menu_music
	music_toggle.toggled.connect(func(enabled):
		menu_music = enabled
		_apply_audio_settings()
	)
	settings.add_child(music_toggle)
	_settings_slider(settings, "Müzik seviyesi", music_level, func(value): music_level = value)
	_settings_slider(settings, "Ödül ve düğme sesleri", effects_level, func(value): effects_level = value)
	add_child(dialog)
	var close := func():
		_save_audio_settings()
		dialog.queue_free()
	dialog.confirmed.connect(close)
	dialog.canceled.connect(close)
	dialog.popup_centered(Vector2i(560,400))

func _setup_adventure_hud(hud: CanvasLayer):
	var back = Button.new()
	back.text = "Ana Menü"
	back.position = Vector2(1050,24)
	back.size = Vector2(200,64)
	back.add_theme_font_size_override("font_size",26)
	hud.add_child(back)
	back.pressed.connect(func(): 
		_save_progress()
		_show_menu()
	)
	status.add_theme_color_override("font_outline_color",Color.BLACK)
	status.add_theme_constant_override("outline_size",8)
	world_info.add_theme_color_override("font_outline_color",Color.BLACK)
	world_info.add_theme_constant_override("outline_size",7)
	var panel = Panel.new()
	panel.position = Vector2(24,170)
	panel.custom_minimum_size = Vector2(440,96)
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.025,0.055,0.09,0.92)
	style.set_corner_radius_all(12)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel",style)
	hud.add_child(panel)
	mission_label = Label.new()
	mission_label.add_theme_font_size_override("font_size",19)
	panel.add_child(mission_label)
	_setup_minimap(hud)
	mission_marker = Label3D.new()
	mission_marker.text = "▼ GÖREV"
	mission_marker.font_size = 72
	mission_marker.pixel_size = 0.008
	mission_marker.modulate = Color.GOLD
	mission_marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	mission_marker.no_depth_test = true
	add_child(mission_marker)
	for child in hud.get_children():
		if child is Button:
			child.add_theme_font_size_override("font_size",25)
func _setup_minimap(hud: CanvasLayer):
	map_view = ColorRect.new()
	map_view.position = Vector2(1030,110)
	map_view.size = Vector2(220,220)
	map_view.color = Color(0.05,0.12,0.10,0.92)
	map_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(map_view)
	for location in [[Vector2(0,-7),"EV"],[Vector2(0,20),"OKUL"],[Vector2(12,9),"PARK"]]:
		var point = Label.new()
		point.text = location[1]
		point.position = Vector2(110,110)+location[0]*3.2-Vector2(15,10)
		point.add_theme_font_size_override("font_size",15)
		point.mouse_filter = Control.MOUSE_FILTER_IGNORE
		map_view.add_child(point)
	map_player = ColorRect.new()
	map_player.color = Color.CYAN
	map_player.size = Vector2(12,12)
	map_player.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map_view.add_child(map_player)
	map_target = ColorRect.new()
	map_target.color = Color.GOLD
	map_target.size = Vector2(10,10)
	map_target.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map_view.add_child(map_target)
func _school_entry_available() -> bool:
	return world_index == 0 and not driving and is_instance_valid(hero) and hero.position.distance_to(SCHOOL_TARGET - Vector3.UP) < 4.0

func _school_direction() -> String:
	return _direction_to(SCHOOL_TARGET)

func _direction_to(target: Vector3) -> String:
	# Inverse of the camera-relative rotation applied to joystick movement.
	var delta := target - hero.position
	var screen := Vector2(delta.x, delta.z).rotated(camera_yaw)
	var directions := ["sağa", "sağ alta", "aşağı", "sol alta", "sola", "sol üste", "yukarı", "sağ üste"]
	return directions[posmod(roundi(screen.angle() / (PI / 4.0)), 8)]

func _update_school_controls() -> void:
	var near_school := _school_entry_available()
	var near_trail := _near_trail_point()
	var action: Button = hud_controls.get("Konuş")
	if is_instance_valid(action):
		var caption := "İzi incele" if near_trail else ("Derse başla" if near_school else "Konuş")
		if action.text != caption:
			action.text = caption
			if near_school or near_trail:
				action.add_theme_color_override("font_color",Color("#a9f3ec") if near_trail else Color("#ffdf8c"))
			else:
				action.remove_theme_color_override("font_color")
			_layout_hud_controls()
	var show_signs := world_index == 0 and not _trail_active() and hero.position.distance_to(SCHOOL_TARGET) > 6.0
	for sign in school_wayfinding_signs:
		sign.visible = show_signs

func _style_mission_marker(school_target: bool, trail_target: bool = false) -> void:
	var caption := "▼ İZ" if trail_target else ("▼ OKUL" if school_target else "▼ GÖREV")
	if mission_marker.text == caption:
		return
	mission_marker.no_depth_test = not school_target and not trail_target
	mission_marker.pixel_size = 0.0028 if trail_target else (0.0035 if school_target else 0.008)
	mission_marker.text = caption
	mission_marker.modulate = Color("#7ff4e1") if trail_target else Color.GOLD

func _update_mission():
	map_player.position = Vector2(104,104)+Vector2(hero.position.x,hero.position.z)*3.2
	var target_at := mother.position
	var has_target := true
	var task := "Eve dön · Aileni bul"
	if family_visits > 0:
		target_at = SCHOOL_TARGET
		if _school_entry_available():
			task = "Derse başla’ya dokun"
		elif _is_at_home():
			task = "Okula git · Mahalleye çık"
		else:
			task = "Okula git · %s çek" % _school_direction()
	elif _is_at_home():
		task = "Ailenle konuş"
	var trail_target := _trail_active()
	if is_instance_valid(trail_beacon):
		trail_beacon.visible = trail_target
	if trail_target:
		target_at = TRAIL_POINTS[trail_stage]
		trail_beacon.position = target_at
		task = "İzi incele" if _near_trail_point() else "%s · %s" % [TRAIL_PLACES[trail_stage], _direction_to(target_at)]
	elif learned:
		var closest: Node3D = null
		for coin in coins:
			if is_instance_valid(coin) and coin.visible:
				if closest == null or hero.position.distance_to(coin.position) < hero.position.distance_to(closest.position):
					closest = coin
		has_target = closest != null
		if has_target:
			target_at = closest.position
		task = "Altınları keşfet ve topla"
	map_target.visible = has_target
	if not has_target:
		mission_label.text = "MACERA TAMAMLANDI!\nMahalleyi özgürce keşfet."
		mission_marker.visible = false
		return
	map_target.position = Vector2(105,105)+Vector2(target_at.x,target_at.z)*3.2
	var school_target := family_visits > 0 and not learned and not trail_target
	mission_marker.visible = hero.position.distance_to(target_at) > 7.0 if trail_target else (not school_target or hero.position.distance_to(SCHOOL_TARGET) > 6.0)
	_style_mission_marker(school_target, trail_target)
	mission_marker.position = target_at + Vector3(0,2.3,0)
	var distance := int(hero.position.distance_to(target_at))
	mission_label.text = ("BIDIK’IN İZLERİ %d/3 • %d m\n%s" % [trail_stage, distance, task]) if trail_target else ("GÖREV • %d m\n%s" % [distance, task])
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
	if parent == hero and at.y < -0.4:
		limbs.append(m)
func _rounded(parent: Node3D, at: Vector3, dimensions: Vector3, tint: Color):
	var mesh = MeshInstance3D.new()
	var sphere = SphereMesh.new()
	sphere.radial_segments = 16
	sphere.rings = 8
	mesh.mesh = sphere
	mesh.scale = dimensions
	var material = StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.85
	mesh.material_override = material
	parent.add_child(mesh)
	mesh.position = at
func _person(parent: Node3D, tint: Color):
	var model_path = "res://Alphan_Animated.glb"
	if parent != hero:
		model_path = "res://assets/characters/mother.glb" if tint == Color.PINK else "res://assets/characters/father.glb"
	if ResourceLoader.exists(model_path):
		var packed = load(model_path) as PackedScene
		if packed != null:
			var model = packed.instantiate() as Node3D
			if model != null:
				parent.add_child(model)
				model.position.y = -0.9
				if parent == hero:
					model.rotation.y = PI
					hero_model = model
					hero_animation = model.find_child("AnimationPlayer",true,false) as AnimationPlayer
					_bind_hero_motion(model)
					print("ALPHAN_MODEL_READY")
				return
	_person_placeholder(parent,tint)
func _person_placeholder(parent: Node3D, tint: Color):
	_rounded(parent, Vector3(0,0.1,0), Vector3(0.65,0.8,0.42), tint)
	_rounded(parent, Vector3(0,0.72,0), Vector3(0.48,0.53,0.46), Color.PEACH_PUFF)
	for side in [-1,1]:
		_rounded(parent,Vector3(side*0.095,0.76,-0.21),Vector3(0.065,0.045,0.035),Color.WHITE)
		_rounded(parent,Vector3(side*0.095,0.76,-0.23),Vector3(0.027,0.032,0.02),Color.SADDLE_BROWN)
		_rounded(parent,Vector3(side*0.24,0.72,0),Vector3(0.09,0.15,0.12),Color.PEACH_PUFF)
	_rounded(parent,Vector3(0,0.69,-0.23),Vector3(0.07,0.09,0.08),Color.PEACH_PUFF)
	_rounded(parent, Vector3(0,0.93,0.035), Vector3(0.51,0.25,0.48), Color.SADDLE_BROWN)
	_rounded(parent, Vector3(0, -0.27, 0), Vector3(0.52, 0.28, 0.35), Color("#34445b"))
	for side in [-1.0, 1.0]:
		var arm := Node3D.new()
		parent.add_child(arm)
		arm.position = Vector3(side * 0.36, 0.34, 0)
		arm.set_meta("gait_side", side)
		arm.set_meta("gait_kind", "arm")
		_rounded(arm, Vector3(0, -0.12, 0), Vector3(0.23, 0.30, 0.24), tint)
		var elbow := Node3D.new()
		arm.add_child(elbow)
		elbow.position.y = -0.26
		elbow.set_meta("gait_elbow", true)
		_rounded(elbow, Vector3(0, -0.12, 0), Vector3(0.15, 0.28, 0.17), Color.PEACH_PUFF)
		_rounded(elbow, Vector3(0, -0.28, 0), Vector3(0.17, 0.15, 0.16), Color.PEACH_PUFF)
		var leg := Node3D.new()
		parent.add_child(leg)
		leg.position = Vector3(side * 0.16, -0.30, 0)
		leg.set_meta("gait_side", side)
		leg.set_meta("gait_kind", "leg")
		_rounded(leg, Vector3(0, -0.16, 0), Vector3(0.25, 0.37, 0.27), Color("#34445b"))
		var knee := Node3D.new()
		leg.add_child(knee)
		knee.position.y = -0.32
		knee.set_meta("gait_knee", true)
		_rounded(knee, Vector3(0, -0.13, 0), Vector3(0.21, 0.31, 0.23), Color("#34445b"))
		_rounded(knee, Vector3(0, -0.30, -0.075), Vector3(0.24, 0.15, 0.39), Color("#343a40"))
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
	if _gameplay_blocked():
		return
	if memory_flight_time > 0.0:
		memory_flight_time = 0.0
		return
	if hero.is_on_floor() and not driving:
		hero.velocity.y = 7
func _talk():
	if _gameplay_blocked():
		return
	if _inspect_trail():
		return
	if _school_entry_available():
		axis = Vector2.ZERO
		_open_lesson()
		return
	if world_index == 0 and not driving and _park_ride_interact():
		return
	if world_index == 0 and not driving and is_instance_valid(park_ball) and hero.global_position.distance_to(park_ball.global_position) < 2.1:
		var direction := -hero.global_transform.basis.z
		park_ball.apply_central_impulse(Vector3(direction.x*4.5,1.4,direction.z*4.5))
		status.text = "Topa vurdun! Kaleye doğru ilerle."
		return
	if world_index == 0 and not driving and hero.position.distance_to(Vector3(12,0,9)) < 5.0:
		_open_park_activity()
		return
	if world_index == 0 and not driving and _talk_social_neighbor():
		return
	if world_index == 0 and not driving and hero.position.distance_to(Vector3(18,0,-18)) < 4.0:
		_open_village()
		return
	if world_index == 0 and hero.position.distance_to(Vector3(-2.8, 0, -5.2)) < 1.8:
		_open_room_preferences()
		return
	if world_index == 0 and hero.position.distance_to(Vector3(2, 0, -8)) < 2.0:
		axis = Vector2.ZERO
		brick_workshop.open()
		return
	if world_index != 0:
		status.text = "Ailenle konuşmak için mahalleye dön."
		return
	if is_instance_valid(family_dialog):
		return
	if hero.position.distance_to(mother.position) > 4 and hero.position.distance_to(father.position) > 4:
		status.text = "Anne veya babana yaklaş. Altın: %d/8" % stars
		return
	var parent_name = "Anne" if hero.position.distance_to(mother.position) < hero.position.distance_to(father.position) else "Baba"
	var speaker: Node3D = mother if parent_name == "Anne" else father
	speaker.show()
	_show_family_bubble(speaker,"Hoş geldin Alphan!")
	family_dialog = AcceptDialog.new()
	_apply_dialog_theme(family_dialog)
	family_dialog.title = parent_name
	family_dialog.dialog_text = _family_daily_message(parent_name)
	family_dialog.ok_button_text = "Sohbeti bitir"
	if not learned:
		family_dialog.add_button("Birlikte öğrenelim",true,"lesson")
	family_dialog.add_button("Bıdık görevi",true,"pet")
	add_child(family_dialog)
	family_dialog.custom_action.connect(_family_action)
	family_dialog.confirmed.connect(_close_family_dialog)
	family_dialog.canceled.connect(_close_family_dialog)
	family_dialog.popup_centered(Vector2i(720,340))
	family_visits += 1
	_save_progress()
func _close_family_dialog():
	if is_instance_valid(family_dialog):
		family_dialog.queue_free()
		family_dialog = null
func _family_action(action: StringName):
	_close_family_dialog()
	if action == "lesson":
		_open_lesson()
	else:
		status.text = "Aile görevi: Bıdık'a mama ver veya onunla oyna."
func _open_lesson():
	if is_instance_valid(school_quiz) or is_instance_valid(school_feedback):
		return
	var review := learned
	var index := _adaptive_review_index() if review else lesson_index
	var lesson: Array = lessons[index]
	var quiz := ConfirmationDialog.new()
	school_quiz = quiz
	_apply_dialog_theme(quiz)
	var subject := str(lesson[0])
	var record: Dictionary = subject_progress.get(subject,{})
	var level := mini(5,1 + floori(int(record.get("correct",0))/3.0))
	quiz.title = "4. sınıf • %s • Seviye %d • %s" % [subject,level,"Tekrar" if review else "%d/%d" % [index + 1, lessons.size()]]
	quiz.dialog_text = "%s\n\nHer doğru cevap: %s" % [lesson[1], "Pekiştirme" if review else "+25 XP"]
	var correct_first := (randi() % 2) == 0
	quiz.ok_button_text = lesson[2] if correct_first else lesson[3]
	quiz.cancel_button_text = "Kapat"
	var alternative := quiz.add_button(lesson[3] if correct_first else lesson[2], true, "other")
	alternative.custom_minimum_size = Vector2(180, 64)
	_apply_premium_button(alternative, Color("#304778"))
	_apply_premium_button(quiz.get_ok_button(), Color("#304778"))
	add_child(quiz)
	quiz.confirmed.connect(func(): _school_answer(correct_first, index, review, quiz))
	quiz.custom_action.connect(func(_action): _school_answer(not correct_first, index, review, quiz))
	quiz.canceled.connect(func(): quiz.queue_free())
	quiz.popup_centered(Vector2i(620, 300))

func _school_answer(correct: bool, index: int, review: bool, quiz: ConfirmationDialog):
	if quiz.is_queued_for_deletion():
		return
	quiz.queue_free()
	var explanation := str(lessons[index][4])
	var subject := str(lessons[index][0])
	var record: Dictionary = subject_progress.get(subject,{})
	record["attempts"] = int(record.get("attempts",0))+1
	if correct:
		record["correct"] = int(record.get("correct",0))+1
	subject_progress[subject] = record
	school_attempts += 1
	if correct:
		school_correct += 1
	if correct:
		_play_reward_sound()
		if review:
			school_review += 1
		elif index == lesson_index:
			adventure_xp += 25
			village_materials += 2
			lesson_index += 1
			learned = lesson_index >= lessons.size()
		status.text = "Doğru! " + explanation
		if not review:
			status.text += " • +2 köy malzemesi"
		if learned and not review:
			status.text += " • Bilgi kahramanı!"
	else:
		status.text = "Tekrar dene! " + explanation
	_save_progress()
	var feedback := AcceptDialog.new()
	school_feedback = feedback
	_apply_dialog_theme(feedback)
	feedback.title = "Harika!" if correct else "Bir ipucu"
	feedback.dialog_text = "%s\n\nTamamlanan ders: %d/%d\n%s: %d doğru / %d deneme" % [status.text, lesson_index, lessons.size(),subject,int(record.get("correct",0)),int(record.get("attempts",0))]
	var trail_unlocked := correct and not review and index == 0 and lesson_index == 1 and family_visits > 0
	if trail_unlocked:
		feedback.dialog_text += "\n\nYeni keşif: Bıdık’ın İzleri. İlk iz okulun önünde."
	var return_to_adventure := correct and not review and (trail_unlocked or lesson_index % 3 == 0)
	feedback.ok_button_text = "Maceraya dön" if return_to_adventure else ("Sonraki soru" if correct else "Tekrar dene")
	feedback.add_button("Okula dön", true, "exit")
	add_child(feedback)
	feedback.confirmed.connect(func():
		feedback.queue_free()
		school_feedback = null
		school_quiz = null
		if not return_to_adventure:
			_open_lesson.call_deferred()
	)
	feedback.custom_action.connect(func(_action): feedback.queue_free())
	feedback.canceled.connect(func(): feedback.queue_free())
	feedback.popup_centered(Vector2i(620, 260))
func _save_progress():
	_refresh_story_quests()
	var cfg := _read_progress()
	if cfg == null:
		cfg = ConfigFile.new()
	cfg.set_value("memory","first_word",memory_bird_found)
	cfg.set_value("memory","sky_quest",sky_quest_done)
	cfg.set_value("social","met",social_met)
	cfg.set_value("village","built",village_built)
	cfg.set_value("village","materials",village_materials)
	cfg.set_value("village","robot",village_robot)
	cfg.set_value("premium","outfit",premium_outfit)
	cfg.set_value("progress","lesson",lesson_index)
	cfg.set_value("school","subjects",subject_progress)
	cfg.set_value("school","grade",academic_grade)
	cfg.set_value("coding","stage",coding_stage)
	cfg.set_value("mind","profile",mind_profile)
	cfg.set_value("school","attempts",school_attempts)
	cfg.set_value("school","correct",school_correct)
	cfg.set_value("school","review",school_review)
	cfg.set_value("progress","worlds",world_completed)
	cfg.set_value("progress","xp",adventure_xp)
	cfg.set_value("quests","earned",story_earned)
	cfg.set_value("pet","bond",pet_bond)
	cfg.set_value("progress","family_visits",family_visits)
	cfg.set_value("chapter","bidik_trail",trail_stage)
	cfg.set_value("pet","hunger",pet_hunger)
	cfg.set_value("pet","energy",pet_energy)
	cfg.set_value("world","clock",world_clock)
	cfg.set_value("meta","schema",2)
	_write_safe_progress(cfg)
func _has_progress_files() -> bool:
	for path in SAVE_PATHS:
		if FileAccess.file_exists(path):
			return true
	return false

func _read_progress() -> ConfigFile:
	for path in SAVE_PATHS:
		var cfg := ConfigFile.new()
		if FileAccess.file_exists(path) and cfg.load(path) == OK and cfg.has_section_key("progress","lesson"):
			return cfg
	return null

func _load_progress():
	var cfg := _read_progress()
	if cfg != null:
		memory_bird_found = bool(cfg.get_value("memory","first_word",false))
		sky_quest_done = bool(cfg.get_value("memory","sky_quest",false))
		var saved_met = cfg.get_value("social","met",[])
		if saved_met is Array:
			social_met.assign(saved_met)
		village_built = clampi(int(cfg.get_value("village","built",0)),0,4)
		village_materials = maxi(0,int(cfg.get_value("village","materials",0)))
		village_robot = bool(cfg.get_value("village","robot",false))
		lesson_index = clampi(int(cfg.get_value("progress","lesson",0)),0,lessons.size())
		var saved_mind = cfg.get_value("mind","profile",{})
		if saved_mind is Dictionary:
			mind_profile = saved_mind
		coding_stage = clampi(int(cfg.get_value("coding","stage",0)),0,3)
		academic_grade = clampi(int(cfg.get_value("school","grade",4)),4,12)
		var saved_subjects = cfg.get_value("school","subjects",{})
		if saved_subjects is Dictionary:
			subject_progress = saved_subjects
		school_attempts = maxi(0, int(cfg.get_value("school","attempts",0)))
		school_correct = clampi(int(cfg.get_value("school","correct",0)),0,school_attempts)
		school_review = maxi(0, int(cfg.get_value("school","review",0)))
		world_completed.clear()
		var saved_worlds = cfg.get_value("progress","worlds",[])
		if saved_worlds is Array:
			for entry in saved_worlds:
				if entry is int and entry >= 1 and entry <= 8 and not world_completed.has(entry):
					world_completed.append(entry)
		adventure_xp = maxi(0,int(cfg.get_value("progress","xp",0)))
		story_earned.assign(cfg.get_value("quests","earned",[]))
		premium_outfit = clampi(int(cfg.get_value("premium","outfit",0)),0,4)
		pet_bond = clampi(int(cfg.get_value("pet","bond",0)),0,100)
		family_visits = maxi(0,int(cfg.get_value("progress","family_visits",0)))
		trail_stage = clampi(int(cfg.get_value("chapter","bidik_trail",0)),0,TRAIL_POINTS.size())
		learned = lesson_index >= lessons.size()
		pet_hunger = clampf(float(cfg.get_value("pet","hunger",20)),0,100)
		pet_energy = clampf(float(cfg.get_value("pet","energy",100)),0,100)
		world_clock = fposmod(float(cfg.get_value("world","clock",8)),24)
func _build_home():
	_build_home_details()
	_box(Vector3(0,0.08,-7),Vector3(8,0.15,6),Color("#a98259"))
	_box(Vector3(0,1.5,-10),Vector3(8,3,0.25),Color("#d7b68d"))
	_box(Vector3(-4,1.5,-7),Vector3(0.25,3,6),Color.BISQUE)
	_box(Vector3(4,1.5,-7),Vector3(0.25,3,6),Color.BISQUE)
	_box(Vector3(-2,0.45,-8),Vector3(2,0.9,1),Color.CORNFLOWER_BLUE)
	_box(Vector3(2,0.55,-8),Vector3(1.5,0.15,1.2),Color.SADDLE_BROWN)
	var sign = Label3D.new()
	sign.text = "Alphan'ın Evi"
	add_child(sign)
	sign.position = Vector3(0,3.5,-7)
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
func _care_pet():
	if pet_care_cooldown > 0.0:
		status.text = "Bıdık biraz dinleniyor. Biraz sonra tekrar oyna."
		return
	if hero.position.distance_to(cat.position)>3:
		status.text = "Bıdık'a yaklaş."
		return
	pet_care_cooldown = 4.0
	if pet_hunger > 35:
		pet_hunger = maxf(0,pet_hunger-35)
		status.text = "Bıdık mamasını yedi."
	elif pet_energy < 40:
		pet_energy = minf(100,pet_energy+40)
		status.text = "Bıdık dinlendi."
	else:
		pet_energy = maxf(0,pet_energy-8)
		status.text = "Bıdık seninle oynuyor!"
	if pet_bond < 100:
		adventure_xp += 5
	pet_bond = mini(100,pet_bond+5)
	status.text += " • Arkadaşlık %d%%" % pet_bond
	_save_progress()
func _update_world(delta: float):
	pet_care_cooldown = maxf(0.0, pet_care_cooldown - delta)
	_update_family_presence(delta)
	_update_forest_animals(delta)
	world_clock = fmod(world_clock+delta/45.0,24.0)
	var light = clampf(sin((world_clock-6.0)*PI/12.0),0.0,1.0)
	daylight.light_energy = 0.08+light*1.1
	daylight.rotation_degrees.x = -15-light*65
	atmosphere.environment.background_color = Color(0.04,0.07,0.16).lerp(Color.SKY_BLUE,light)
	atmosphere.environment.ambient_light_energy = 0.25+light*0.65
	pet_hunger = minf(100,pet_hunger+delta*0.12)
	pet_energy = maxf(0,pet_energy-delta*0.06)
	world_info.text = "%02d:%02d • Tokluk %d%%\nEnerji %d%% • Eğitim %d/%d" % [int(world_clock),int(fmod(world_clock,1.0)*60),int(100-pet_hunger),int(pet_energy),lesson_index,lessons.size()]
func _build_transport():
	_box(Vector3(-5,0.06,0),Vector3(3,0.12,45),Color.DIM_GRAY)
	for i in range(15):
		_box(Vector3(-5,0.13,-21+i*3),Vector3(0.12,0.02,1.4),Color.WHITE)
	car = Node3D.new()
	add_child(car)
	car.position = Vector3(-5,0,3)
	_part(car,Vector3(0,0.45,0),Vector3(1.5,0.65,2.7),Color.CRIMSON)
	_part(car,Vector3(0,1,0.1),Vector3(1.2,0.55,1.35),Color.LIGHT_SKY_BLUE)
	for x in [-0.8,0.8]:
		for z in [-0.85,0.85]:
			_part(car,Vector3(x,0.3,z),Vector3(0.3,0.6,0.6),Color.BLACK)
func _toggle_car():
	if world_index != 0:
		return
	if driving:
		driving = false
		hero.visible = true
		if not hero.test_move(hero.global_transform,Vector3(1.8,0,0)):
			hero.position += Vector3(1.8,0,0)
	elif hero.position.distance_to(car.position)<3:
		driving = true
		hero.visible = false
	else:
		status.text = "Araca yaklaş ve tekrar dokun."
func _detail_neighborhood():
	for i in range(6):
		var x = -8.0 if i % 2 == 0 else 8.0
		var z = -12.0 + i*4.0
		_box(Vector3(x,1.0,z+2.03),Vector3(0.85,2,0.09),Color.SADDLE_BROWN)
		for offset in [-1.25,1.25]:
			_box(Vector3(x+offset,1.8,z+2.06),Vector3(0.85,0.9,0.12),Color.WHITE_SMOKE)
			_box(Vector3(x+offset,1.8,z+2.14),Vector3(0.68,0.72,0.04),Color.STEEL_BLUE)
		var roof = MeshInstance3D.new()
		var geometry = PrismMesh.new()
		geometry.size = Vector3(4.6,1.5,4.6)
		roof.mesh = geometry
		var material = StandardMaterial3D.new()
		material.albedo_color = Color(0.42,0.16,0.1)
		material.roughness = 0.9
		roof.material_override = material
		add_child(roof)
		roof.position = Vector3(x,3.9,z)
	for i in range(8):
		var z = -18.0+i*5
		_box(Vector3(-2.7,1.5,z),Vector3(0.12,3,0.12),Color.DARK_SLATE_GRAY)
		_box(Vector3(-2.7,3.05,z),Vector3(0.5,0.15,0.5),Color.LEMON_CHIFFON)
	var rng = RandomNumberGenerator.new()
	rng.seed = 14015
	var grass = MultiMeshInstance3D.new()
	var instances = MultiMesh.new()
	instances.transform_format = MultiMesh.TRANSFORM_3D
	var blade = BoxMesh.new()
	blade.size = Vector3(0.055,0.28,0.035)
	var green = StandardMaterial3D.new()
	green.albedo_color = Color(0.22,0.43,0.12)
	blade.material = green
	instances.mesh = blade
	instances.instance_count = 600
	for i in range(600):
		var x = rng.randf_range(16,27) * (-1 if i%2==0 else 1)
		var z = rng.randf_range(-27,27)
		instances.set_instance_transform(i,Transform3D(Basis(Vector3.UP,rng.randf_range(0,TAU)),Vector3(x,0.14,z)))
	grass.multimesh = instances
	add_child(grass)
func _build_school():
	# Visual-only wayfinding: keep the existing physics, entrance and mission target.
	var entry := _room_prop(Vector3(0,0.165,13.8),Vector3(2.82,0.02,7.45),Color("#537776"))
	entry.name = "SchoolApproach"
	entry.material_override = _home_surface("plaster",Color("#537776"))
	# Twin inlays frame the clear central walking lane without stepping stones.
	for x in [-1.25,1.25]:
		_room_prop(Vector3(x,0.178,13.8),Vector3(0.055,0.004,7.26),Color("#c6bb97"))
	var portal := _room_prop(Vector3(0,3.4,17.56),Vector3(6.2,0.52,0.46),Color("#234b50"))
	portal.name = "SchoolPortal"
	for x in [-2.94,2.94]:
		_room_prop(Vector3(x,1.64,17.44),Vector3(0.20,3.15,0.35),Color("#315c5e"))
	_room_prop(Vector3(0,3.64,17.28),Vector3(6.16,0.08,0.10),Color("#c8b173"))
	_box(Vector3(0,0.08,15),Vector3(14,0.15,12),Color("#838d87"))
	# Open-front classroom with walkable entrance instead of a solid building.
	_box(Vector3(0,1.6,23),Vector3(12,3.2,0.25),Color("#bcb8a8"))
	for x in [-6.0,6.0]:
		_box(Vector3(x,1.6,20.3),Vector3(0.25,3.2,5.5),Color("#bcb8a8"))
	for x in [-4.5,4.5]:
		_box(Vector3(x,1.6,17.6),Vector3(3,3.2,0.25),Color("#bcb8a8"))
		_room_prop(Vector3(x,1.9,17.44),Vector3(1.8,1.2,0.08),Color("#7596ac"))
		_room_prop(Vector3(x,1.9,17.38),Vector3(0.06,1.2,0.04),Color("#c6cfd0"))
	var floor := _room_prop(Vector3(0,0.12,20.3),Vector3(11.7,0.08,5.4),Color.WHITE)
	floor.material_override = _home_surface("wood",Color("#c1a17d"))
	_room_prop(Vector3(0,2.0,22.82),Vector3(3.5,1.25,0.08),Color("#285348"))
	for x in [-3.8,-1.5,1.5,3.8]:
		for z in [19.1,21.0]:
			_room_prop(Vector3(x,0.78,z),Vector3(1.25,0.10,0.65),Color("#b68b59"))
			for dx in [-0.48,0.48]:
				_room_prop(Vector3(x+dx,0.42,z),Vector3(0.08,0.7,0.08),Color("#555d63"))
			_room_prop(Vector3(x,0.43,z-0.6),Vector3(0.55,0.10,0.45),Color("#9e7951"))
			_room_prop(Vector3(x,0.72,z-0.8),Vector3(0.55,0.55,0.08),Color("#9e7951"))
	var sign := Label3D.new()
	sign.text = "FATİH İLKOKULU"
	var learning_sign := Label3D.new()
	learning_sign.text = "Öğrenme merkezi"
	learning_sign.font_size = 48
	learning_sign.pixel_size = 0.004
	learning_sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(learning_sign)
	learning_sign.position = Vector3(0, 2.8, 20)
	var teacher := _npc("Öğretmen", Vector3(2.8, 0, 22.0), Color("#526d99"))
	teacher.rotation.y = PI
	var board := Label3D.new()
	board.text = "KEŞFET • ÖĞREN • BAŞAR"
	board.font_size = 48
	board.pixel_size = 0.006
	board.position = Vector3(0, 2.05, 22.75)
	board.rotation.y = PI
	add_child(board)
	sign.font_size = 64
	sign.pixel_size = 0.005
	add_child(sign)
	school_wayfinding_signs.assign([learning_sign])
	sign.position = Vector3(0,3.40,17.30)
	sign.rotation.y = PI
	sign.modulate = Color("#fff2d0")
	sign.outline_size = 0
	sign.name = "SchoolEntranceSign"
	for x in [-5.0,5.0]:
		_box(Vector3(x,0.35,12),Vector3(2.5,0.7,1.2),Color("#716458"))
		for i in range(5):
			_rounded(self,Vector3(x-0.8+i*0.4,0.85,12),Vector3(0.55,0.65,0.55),Color("#4f745c"))

func _build_park():
	_box(Vector3(12,0.04,9),Vector3(12,0.08,12),Color.PALE_GREEN)
	_box(Vector3(12,0.1,9),Vector3(6,0.15,6),Color.SANDY_BROWN)
	for i in range(3):
		_box(Vector3(10+i*2,0.65,9),Vector3(1.4,1.3,1.4),Color.CORNFLOWER_BLUE)
	for i in range(2):
		_box(Vector3(8+i*8,0.6,12),Vector3(2,0.2,0.7),Color.SADDLE_BROWN)
		_box(Vector3(8+i*8,0.3,12),Vector3(0.3,0.6,0.5),Color.DIM_GRAY)
	var sign = Label3D.new()
	sign.text = "Keşif Parkı"
	add_child(sign)
	sign.position = Vector3(12,2.5,6)
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
func _build_landmarks():
	var lane := _room_prop(Vector3(0,0.05,0),Vector3(3,0.1,45),Color("#ad906c"))
	lane.name = "NeighborhoodWalk"
	lane.material_override = _home_surface("plaster",Color("#ad906c"))
	for i in range(6):
		var x = -8.0 if i % 2 == 0 else 8.0
		var z = -12.0 + i * 4.0
		_box(Vector3(x,1.5,z), Vector3(4,3,4), Color("#c4ac91"))
		_box(Vector3(x,3.2,z), Vector3(4.5,0.5,4.5), Color("#7e453c"))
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
	if dimensions.y >= 0.5:
		var obstacle = StaticBody3D.new()
		mesh.add_child(obstacle)
		var collision = CollisionShape3D.new()
		var bounds = BoxShape3D.new()
		bounds.size = dimensions
		collision.shape = bounds
		obstacle.add_child(collision)
func _unhandled_input(event):
	if not menu_open and _gameplay_blocked():
		_reset_gameplay_input()
		return
	if event.is_action_pressed("ui_cancel"):
		if menu_open:
			if world_ready and not world_loading:
				_close_menu()
		else:
			_save_progress()
			_show_menu()
		get_viewport().set_input_as_handled()
		return
	if menu_open:
		return
	if event is InputEventScreenTouch:
		if event.pressed and finger == -1 and event.position.x < get_viewport().get_visible_rect().size.x*0.48:
			finger = event.index
			start = event.position
		elif event.pressed and camera_finger == -1:
			camera_finger = event.index
		elif not event.pressed and event.index == finger:
			finger = -1
			axis = Vector2.ZERO
		elif not event.pressed and event.index == camera_finger:
			camera_finger = -1
	if event is InputEventScreenDrag and event.index == finger:
		axis = ((event.position-start)/90.0).limit_length()
	elif event is InputEventScreenDrag and event.index == camera_finger:
		camera_yaw -= event.relative.x*0.008
func _physics_process(delta):
	if _gameplay_blocked():
		_reset_gameplay_input()
		return
	if not menu_open and is_instance_valid(mission_label):
		_update_home_navigation()
		_update_school_controls()
		if world_index == 0:
			_update_mission()
		else:
			if is_instance_valid(trail_beacon):
				trail_beacon.hide()
			_style_mission_marker(false)
			mission_marker.visible = not world_rewards.is_empty()
			if mission_marker.visible:
				mission_marker.global_position = _premium_target() + Vector3.UP * 2.3
			var total = 3 if world_index == 1 else 6
			mission_label.text = "GÖREV • %d/%d\n%s" % [total-world_rewards.size(),total,"Işıkları topla" if world_index == 1 else world_tasks[world_index]]
	if menu_open or is_instance_valid(world_dialog) or is_instance_valid(family_dialog) or is_instance_valid(reward_dialog) or is_instance_valid(challenge_dialog):
		return
	if hero == null or cam == null:
		return
	var movement = (axis + Input.get_vector("ui_left","ui_right","ui_up","ui_down")).limit_length()
	power_cooldown = maxf(0,power_cooldown-delta)
	power_time = maxf(0,power_time-delta)
	var speed = 12.0 if power_time > 0 else (9.0 if driving or sprint else 5.0)
	if is_instance_valid(profile_label):
		profile_label.text = "Alphan  •  Sv. %d  |  %d XP" % [1+int(adventure_xp/100.0),adventure_xp]
	movement = movement.rotated(-camera_yaw)
	hero.velocity.x = move_toward(hero.velocity.x,movement.x*speed,delta*(30.0 if movement.length()>0.1 else 40.0))
	hero.velocity.z = move_toward(hero.velocity.z,movement.y*speed,delta*25)
	if is_instance_valid(stick_knob):
		stick_knob.position = Vector2(48,48)+axis*45
	if hero == null or cam == null:
		return
	if memory_flight_time > 0.0 and world_index == 0:
		memory_flight_time = maxf(0.0, memory_flight_time - delta)
		hero.velocity.y = clampf((7.0 - hero.position.y)*2.0,-3.0,5.0)
		if memory_flight_time <= 0.0:
			status.text = "Akbaba ile uçuş tamamlandı!"
	else:
		hero.velocity.y = maxf(-12.0,hero.velocity.y - (5.0 if world_index == 3 else 15.0)*delta)
	hero.move_and_slide()
	if movement.length() > 0.1:
		hero.rotation.y = lerp_angle(hero.rotation.y,atan2(-movement.x,-movement.y),minf(delta*10,1))
		walk_time += delta*12
	else:
		walk_time = 0
	var actual := hero.get_real_velocity()
	_update_hero_animation(Vector2(actual.x,actual.z).length(), speed, delta)
	for i in range(limbs.size()):
		limbs[i].rotation.x = lerpf(limbs[i].rotation.x,sin(walk_time + i*PI)*0.45*movement.length(),1.0-exp(-delta*12.0))
	hero.position.x = clampf(hero.position.x,-27,27)
	hero.position.z = clampf(hero.position.z,-27,27)
	if cat != null:
		var target = Vector3(hero.position.x,50.0 if world_index > 0 else 0.0,hero.position.z)+Vector3(1.25,0,1.25).rotated(Vector3.UP,hero.rotation.y)
		var cat_distance := cat.position.distance_to(target)
		var cat_speed := clampf(cat_distance * 1.25, 1.4, 5.5)
		if world_index == 0 and pet_energy < 20.0 and cat_distance < 4.0:
			target = cat.position
		if cat_animation != null:
			var desired = "walk" if cat.position.distance_to(target)>1.1 else "idle"
			for clip in cat_animation.get_animation_list():
				if desired in clip.to_lower() and cat_animation.current_animation != clip:
					cat_animation.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
					cat_animation.play(clip,0.15)
					break
		if cat.position.distance_to(target)>1.1:
			cat.rotation.y = lerp_angle(cat.rotation.y,atan2(cat.position.x-target.x,cat.position.z-target.z),minf(delta*8,1))
		if cat.position.distance_to(target)>1:
			var direction = (target-cat.position).normalized()
			var origin = cat.position + Vector3.UP*0.4
			var space = get_world_3d().direct_space_state
			for angle in [0.0,0.65,-0.65,1.3,-1.3]:
				var step = direction.rotated(Vector3.UP,angle)
				var query = PhysicsRayQueryParameters3D.create(origin,origin+step*0.85)
				query.exclude = [hero.get_rid()]
				if space.intersect_ray(query).is_empty():
					cat.position += step * minf(delta * cat_speed, maxf(0.0, cat.position.distance_to(target) - 0.9))
					break
	for coin in coins.duplicate():
		coin.rotate_y(delta*2)
		if hero.position.distance_to(coin.position)<1.2:
			coins.erase(coin)
			coin.queue_free()
			stars += 1
			_play_reward_sound()
			status.text = "Alphan | Altın: %d/8" % stars
	if driving:
		car.position = Vector3(hero.position.x,0,hero.position.z)
		car.rotation.y = hero.rotation.y
	_update_world(delta)
	_update_park_ball(delta)
	for reward in world_rewards.duplicate():
		reward.rotate_y(delta*2)
		if hero.global_position.distance_to(reward.global_position)<1.3:
			_play_reward_sound()
			world_rewards.erase(reward)
			reward.queue_free()
			if world_rewards.is_empty():
				if world_index == 1:
					_finish_level_one.call_deferred()
					break
				if not world_completed.has(world_index):
					_open_world_challenge()
				status.text = "Bir kayıp ışık bulundu! %d/8" % world_completed.size()
				if world_completed.size() == 8:
					status.text = "Tebrikler Alphan! Hayal Evreninin bütün ışıklarını buldun!"
	patrol_time += delta
	_update_living_neighborhood(delta)
	_update_ambient_traffic(delta)
	_update_family_animation(delta)
	_update_memory_bird(delta)
	_update_sky_treasures(delta)
	_update_social_neighborhood(delta)
	if is_instance_valid(village_root):
		village_root.visible = world_index == 0
	if mother != null and father != null:
		mother.position = Vector3(-2.5 + sin(patrol_time * 0.4) * 0.35,1,-3.4)
		father.position = Vector3(2.1 + sin(patrol_time * 0.35) * 0.3,1,-3.4)
		if world_index == 0:
			for parent in [mother,father]:
				var offset = hero.position-parent.position
				if offset.length()<5.0 and offset.length()>0.5:
					parent.rotation.y = lerp_angle(parent.rotation.y,atan2(-offset.x,-offset.z),minf(delta*4,1))
	var planar_velocity := Vector3(hero.velocity.x, 0.0, hero.velocity.z)
	var look_ahead := planar_velocity.limit_length(8.0) * 0.16
	var focus = hero.global_position + Vector3.UP * 0.85 + look_ahead
	cam.fov = lerpf(cam.fov, 58.0 + clampf(planar_velocity.length() - 5.0, 0.0, 7.0) * 0.85, 1.0 - exp(-delta * 4.0))
	if not camera_focus_ready or camera_focus.distance_to(focus) > 12.0:
		camera_focus = focus
		camera_focus_ready = true
	camera_focus = camera_focus.lerp(focus, 1.0-exp(-delta*11.0))
	var wanted = camera_focus + Vector3(0,2.6,camera_distance).rotated(Vector3.UP,camera_yaw)
	var ray = PhysicsRayQueryParameters3D.create(camera_focus,wanted)
	ray.exclude = [hero.get_rid()]
	var hit = get_world_3d().direct_space_state.intersect_ray(ray)
	if not hit.is_empty():
		wanted = hit.position + hit.normal*0.35
	if cam.global_position.distance_to(wanted) > 15.0:
		cam.global_position = wanted
	else:
		var camera_response := 18.0 if not hit.is_empty() else 7.0
		cam.global_position = cam.global_position.lerp(wanted,1.0-exp(-delta*camera_response))
	if cam.global_position.distance_to(camera_focus) > 0.1:
		cam.look_at(camera_focus)

func _choose_world():
	if is_instance_valid(world_dialog):
		return
	axis = Vector2.ZERO
	finger = -1
	world_dialog = AcceptDialog.new()
	_apply_dialog_theme(world_dialog)
	world_dialog.title = "Hayal Evreni • Dünya seç"
	var choices = GridContainer.new()
	choices.columns = 3
	choices.add_theme_constant_override("h_separation",12)
	choices.add_theme_constant_override("v_separation",12)
	world_dialog.add_child(choices)
	for i in range(destinations.size()):
		var button = Button.new()
		button.text = destinations[i] + (" • Açık" if _region_open(i) else " • Kilitli")
		button.disabled = not _region_open(i)
		button.tooltip_text = _region_hint(i)
		button.custom_minimum_size = Vector2(260,88)
		choices.add_child(button)
		button.pressed.connect(_travel_world.bind(i))
	add_child(world_dialog)
	world_dialog.confirmed.connect(_close_world_dialog)
	world_dialog.canceled.connect(_close_world_dialog)
	world_dialog.popup_centered(Vector2i(880,460))
func _close_world_dialog():
	if is_instance_valid(world_dialog):
		world_dialog.queue_free()
		world_dialog = null
func _travel_world(index: int):
	if not _region_open(index):
		status.text = _region_hint(index)
		return
	_close_world_dialog()
	world_rewards.clear()
	forest_animals.clear()
	world_index = index
	memory_flight_time = 0.0
	axis = Vector2.ZERO
	finger = -1
	camera_finger = -1
	camera_focus_ready = false
	mother.hide()
	father.hide()
	_apply_world_atmosphere(index)
	if is_instance_valid(world_zone):
		world_zone.free()
		world_zone = null
	driving = false
	hero.visible = true
	hero.velocity = Vector3.ZERO
	hero.position = Vector3(0,1,0)
	cat.position = Vector3(1,0,1)
	if index == 0:
		status.text = "Mahalleye hoş geldin!"
		cam.position = hero.position + Vector3(0, 4, 8)
		return
	world_zone = Node3D.new()
	add_child(world_zone)
	var colors = [Color.GREEN,Color.FOREST_GREEN,Color.SANDY_BROWN,Color.SLATE_GRAY,Color.MEDIUM_PURPLE,Color.DARK_CYAN,Color.STEEL_BLUE,Color.OLIVE_DRAB,Color.ROSY_BROWN]
	var tint: Color = colors[index]
	# Distinct exploration arena above the original neighborhood.
	world_zone.position = Vector3(0,50,0)
	var ground = StaticBody3D.new()
	world_zone.add_child(ground)
	ground.position.y = -0.5
	_part(ground,Vector3.ZERO,Vector3(56,1,56),tint.darkened(0.35))
	var shape = CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(56,1,56)
	ground.add_child(shape)
	_decorate_world(index,tint)
	if index == 1:
		_build_forest_detail(ground)
		_spawn_forest_animals()
	for i in range(18):
		var at = Vector3(sin(i*2.4)*18,1,cos(i*2.4)*18)
		if index >= 4 and index <= 7:
			_part(world_zone,at,Vector3(1.4,2,1.4),tint.lightened(0.3))
		if index == 1 or index == 8:
			_part(world_zone,at,Vector3(0.55,3,0.55),Color.SADDLE_BROWN)
			_rounded(world_zone,at+Vector3.UP*2.4,Vector3(3.2,3.8,3.2),tint)
		elif index == 2:
			for tier in range(4):
				_part(world_zone,Vector3(at.x,0.4+tier*0.65,at.z),Vector3(4-tier*0.8,0.65,4-tier*0.8),tint.lightened(tier*0.08))
		elif index == 3:
			_rounded(world_zone,Vector3(at.x,0.3,at.z),Vector3(3,0.7,2.5),Color.DIM_GRAY)
		else:
			_rounded(world_zone,at+Vector3.UP*1.6,Vector3(2,2,2),tint)
	var title = Label3D.new()
	title.text = destinations[index]
	title.font_size = 100
	title.pixel_size = 0.015
	title.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	world_zone.add_child(title)
	title.position = Vector3(0,3,-5)
	hero.position = Vector3(0,51,0)
	cat.position = Vector3(1,50,1)
	cam.position = hero.position+Vector3(0,4,8)
	status.text = destinations[index]+" • Keşif alanı"
	for i in range(3 if index == 1 else 6):
		var reward = Node3D.new()
		world_zone.add_child(reward)
		reward.position = Vector3(0,0.8,-3.0-float(i)*3.0) if index == 1 else Vector3(sin(i*2.4)*10,0.8,cos(i*2.4)*10)
		var crystal = MeshInstance3D.new()
		var gem = SphereMesh.new()
		gem.radial_segments = 6
		gem.rings = 3
		gem.radius = 0.4
		gem.height = 1.1
		crystal.mesh = gem
		var glow = StandardMaterial3D.new()
		glow.albedo_color = Color.GOLD
		glow.emission_enabled = true
		glow.emission = Color(1.0,0.65,0.12)
		crystal.material_override = glow
		reward.add_child(crystal)
		world_rewards.append(reward)
		if index == 2 or index == 3:
			var platform = StaticBody3D.new()
			world_zone.add_child(platform)
			platform.position = reward.position - Vector3.UP*0.55
			_part(platform,Vector3.ZERO,Vector3(2,0.5,2),tint.lightened(0.5))
			var collision = CollisionShape3D.new()
			collision.shape = BoxShape3D.new()
			collision.shape.size = Vector3(2,0.5,2)
			platform.add_child(collision)

func _setup_mobile_controls(hud: CanvasLayer):
	var root = Control.new()
	hud.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stick_base = Panel.new()
	root.add_child(stick_base)
	stick_base.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	stick_base.position += Vector2(24,-180)
	stick_base.size = Vector2(150,150)
	stick_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var base_style = StyleBoxFlat.new()
	base_style.bg_color = Color(0.08,0.14,0.22,0.5)
	base_style.set_corner_radius_all(75)
	stick_base.add_theme_stylebox_override("panel",base_style)
	stick_knob = Panel.new()
	stick_base.add_child(stick_knob)
	stick_knob.position = Vector2(48,48)
	stick_knob.size = Vector2(54,54)
	stick_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var knob_style = StyleBoxFlat.new()
	knob_style.bg_color = Color(0.6,0.85,1,0.8)
	knob_style.set_corner_radius_all(27)
	stick_knob.add_theme_stylebox_override("panel",knob_style)
	var run_button = Button.new()
	root.add_child(run_button)
	run_button.text = "Koş"
	run_button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	run_button.position += Vector2(-235,-100)
	run_button.size = Vector2(80,80)
	run_control = run_button
	run_button.toggle_mode = true
	run_button.tooltip_text = "Koşu modunu aç veya kapat"
	run_button.toggled.connect(_set_sprint)
	var zoom = Button.new()
	root.add_child(zoom)
	zoom.text = "Kamera"
	zoom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	zoom.position += Vector2(-150,-305)
	zoom.size = Vector2(84,48)
	zoom.position = Vector2(1060,20)
	zoom.pressed.connect(func(): camera_distance = 5.0 if camera_distance > 6.0 else 9.0)

func _setup_progression(hud: CanvasLayer):
	profile_label = Label.new()
	profile_label.position = Vector2(24,145)
	hud.add_child(profile_label)
	var power = Button.new()
	power.text = "Işık gücü"
	power.position = Vector2(270,590)
	power.size = Vector2(150,60)
	hud.add_child(power)
	power.pressed.connect(_activate_power)
	var inventory = Button.new()
	inventory.text = "Çanta"
	inventory.position = Vector2(670,24)
	inventory.size = Vector2(120,60)
	hud.add_child(inventory)
	inventory.pressed.connect(_show_inventory)
func _activate_power():
	if _gameplay_blocked():
		return
	if menu_open or power_cooldown > 0:
		return
	power_time = 5.0
	power_cooldown = 20.0
	status.text = "Işık gücü! 5 saniye süper hız."
func _show_inventory():
	if is_instance_valid(world_dialog):
		return
	axis = Vector2.ZERO
	finger = -1
	world_dialog = AcceptDialog.new()
	_apply_dialog_theme(world_dialog)
	world_dialog.title = "Macera Günlüğü"
	world_dialog.ok_button_text = "Maceraya dön"
	var level := 1 + int(adventure_xp / 100.0)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	world_dialog.add_child(content)
	_reward_card_label(content, "SEVİYE %d  •  %d XP" % [level, adventure_xp], 32, Color("#65e6a2"))
	var progress := ProgressBar.new()
	progress.custom_minimum_size = Vector2(0, 24)
	progress.max_value = 100
	progress.value = adventure_xp % 100
	progress.show_percentage = false
	content.add_child(progress)
	_reward_card_label(content, "Sonraki seviyeye %d XP" % (100 - adventure_xp % 100), 23, Color.WHITE)
	_adventure_goal(content, "Okul kaşifi", lesson_index, lessons.size())
	_adventure_goal(content, "Doğru cevap ustası", school_correct, 15)
	_adventure_goal(content, "Dünya gezgini", world_completed.size(), 8)
	_adventure_goal(content, "Bıdık'ın dostu", int(pet_bond), 100)
	_reward_card_label(content, "LEGO koleksiyonu: %d parça" % _brick_reward_count(), 24, Color("#ffd35a"))
	var wardrobe := Button.new()
	wardrobe.text = "Gardırop • %s" % OUTFIT_NAMES[premium_outfit]
	wardrobe.custom_minimum_size = Vector2(0,52)
	content.add_child(wardrobe)
	wardrobe.pressed.connect(_open_premium_wardrobe)
	var medals := Button.new()
	medals.text = "Başarılar ve madalyalar"
	medals.custom_minimum_size = Vector2(0,52)
	content.add_child(medals)
	medals.pressed.connect(_open_medal_center)
	add_child(world_dialog)
	world_dialog.confirmed.connect(_close_adventure_journal)
	world_dialog.canceled.connect(_close_adventure_journal)
	world_dialog.popup_centered(Vector2i(740, 590))

func _adventure_goal(parent: VBoxContainer, title: String, current: int, target: int) -> void:
	var done := current >= target
	var label := Label.new()
	label.text = "%s  %s  •  %d/%d" % ["✓" if done else "○", title, mini(current, target), target]
	label.add_theme_font_size_override("font_size", 25)
	label.add_theme_color_override("font_color", Color("#ffd35a") if done else Color.WHITE)
	parent.add_child(label)
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(0, 12)
	bar.max_value = maxi(1, target)
	bar.value = clampi(current, 0, target)
	bar.show_percentage = false
	parent.add_child(bar)

func _close_adventure_journal() -> void:
	if is_instance_valid(world_dialog):
		world_dialog.queue_free()
	world_dialog = null

func _trail_active() -> bool:
	return world_index == 0 and family_visits > 0 and lesson_index > 0 and trail_stage < TRAIL_POINTS.size()

func _near_trail_point() -> bool:
	if not _trail_active() or driving or not is_instance_valid(hero):
		return false
	var d: Vector3 = hero.position - TRAIL_POINTS[trail_stage]
	return Vector2(d.x, d.z).length_squared() <= 2.4 * 2.4 and absf(d.y) <= 2.1

func _build_trail_beacon() -> void:
	# Low-poly, no collision: the same marker moves when the next clue unlocks.
	trail_beacon = Node3D.new()
	trail_beacon.name = "BidikTrailBeacon"
	add_child(trail_beacon)
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.albedo_color = Color("#62eee0")
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.44
	torus.outer_radius = 0.54
	torus.rings = 16
	torus.ring_segments = 8
	ring.mesh = torus
	ring.material_override = paint
	trail_beacon.add_child(ring)
	ring.position.y = 0.08
	for point: Vector3 in [Vector3(0,0.13,0.10),Vector3(-0.15,0.13,-0.10),Vector3(0,0.13,-0.19),Vector3(0.15,0.13,-0.10)]:
		var toe := MeshInstance3D.new()
		var pad := SphereMesh.new()
		pad.radius = 0.11 if point.z > 0 else 0.06
		pad.height = pad.radius * 2
		pad.radial_segments = 8
		pad.rings = 4
		toe.mesh = pad
		toe.material_override = paint
		trail_beacon.add_child(toe)
		toe.position = point
		toe.scale.y = 0.27
	trail_beacon.hide()

func _inspect_trail() -> bool:
	if not _near_trail_point():
		return false
	var clue: String = TRAIL_CLUES[trail_stage]
	trail_stage += 1
	_save_progress()
	_play_reward_sound()
	_update_school_controls()
	_update_mission()
	var complete := trail_stage == TRAIL_POINTS.size()
	var clue_dialog := AcceptDialog.new()
	_apply_dialog_theme(clue_dialog)
	clue_dialog.title = "Mahalle Kaşifi" if complete else "Pati izi bulundu · %d/3" % trail_stage
	clue_dialog.dialog_text = clue + ("\n\nBıdık’ın İzleri tamamlandı. Rozetin Görevler’de." if complete else "")
	clue_dialog.ok_button_text = "Maceraya devam et" if complete else "İzi takip et"
	add_child(clue_dialog)
	clue_dialog.confirmed.connect(clue_dialog.queue_free)
	clue_dialog.canceled.connect(clue_dialog.queue_free)
	_reset_gameplay_input()
	clue_dialog.popup_centered(Vector2i(620,250))
	return true

func _setup_story(hud: CanvasLayer):
	_build_trail_beacon()
	var journal = Button.new()
	journal.text = "Görevler"
	journal.position = Vector2(800,24)
	journal.size = Vector2(150,60)
	hud.add_child(journal)
	journal.pressed.connect(_open_story)
func _open_story():
	if is_instance_valid(world_dialog):
		return
	axis = Vector2.ZERO
	finger = -1
	world_dialog = AcceptDialog.new()
	_apply_dialog_theme(world_dialog)
	world_dialog.title = "Kayıp Işıkların Peşinde"
	var content = VBoxContainer.new()
	world_dialog.add_child(content)
	_save_progress()
	var intro := Label.new()
	intro.text = "Hikâye görevleri • %d/5 tamamlandı" % story_earned.size()
	intro.add_theme_font_size_override("font_size", 26)
	content.add_child(intro)
	var chapter := Label.new()
	chapter.text = ("Bıdık’ın İzleri • %d/3" % trail_stage) if trail_stage < TRAIL_POINTS.size() else "Bıdık’ın İzleri • Mahalle Kaşifi"
	if lesson_index == 0 or family_visits == 0:
		chapter.text += " · İlk dersten sonra açılır"
	chapter.add_theme_font_size_override("font_size", 20)
	chapter.add_theme_color_override("font_color", Color("#a9f3ec"))
	content.add_child(chapter)
	var goals := _story_goals()
	for goal in goals:
		var label := Label.new()
		label.text = ("✓ " if story_earned.has(goal["id"]) else "○ ") + str(goal["title"]) + " • +%d XP" % int(goal["xp"])
		label.add_theme_font_size_override("font_size", 22)
		content.add_child(label)
		if not story_earned.has(goal["id"]):
			var hint := Label.new()
			hint.text = str(goal["hint"])
			hint.add_theme_font_size_override("font_size", 20)
			content.add_child(hint)
			break
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(580, 290)
	content.add_child(scroll)
	var regions := VBoxContainer.new()
	scroll.add_child(regions)
	for i in range(1, destinations.size()):
		var task := Button.new()
		task.text = ("Tamamlandı • " if world_completed.has(i) else "Keşfet • ") + destinations[i]
		task.custom_minimum_size = Vector2(550, 48)
		regions.add_child(task)
		task.disabled = not _region_open(i)
		if task.disabled:
			task.text = destinations[i] + " • " + _region_hint(i)
		task.pressed.connect(_travel_world.bind(i))
	add_child(world_dialog)
	world_dialog.confirmed.connect(_close_world_dialog)
	world_dialog.canceled.connect(_close_world_dialog)
	world_dialog.popup_centered(Vector2i(650,620))

func _apply_world_atmosphere(index: int):
	var palettes = [Color.SKY_BLUE,Color(0.35,0.65,0.45),Color(0.95,0.65,0.32),Color(0.025,0.035,0.09),Color(0.55,0.35,0.8),Color(0.15,0.65,0.75),Color(0.35,0.65,0.95),Color(0.55,0.75,0.35),Color(0.85,0.45,0.65)]
	var env = atmosphere.environment
	if env.sky != null and env.sky.sky_material is ProceduralSkyMaterial:
		var sky_material = env.sky.sky_material as ProceduralSkyMaterial
		sky_material.sky_top_color = palettes[index]
		sky_material.sky_horizon_color = palettes[index].lightened(0.3)
		sky_material.ground_bottom_color = palettes[index].darkened(0.6)
	env.fog_enabled = index == 1 or index == 8
	env.fog_light_color = palettes[index]
	env.fog_density = 0.012
	daylight.light_color = Color(0.75,0.85,1.0) if index == 3 else Color.WHITE

func _bind_hero_motion(model: Node3D) -> void:
	hero_clips.clear()
	if is_instance_valid(hero_animation):
		for clip in hero_animation.get_animation_list():
			var state := StringName(String(clip).get_file().to_lower())
			if state in [&"idle", &"walk", &"run", &"jump"]:
				hero_clips[state] = clip
				hero_animation.get_animation(clip).loop_mode = Animation.LOOP_NONE if state == &"jump" else Animation.LOOP_LINEAR
	# Alphan's GLB animates mesh joints through node tracks; it has no skin skeleton.
	if hero_clips.has(&"walk") and hero_clips.has(&"run"):
		print("ALPHAN_MOTION_TRACKS_READY ", hero_clips)
	else:
		_bind_gait(model)

func _update_hero_animation(actual_speed: float, speed_limit: float, delta: float):
	if not is_instance_valid(hero_model):
		return
	var amount := clampf(actual_speed / maxf(speed_limit, 1.0), 0.0, 1.0)
	gait_blend = lerpf(gait_blend, amount, 1.0 - exp(-delta * 9.0))
	measured_speed = lerpf(measured_speed, actual_speed, 1.0 - exp(-delta * 12.0))
	hero_idle_phase = fposmod(hero_idle_phase + delta * 2.2, TAU)
	var desired := &"idle"
	if not hero.is_on_floor():
		desired = &"jump"
	elif actual_speed > (0.18 if hero_motion in [&"walk", &"run"] else 0.36):
		desired = &"run" if speed_limit > 6.0 and measured_speed > (4.8 if hero_motion == &"run" else 5.6) else &"walk"
	var clip: StringName = hero_clips.get(desired, &"")
	if not clip.is_empty() and is_instance_valid(hero_animation):
		if hero_motion != desired:
			hero_animation.play(clip, 0.12 if desired == &"jump" else 0.20)
			print("ALPHAN_MOTION ", desired, " speed=", snappedf(actual_speed, 0.1))
		# The run clip already has a shorter native cycle than the walk clip.
		hero_animation.speed_scale = clampf(measured_speed / (8.5 if desired == &"run" else 4.8), 0.30, 1.45) if desired in [&"walk", &"run"] else 1.0
		hero_motion = desired
		hero_model.position.y = -0.9
		return
	if is_instance_valid(hero_animation) and hero_animation.is_playing():
		hero_animation.stop()
	hero_motion = desired
	var bob := (sin(gait_phase * 2.0) * 0.035 * gait_blend + sin(hero_idle_phase) * 0.012 * (1.0 - gait_blend)) if hero.is_on_floor() else 0.0
	hero_model.position.y = -0.9 + bob
	_pose_gait(gait_blend, speed_limit, delta)

func _bind_gait(model: Node3D):
	for node in model.find_children("*", "Skeleton3D", true, false):
		hero_rig = node as Skeleton3D
		break
	if not is_instance_valid(hero_rig):
		push_warning("ALPHAN: model has no skeleton; skeletal animation unavailable")
		return
	for i in range(hero_rig.get_bone_count()):
		var n = hero_rig.get_bone_name(i).to_lower().replace("_","").replace(".","").replace("-","")
		var side = ""
		if "left" in n or n.ends_with("l"):
			side = "l"
		elif "right" in n or n.ends_with("r"):
			side = "r"
		if side.is_empty():
			continue
		var part = ""
		if "forearm" in n or "lowerarm" in n or "elbow" in n:
			part = "elbow"
		elif "upperarm" in n or "arm" in n:
			part = "arm"
		elif "upleg" in n or "upperleg" in n or "thigh" in n:
			part = "hip"
		elif "lowerleg" in n or "shin" in n or "calf" in n or "leg" in n:
			part = "knee"
		if not part.is_empty():
			gait_bones[part+side] = i
			gait_rest[i] = hero_rig.get_bone_pose_rotation(i)
	print("ALPHAN_GAIT_BONES ", gait_bones)

func _pose_gait(amount: float, speed: float, delta: float):
	if not is_instance_valid(hero_rig):
		return
	var moving = amount > 0.1
	gait_phase = fposmod(gait_phase + delta * lerpf(6.5,10.0,clampf((speed-5.0)/4.0,0.0,1.0))*amount,TAU)
	for key in gait_bones:
		var i: int = gait_bones[key]
		var phase = gait_phase + (PI if key.ends_with("r") else 0.0)
		var angle := 0.0
		if not hero.is_on_floor():
			angle = -0.65 if key.begins_with("hip") else 0.55
		elif moving:
			if key.begins_with("hip"):
				angle = sin(phase)*0.65
			elif key.begins_with("knee"):
				angle = maxf(0.0,-sin(phase))*0.85
			elif key.begins_with("arm"):
				angle = -sin(phase)*0.55
			else:
				angle = -0.2-maxf(0.0,sin(phase))*0.35
		if hero.is_on_floor():
			angle *= amount
			if key.begins_with("arm"):
				angle += sin(hero_idle_phase)*0.025*(1.0-amount)
		var rest: Quaternion = gait_rest[i]
		var target = rest * Quaternion(Vector3.RIGHT,angle)
		hero_rig.set_bone_pose_rotation(i,hero_rig.get_bone_pose_rotation(i).slerp(target,minf(delta*15.0,1.0)))

func _upgrade_hud(hud: CanvasLayer):
	_style_game_controls(hud)
	_signature_nested_controls(hud)
	_hud_card(profile_label,Vector2(18,18),Vector2(250,44),22,Color("#fff0b0"))
	_hud_card(status,Vector2(390,14),Vector2(435,42),20,Color.WHITE)
	_hud_card(world_info,Vector2(18,82),Vector2(250,52),18,Color("#e2efff"))
	status.text = "Alphan ve Bıdık"
	var xp = ProgressBar.new()
	hud.add_child(xp)
	xp.position = Vector2(18,65)
	xp.size = Vector2(250,10)
	xp.max_value = 100
	xp.show_percentage = false
	xp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	xp.add_theme_stylebox_override("background",_game_panel(Color("#142b40"),Color("#d9a83e")))
	xp.add_theme_stylebox_override("fill",_game_panel(Color("#30bc65"),Color("#85ef9d")))
	var mission_panel := mission_label.get_parent() as Panel
	mission_panel.position = Vector2(20,145)
	mission_panel.custom_minimum_size = Vector2.ZERO
	mission_panel.size = Vector2(270,64)
	mission_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mission_skin := _game_panel(Color(0.06,0.12,0.19,0.94),Color("#ba9a5c"))
	mission_skin.content_margin_left = 12
	mission_skin.content_margin_right = 12
	mission_skin.content_margin_top = 6
	mission_skin.content_margin_bottom = 6
	mission_panel.add_theme_stylebox_override("panel",mission_skin)
	mission_label.add_theme_font_size_override("font_size",20)
	mission_label.add_theme_color_override("font_color",Color("#fff0c2"))
	mission_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	mission_label.clip_text = true
	mission_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mission_label.position = Vector2(12,6)
	mission_label.size = Vector2(246,52)
	var timer = Timer.new()
	timer.wait_time = 0.1
	timer.autostart = true
	hud.add_child(timer)
	timer.timeout.connect(func():
		xp.value = lerpf(xp.value,float(adventure_xp % 100),0.3)
		world_info.get_parent().visible = not sprint and axis.length() < 0.1
		status.get_parent().visible = status.text != "Alphan ve Bıdık" and not sprint
		for control in hud.get_children():
			if control is Button and control.text == "Araç":
				control.visible = world_index == 0 and is_instance_valid(car) and hero.position.distance_to(car.position) < 5.0
	)
	for child in hud.get_children():
		if child is Button:
			match child.text:
				"Dünyalar":
					_place_hud_button(child,Vector2(1180,100),Vector2(80,80),"Harita")
				"Çanta":
					_place_hud_button(child,Vector2(1180,190),Vector2(80,80),"Çanta")
				"Ana Menü":
					_place_hud_button(child,Vector2(1180,12),Vector2(76,76),"Menü")
				"Görevler":
					_place_hud_button(child,Vector2(1180,280),Vector2(80,80),"Görevler")
				"Işık gücü":
					_place_hud_button(child,Vector2(410,650),Vector2(105,54),"Güç")
				"Araç":
					_place_hud_button(child,Vector2(520,650),Vector2(105,54),"Araç")
				"Bıdık":
					_place_hud_button(child,Vector2(630,650),Vector2(105,54),"Bıdık")
				"Konuş / Görev":
					_place_hud_button(child,Vector2(740,650),Vector2(105,54),"Konuş")
				"Zıpla":
					_place_hud_button(child,Vector2(1140,590),Vector2(110,110),"Zıpla")
					var round_skin = _game_panel(Color("#142b40"),Color("#ffd05a"))
					round_skin.set_corner_radius_all(48)
					_round_adventure_button(child,Color("#176d9b"))
	if is_instance_valid(map_view):
		map_view.position = Vector2(980,100)
		map_view.scale = Vector2(0.55,0.55)
		map_view.hide()
	if is_instance_valid(stick_base):
		var ring = _game_panel(Color(0.06,0.13,0.20,0.55),Color(0.9,0.75,0.35,0.8))
		ring.set_corner_radius_all(75)
		stick_base.add_theme_stylebox_override("panel",ring)

# Position by the rendered control size, not the requested size: a themed text
# or icon can make a Control larger. Keep the original 3D playfield aspect.
var hud_controls: Dictionary = {}

func _install_hud_layout(hud: CanvasLayer) -> void:
	for child in hud.get_children():
		if child is Button:
			hud_controls[child.text] = child
		elif child is Control:
			for nested in child.get_children():
				if nested is Button and nested.text in ["Koş","Kamera"]:
					hud_controls[nested.text] = nested
	get_viewport().size_changed.connect(_layout_hud_controls)
	_layout_hud_controls.call_deferred()

func _layout_hud_controls() -> void:
	var frame := get_viewport().get_visible_rect().size
	const EDGE := 20.0
	const GAP := 10.0
	var right_width := 96.0
	for label in ["Menü","Harita","Çanta","Görevler"]:
		var button: Button = hud_controls.get(label)
		if button != null:
			right_width = maxf(right_width,button.get_combined_minimum_size().x)
	var y := EDGE
	for label in ["Menü","Harita","Çanta","Görevler"]:
		var button: Button = hud_controls.get(label)
		if button != null:
			button.size = Vector2(right_width,maxf(74.0,button.get_combined_minimum_size().y))
			button.position = Vector2(frame.x-EDGE-right_width,y)
			y += button.size.y+GAP
	var side_x := frame.x-EDGE-right_width-GAP
	for label in ["Kamera","Eve dön"]:
		var button: Button = hud_controls.get(label)
		if button != null:
			button.size = Vector2(176 if label == "Eve dön" else 104,50).max(button.get_combined_minimum_size())
			side_x -= button.size.x
			button.position = Vector2(side_x,EDGE)
			side_x -= GAP
	var row := ["Güç","Araç","Bıdık","Konuş"]
	var total := GAP*float(row.size()-1)
	for label in row:
		var button: Button = hud_controls[label]
		button.size = Vector2(104,70).max(button.get_combined_minimum_size())
		total += button.size.x
	var x := (frame.x-total)*0.5
	for label in row:
		var button: Button = hud_controls[label]
		button.position = Vector2(x,frame.y-EDGE-button.size.y)
		x += button.size.x+GAP
	var jump: Button = hud_controls["Zıpla"]
	jump.size = Vector2(106,106).max(jump.get_combined_minimum_size())
	jump.position = frame - jump.size - Vector2(EDGE,EDGE)
	var run: Button = hud_controls["Koş"]
	run.size = Vector2(82,82).max(run.get_combined_minimum_size())
	run.position = Vector2(jump.position.x-GAP-18.0-run.size.x,frame.y-EDGE-12.0-run.size.y)
	stick_base.position = Vector2(EDGE,frame.y-EDGE-stick_base.size.y)

func _place_hud_button(button: Button, at: Vector2, dimensions: Vector2, caption: String):
	button.position = at
	button.text = caption
	button.expand_icon = true
	button.add_theme_font_size_override("font_size",26)
	button.add_theme_constant_override("icon_max_width",40)
	button.add_theme_constant_override("h_separation",10)
	var base = Color("#24394d")
	if caption == "Zıpla" or caption == "Harita":
		base = Color("#246b79")
	elif caption == "Güç":
		base = Color("#67538b")
	_apply_premium_button(button,base)
	button.size = dimensions
	if caption in ["Harita","Çanta","Menü","Görevler","Zıpla"]:
		_round_adventure_button(button,base)
	button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
	button.add_theme_constant_override("icon_max_width",24)
	button.add_theme_constant_override("h_separation",4)
	button.add_theme_font_size_override("font_size",19)

func _apply_premium_button(button: Button, base: Color):
	for state in ["normal","hover","pressed","disabled"]:
		var tint = base
		if state == "hover":
			tint = base.lightened(0.15)
		elif state == "pressed":
			tint = base.darkened(0.25)
		elif state == "disabled":
			tint = base.darkened(0.5)
		var svg = '<svg xmlns="http://www.w3.org/2000/svg" width="192" height="96" viewBox="0 0 192 96"><defs><linearGradient id="g" x1="0%" y1="0%" x2="0%" y2="100%"><stop stop-color="#'+tint.lightened(0.28).to_html(false)+'"/><stop offset="1" stop-color="#'+tint.darkened(0.4).to_html(false)+'"/></linearGradient></defs><rect x="3" y="7" width="186" height="86" rx="24" fill="#10192e"/><rect x="3" y="2" width="186" height="84" rx="24" fill="url(#g)" stroke="#91b3c4" stroke-opacity=".65" stroke-width="2"/><rect x="8" y="7" width="176" height="74" rx="19" fill="none" stroke="#ffffff" stroke-opacity=".12" stroke-width="1"/><path d="M25 12H167" stroke="#ffffff" stroke-opacity=".35" stroke-width="3" stroke-linecap="round"/></svg>'
		var img = Image.new()
		if img.load_svg_from_string(svg) == OK:
			var style = StyleBoxTexture.new()
			style.texture = ImageTexture.create_from_image(img)
			for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:
				style.set_texture_margin(side,28.0)
				style.set_content_margin(side,8.0)
			button.add_theme_stylebox_override(state,style)
	button.add_theme_color_override("font_outline_color",Color("#10172c"))
	button.add_theme_constant_override("outline_size",1)

func _game_panel(tint: Color, edge: Color) -> StyleBoxFlat:
	var skin = StyleBoxFlat.new()
	skin.bg_color = tint
	skin.shadow_color = Color(0,0,0,0.35)
	skin.shadow_size = 5
	skin.shadow_offset = Vector2(0,3)
	skin.border_color = edge
	skin.set_border_width_all(1)
	skin.set_corner_radius_all(12)
	skin.content_margin_left = 14
	skin.content_margin_right = 14
	skin.content_margin_top = 6
	skin.content_margin_bottom = 6
	return skin

func _hud_card(item: Label, at: Vector2, dimensions: Vector2, font_size: int, tint: Color):
	var host = item.get_parent()
	var panel = PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.add_child(panel)
	panel.position = at
	panel.custom_minimum_size = dimensions
	panel.add_theme_stylebox_override("panel",_game_panel(Color("#142536e8"),Color("#66869a")))
	item.reparent(panel,false)
	item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	item.add_theme_font_size_override("font_size",font_size)
	item.add_theme_color_override("font_color",tint)
	item.add_theme_constant_override("outline_size",1)
	item.add_theme_color_override("font_outline_color",Color("#101827"))
	item.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	item.custom_minimum_size.x = dimensions.x-28

func _style_game_controls(root: Node):
	for child in root.get_children():
		if child is Button:
			child.add_theme_font_size_override("font_size",24)
			child.add_theme_stylebox_override("normal",_game_panel(Color("#17394a"),Color("#e8b84b")))
			child.add_theme_stylebox_override("pressed",_game_panel(Color("#16865c"),Color("#8de9bb")))
			child.add_theme_stylebox_override("hover",_game_panel(Color("#24546b"),Color("#a6e1f0")))
			child.add_theme_color_override("font_color",Color.WHITE)
			_apply_premium_button(child,Color("#343c72"))
			var glyph = ""
			match child.text:
				"Ana Menü": glyph = '<path d="M5 7H27M5 16H27M5 25H27" stroke="#fff0b0" stroke-width="4" stroke-linecap="round"/>'
				"Görevler": glyph = '<rect x="6" y="4" width="21" height="25" rx="4" fill="#e9bd67"/><path d="M10 11L13 14L18 8M10 21H23" fill="none" stroke="#523719" stroke-width="3"/>'
				"Bıdık": glyph = '<path d="M5 14L4 3L13 9H19L28 3L27 14Q31 29 16 29Q1 29 5 14Z" fill="#d5dce3" stroke="#ffffff" stroke-width="2"/><circle cx="11" cy="17" r="2" fill="#26354a"/><circle cx="21" cy="17" r="2" fill="#26354a"/><path d="M14 22H18L16 24Z" fill="#db8190"/>'
				"Araç": glyph = '<path d="M4 15L8 7H24L28 15V25H4Z" fill="#58a9df" stroke="#fff0b0" stroke-width="2"/><path d="M9 9H23L25 15H7Z" fill="#d6f3ff"/><circle cx="9" cy="25" r="4" fill="#17243a"/><circle cx="23" cy="25" r="4" fill="#17243a"/>'
				"Kamera": glyph = '<rect x="3" y="8" width="26" height="20" rx="4" fill="#d6e5f5"/><circle cx="16" cy="18" r="7" fill="#285c82" stroke="#ffffff" stroke-width="2"/>'
				"Zıpla": glyph = '<path d="M16 26V6M7 15L16 6L25 15" stroke="#ffffff" stroke-width="4" fill="none" stroke-linecap="round" stroke-linejoin="round"/>'
				"Koş": glyph = '<path d="M3 9H17L12 16H26L17 25" stroke="#ffffff" stroke-width="4" fill="none" stroke-linecap="round" stroke-linejoin="round"/>'
				"Dünyalar": glyph = '<path d="M3 7L12 3L21 7L29 3V25L21 29L12 25L3 29Z" fill="#8bd3a0" stroke="#ffffff" stroke-width="2"/>'
				"Çanta": glyph = '<rect x="5" y="9" width="22" height="20" rx="5" fill="#d99b51" stroke="#fff0c2" stroke-width="2"/><path d="M11 9V5H21V9M5 18H27" fill="none" stroke="#fff0c2" stroke-width="2"/>'
				"Işık gücü": glyph = '<path d="M18 2L5 18H14L12 30L28 12H18Z" fill="#ffd35a"/>'
				"Konuş / Görev": glyph = '<rect x="6" y="3" width="21" height="26" rx="3" fill="#ffe3a1"/><path d="M10 10H23M10 16H23M10 22H19" stroke="#805627" stroke-width="2"/>'
			if glyph != "":
				var icon_image = Image.new()
				var svg = '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 32 32">' + glyph + '</svg>'
				if icon_image.load_svg_from_string(svg,1.25) == OK:
					child.icon = ImageTexture.create_from_image(icon_image)
					child.expand_icon = true
					child.add_theme_constant_override("icon_max_width",40)
					child.add_theme_constant_override("h_separation",8)
		_style_game_controls(child)

func _setup_reward_sound():
	reward_sound = AudioStreamPlayer.new()
	reward_sound.stream = load("res://audio/reward.wav")
	add_child(reward_sound)
	reward_sound.volume_db = _audio_db(effects_level)


func _play_reward_sound():
	if effects_level > 0 and is_instance_valid(reward_sound):
		reward_sound.play()

func _show_world_reward():
	axis = Vector2.ZERO
	finger = -1
	camera_finger = -1
	if is_instance_valid(reward_dialog):
		return
	reward_dialog = AcceptDialog.new()
	_apply_dialog_theme(reward_dialog)
	reward_dialog.title = "TEBRİKLER ALPHAN!"
	reward_dialog.ok_button_text = "Maceraya devam"
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation",16)
	reward_dialog.add_child(content)
	var stars := Label.new()
	stars.text = "★ ★ ★"
	stars.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stars.add_theme_font_size_override("font_size",64)
	stars.add_theme_color_override("font_color",Color("#ffd35a"))
	content.add_child(stars)
	_reward_card_label(content,destinations[world_index] + " rozeti kazanıldı!",30,Color.WHITE)
	var score := Label.new()
	score.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	score.add_theme_font_size_override("font_size",38)
	score.add_theme_color_override("font_color",Color("#65e6a2"))
	score.text = "+0 XP"
	content.add_child(score)
	_adventure_goal(content,"Dünya koleksiyonu",world_completed.size(),8)
	_reward_card_label(content,"Yapı taşı koleksiyonuna +5 parça",24,Color("#ffd35a"))
	_reward_card_label(content,"Toplam: %d parça • Seviye %d" % [_brick_reward_count(), 1 + int(adventure_xp / 100.0)],22,Color("#65e6a2"))
	add_child(reward_dialog)
	reward_dialog.confirmed.connect(_close_reward)
	reward_dialog.canceled.connect(_close_reward)
	reward_dialog.popup_centered(Vector2i(720,420))
	stars.modulate.a = 0.0
	var animation := reward_dialog.create_tween()
	animation.tween_property(stars,"modulate:a",1.0,0.45)
	animation.tween_method(func(value: float): score.text = "+%d XP" % int(value),0.0,100.0,0.8)

func _close_reward():
	if is_instance_valid(reward_dialog):
		reward_dialog.queue_free()
		reward_dialog = null

func _decorate_world(index: int, tint: Color):
	var rng = RandomNumberGenerator.new()
	rng.seed = 8000 + index
	for i in range(38):
		var angle = rng.randf_range(0,TAU)
		var radius = rng.randf_range(14,25)
		var p = Vector3(cos(angle)*radius,0,sin(angle)*radius)
		if index == 1 or index == 8:
			var h = rng.randf_range(2.0,4.5)
			_part(world_zone,p+Vector3.UP*h*0.5,Vector3(0.35,h,0.35),Color(0.32,0.19,0.09))
			for tier in range(3):
				_rounded(world_zone,p+Vector3.UP*(h+tier*0.65),Vector3(2.8-tier*0.6,1.8,2.8-tier*0.6),tint.lerp(Color.DARK_GREEN,rng.randf()))
		elif index == 2:
			_rounded(world_zone,p,Vector3(5.0,1.6,3.0),Color(0.82,0.55,0.25))
			if i%4 == 0:
				_rounded(world_zone,p+Vector3.UP*1.3,Vector3(0.45,2.6,0.45),Color.DARK_OLIVE_GREEN)
		elif index == 3:
			_rounded(world_zone,p+Vector3.UP*0.2,Vector3(rng.randf_range(0.8,3.0),0.7,1.8),Color(0.35,0.38,0.44))
		else:
			var h = rng.randf_range(1.5,5.0)
			_part(world_zone,p+Vector3.UP*h*0.5,Vector3(1.8,h,1.8),tint.darkened(0.2))
			for floor_index in range(int(h)):
				_part(world_zone,p+Vector3(0,float(floor_index)+0.5,0.92),Vector3(1.1,0.35,0.05),Color.LIGHT_SKY_BLUE)

func _open_world_challenge():
	axis = Vector2.ZERO
	finger = -1
	camera_finger = -1
	var questions = [
		["", "", "", ""],
		["Ağaçlar hangi gazı kullanarak besin üretir?", "Karbondioksit", "Helyum", "Ağaçlar fotosentez yapar."],
		["Çölde suyu nasıl koruruz?", "Gerektiği kadar kullanarak", "Boşa akıtarak", "Su değerli bir kaynaktır."],
		["Ay ışığını nereden alır?", "Güneş", "Kendi içinden", "Ay güneş ışığını yansıtır."],
		["8 x 7 kaç eder?", "56", "54", "8 x 7 = 56"],
		["Su donunca ne olur?", "Katılaşır", "Gaz olur", "Buz suyun katı halidir."],
		["Kedi İngilizcede nedir?", "Cat", "Dog", "Cat = kedi."],
		["Geri dönüşüm neden önemlidir?", "Kaynakları korur", "Atıkları artırır", "Geri dönüşüm doğayı korur."],
		["Cesur kelimesinin zıt anlamı nedir?", "Korkak", "Yiğit", "Cesur ve korkak zıt anlamlıdır."]
	]
	var extra_questions = [
		["", "", "", ""],
		["Ormanda çöpleri ne yapmalıyız?", "Çöp kutusuna atmalıyız", "Yere bırakmalıyız", "Temiz orman canlıları korur."],
		["Bir litre kaç mililitredir?", "1000", "100", "Bir litre 1000 mililitredir."],
		["Dünya'nın doğal uydusu hangisidir?", "Ay", "Mars", "Ay Dünya'nın doğal uydusudur."],
		["72 bölü 8 kaçtır?", "9", "8", "8 kere 9 eşittir 72."],
		["Buz ısınınca ne olur?", "Erir", "Donar", "Buz eriyerek sıvı suya dönüşür."],
		["Bird hangi hayvandır?", "Kuş", "Balık", "Bird İngilizcede kuş demektir."],
		["Kağıt hangi kutuya atılmalı?", "Kağıt geri dönüşüm kutusuna", "Yere", "Kağıt yeniden kullanılabilir."],
		["Mutlu kelimesinin zıt anlamı nedir?", "Üzgün", "Neşeli", "Mutlu ve üzgün zıt anlamlıdır."]
	]
	var question = extra_questions[world_index] if randi() % 2 == 0 else questions[world_index]
	challenge_dialog = AcceptDialog.new()
	_apply_dialog_theme(challenge_dialog)
	challenge_dialog.title = "BİLGİ KAPISI"
	challenge_dialog.dialog_text = question[0]
	challenge_dialog.get_label().add_theme_font_size_override("font_size",32)
	var first_correct = randi() % 2 == 0
	challenge_dialog.ok_button_text = question[1] if first_correct else question[2]
	challenge_dialog.get_ok_button().add_theme_font_size_override("font_size",28)
	var other = challenge_dialog.add_button(question[2] if first_correct else question[1],true,"other")
	other.add_theme_font_size_override("font_size",28)
	add_child(challenge_dialog)
	challenge_dialog.confirmed.connect(func(): _finish_challenge(first_correct,str(question[3])))
	challenge_dialog.custom_action.connect(func(_action): _finish_challenge(not first_correct,str(question[3])))
	challenge_dialog.canceled.connect(func(): _finish_challenge(false,str(question[3])))
	challenge_dialog.popup_centered(Vector2i(900,350))

func _finish_challenge(correct: bool, explanation: String):
	if not is_instance_valid(challenge_dialog):
		return
	challenge_dialog.queue_free()
	challenge_dialog = null
	if correct:
		if not world_completed.has(world_index):
			world_completed.append(world_index)
			adventure_xp += 100
			_save_progress()
		_play_reward_sound()
		_show_world_reward()
	else:
		status.text = "İpucu: " + explanation
		var hint := AcceptDialog.new()
		challenge_dialog = hint
		_apply_dialog_theme(hint)
		hint.title = "Birlikte öğrenelim"
		hint.dialog_text = explanation
		hint.ok_button_text = "Yeniden dene"
		add_child(hint)
		var retry := func():
			if challenge_dialog == hint:
				challenge_dialog = null
				hint.queue_free()
				_open_world_challenge.call_deferred()
		hint.confirmed.connect(retry)
		hint.canceled.connect(retry)
		hint.popup_centered(Vector2i(720,300))

func _setup_adventure_music():
	adventure_music = AudioStreamPlayer.new()
	var wav := (load("res://audio/neighborhood.ogg") as AudioStreamOggVorbis).duplicate() as AudioStreamOggVorbis
	wav.loop = true
	adventure_music.stream = wav
	add_child(adventure_music)
	_apply_audio_settings()


func _forest_mesh(parent: Node3D, mesh: Mesh, at: Vector3, color: Color) -> MeshInstance3D:
	var item = MeshInstance3D.new()
	item.mesh = mesh
	var mat = StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.9
	item.material_override = mat
	parent.add_child(item)
	item.position = at
	return item

func _build_forest_detail(ground: StaticBody3D):
	var surface = ground.get_child(0) as MeshInstance3D
	if surface != null:
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(0.47,0.65,0.31)
		var noise = FastNoiseLite.new()
		noise.frequency = 0.08
		var tex = NoiseTexture2D.new()
		tex.width = 512
		tex.height = 512
		tex.noise = noise
		tex.seamless = true
		var ramp = Gradient.new()
		ramp.colors = PackedColorArray([Color(0.35,0.48,0.25),Color(0.85,0.92,0.58)])
		tex.color_ramp = ramp
		mat.albedo_texture = tex
		mat.uv1_scale = Vector3(14,14,14)
		surface.material_override = mat
	var rng = RandomNumberGenerator.new()
	rng.seed = 5401
	for i in range(44):
		var angle = float(i)*TAU/44.0
		var radius = rng.randf_range(20.0,26.0)
		var at = Vector3(cos(angle)*radius,0,sin(angle)*radius)
		var height = rng.randf_range(4.0,7.0)
		var trunk = CylinderMesh.new()
		trunk.top_radius = 0.16
		trunk.bottom_radius = 0.43
		trunk.height = height
		_forest_mesh(world_zone,trunk,at+Vector3.UP*height*0.5,Color(0.33,0.19,0.10))
		for j in range(3):
			var crown = CylinderMesh.new()
			crown.top_radius = 0.04
			crown.bottom_radius = 2.0-float(j)*0.4
			crown.height = 2.6
			_forest_mesh(world_zone,crown,at+Vector3.UP*(height-1.0+float(j)*1.2),Color(0.12,0.38+float(j)*0.08,0.20))
	for i in range(70):
		var at = Vector3(rng.randf_range(-24,24),0,rng.randf_range(-24,24))
		if at.length() < 4.0:
			continue
		var rock = SphereMesh.new()
		rock.radial_segments = 7
		rock.rings = 4
		var item = _forest_mesh(world_zone,rock,at,Color(0.36,0.43,0.35))
		item.scale = Vector3(rng.randf_range(0.4,1.5),0.35,rng.randf_range(0.4,1.4))
		item.rotation.y = rng.randf_range(0,TAU)
	print("FOREST_DETAIL_READY")

func _spawn_forest_animals():
	for i in range(12):
		var animal = Node3D.new()
		world_zone.add_child(animal)
		var kind = i % 3
		animal.set_meta("kind",kind)
		animal.set_meta("phase",float(i)*2.4)
		animal.set_meta("radius",5.0+float(i)*1.2)
		var fur = Color(0.72,0.48,0.26) if kind == 1 else Color(0.77,0.76,0.69)
		if kind == 2:
			fur = Color(0.18,0.48,0.78)
		_rounded(animal,Vector3(0,0.45,0),Vector3(0.55,0.65,0.9),fur)
		_rounded(animal,Vector3(0,0.75,-0.48),Vector3(0.42,0.44,0.42),fur)
		for side in [-1,1]:
			_rounded(animal,Vector3(side*0.14,0.8,-0.65),Vector3(0.065,0.075,0.06),Color.BLACK)
			if kind == 0:
				_rounded(animal,Vector3(side*0.13,1.08,-0.46),Vector3(0.13,0.55,0.14),fur)
			elif kind == 1:
				_part(animal,Vector3(side*0.15,1.13,-0.45),Vector3(0.06,0.55,0.06),Color.SADDLE_BROWN)
			else:
				var wing = Node3D.new()
				animal.add_child(wing)
				wing.position = Vector3(side*0.2,0.52,0)
				_rounded(wing,Vector3(side*0.3,0,0),Vector3(0.7,0.12,0.45),fur.lightened(0.25))
				wing.set_meta("wing",side)
		if kind != 2:
			for j in range(4):
				var leg = Node3D.new()
				animal.add_child(leg)
				leg.position = Vector3(-0.19 if j%2 == 0 else 0.19,0.42,-0.3 if j<2 else 0.3)
				_rounded(leg,Vector3(0,-0.22,0),Vector3(0.14,0.48,0.17),fur.darkened(0.2))
				leg.set_meta("leg",j)
		animal.scale = Vector3.ONE * (1.5 if kind == 1 else 0.7)
		forest_animals.append(animal)

func _update_forest_animals(delta: float):
	if world_index != 1:
		return
	forest_clock += delta
	for animal in forest_animals:
		if not is_instance_valid(animal):
			continue
		var kind: int = animal.get_meta("kind")
		var phase: float = animal.get_meta("phase")
		var radius: float = animal.get_meta("radius")
		var t = forest_clock*(0.24 if kind == 1 else 0.4)+phase
		var y = 3.0+sin(t*2.0)*0.6 if kind == 2 else (absf(sin(t*9.0))*0.12 if kind == 0 else 0.0)
		animal.position = Vector3(cos(t)*radius,y,sin(t)*radius)
		animal.rotation.y = -t
		for joint in animal.get_children():
			if joint.has_meta("leg"):
				joint.rotation.x = sin(t*12.0+float(joint.get_meta("leg")%2)*PI)*0.5
			elif joint.has_meta("wing"):
				joint.rotation.z = sin(forest_clock*13.0)*float(joint.get_meta("wing"))*0.7

func _build_home_details():
	_build_cottage_finish()
	# Open-front dollhouse layout preserves camera visibility.
	for x in [-2.5,2.5]:
		_box(Vector3(x,1.85,-9.82),Vector3(1.5,1.2,0.08),Color(0.48,0.78,0.91))
		for dx in [-0.78,0.78]:
			_box(Vector3(x+dx,1.85,-9.72),Vector3(0.09,1.35,0.12),Color.WHITE)
		for y in [1.2,2.5]:
			_box(Vector3(x,y,-9.72),Vector3(1.65,0.09,0.12),Color.WHITE)
	_box(Vector3(-2,0.8,-8.5),Vector3(2.2,0.7,0.3),Color(0.18,0.43,0.55))
	_box(Vector3(2.6,0.25,-8.9),Vector3(1.6,0.5,1.7),Color(0.72,0.53,0.32))
	_box(Vector3(2.6,0.56,-8.9),Vector3(1.5,0.18,1.6),Color(0.83,0.92,0.96))
	_box(Vector3(2.6,0.7,-9.45),Vector3(1.0,0.15,0.42),Color.WHITE)
	_box(Vector3(0,0.17,-6.5),Vector3(2.3,0.04,1.6),Color(0.75,0.35,0.24))
	for i in range(7):
		_box(Vector3(0,0.03,-3.5+float(i)*0.5),Vector3(1.5,0.06,0.42),Color(0.62,0.59,0.51))
	for x in [-3.5,3.5]:
		_box(Vector3(x,0.23,-4.5),Vector3(0.8,0.45,0.8),Color(0.55,0.27,0.16))
		_rounded(self,Vector3(x,0.75,-4.5),Vector3(0.85,0.85,0.85),Color.FOREST_GREEN)

func _show_family_bubble(speaker: Node3D, message: String):
	if is_instance_valid(family_bubble):
		family_bubble.queue_free()
	family_bubble = Label3D.new()
	speaker.add_child(family_bubble)
	family_bubble.position = Vector3(0,2.0,0)
	family_bubble.text = message
	family_bubble.font_size = 72
	family_bubble.pixel_size = 0.006
	family_bubble.outline_size = 20
	family_bubble.modulate = Color("#fff0c2")
	family_bubble.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	family_bubble.no_depth_test = true
	family_bubble_time = 5.0

func _update_family_presence(delta: float):
	if world_index != 0:
		mother.hide()
		father.hide()
		return
	var near_home = hero.position.distance_to(Vector3(0,1,-7)) < 5.0
	mother.visible = near_home
	father.visible = near_home
	if family_bubble_time > 0:
		family_bubble_time -= delta
		if family_bubble_time <= 0 and is_instance_valid(family_bubble):
			family_bubble.queue_free()


func _finish_level_one():
	if world_index != 1 or is_instance_valid(reward_dialog):
		return
	axis = Vector2.ZERO
	finger = -1
	camera_finger = -1
	if not world_completed.has(1):
		world_completed.append(1)
		adventure_xp += 100
		_save_progress()
	_travel_world(0)
	_play_reward_sound()
	_show_level_one_card()

func _show_level_one_card():
	reward_dialog = AcceptDialog.new()
	_apply_dialog_theme(reward_dialog)
	reward_dialog.title = "ALPHAN WORLD"
	reward_dialog.ok_button_text = "EVİME DÖN"
	var button = reward_dialog.get_ok_button()
	button.custom_minimum_size = Vector2(440,68)
	button.add_theme_font_size_override("font_size",30)
	button.add_theme_stylebox_override("normal",_game_panel(Color("#16865c"),Color("#85ef9d")))
	reward_dialog.add_theme_stylebox_override("panel",_game_panel(Color("#142b40"),Color("#e8b84b")))
	var content = VBoxContainer.new()
	content.custom_minimum_size = Vector2(700,440)
	content.add_theme_constant_override("separation",6)
	reward_dialog.add_child(content)
	var trophy = TextureRect.new()
	trophy.custom_minimum_size = Vector2(110,110)
	trophy.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	trophy.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	trophy.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var art = Image.new()
	var svg = '<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128"><circle cx="64" cy="64" r="60" fill="#29495b" stroke="#e8b84b" stroke-width="3"/><path d="M38 26H18V42Q18 62 43 62M90 26H110V42Q110 62 85 62" fill="none" stroke="#e8b84b" stroke-width="9"/><path d="M35 18H93V45Q93 74 64 79Q35 74 35 45Z" fill="#ffd35a" stroke="#fff0b0" stroke-width="3"/><path d="M64 78V96M46 100H82" stroke="#e8b84b" stroke-width="12" stroke-linecap="round"/><path d="M64 29L70 41L84 43L74 53L76 67L64 60L52 67L54 53L44 43L58 41Z" fill="#fff5cb"/></svg>'
	if art.load_svg_from_string(svg) == OK:
		trophy.texture = ImageTexture.create_from_image(art)
	content.add_child(trophy)
	_reward_card_label(content,"SEVİYE 1 TAMAMLANDI!",38,Color.WHITE)
	var stars_row = HBoxContainer.new()
	stars_row.alignment = BoxContainer.ALIGNMENT_CENTER
	stars_row.add_theme_constant_override("separation",24)
	content.add_child(stars_row)
	for i in range(3):
		var star = Label.new()
		star.text = "★"
		star.add_theme_font_size_override("font_size",58)
		star.add_theme_color_override("font_color",Color("#ffd35a"))
		stars_row.add_child(star)
		star.modulate.a = 0.0
		var reveal = create_tween()
		reveal.tween_interval(0.15+float(i)*0.22)
		reveal.tween_property(star,"modulate:a",1.0,0.22)
	_reward_card_label(content,"+100 XP",54,Color("#65e6a2"))
	_reward_card_label(content,"ORMAN ROZETİ   •   3/3 IŞIK",26,Color("#ffd35a"))
	_reward_card_label(content,"Harikasın Alphan! Bıdık ile eve döndün.",25,Color.WHITE)
	add_child(reward_dialog)
	reward_dialog.confirmed.connect(_close_reward)
	reward_dialog.canceled.connect(_close_reward)
	reward_dialog.popup_centered(Vector2i(800,600))

func _reward_card_label(parent: VBoxContainer, value: String, font_size: int, tint: Color):
	var item = Label.new()
	item.text = value
	item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	item.add_theme_font_size_override("font_size",font_size)
	item.add_theme_color_override("font_color",tint)
	parent.add_child(item)

func _apply_dialog_theme(dialog: Window):
	var skin = Theme.new()
	skin.default_font_size = 24
	skin.set_stylebox("panel","AcceptDialog",_game_panel(Color("#192a48"),Color("#e8b84b")))
	skin.set_stylebox("embedded_border","Window",_game_panel(Color("#192a48"),Color("#e8b84b")))
	skin.set_color("title_color","Window",Color("#fff0b0"))
	skin.set_font_size("title_font_size","Window",26)
	skin.set_color("font_color","Label",Color("#f5f7ff"))
	skin.set_color("font_color","Button",Color.WHITE)
	skin.set_stylebox("normal","Button",_game_panel(Color("#304778"),Color("#e8b84b")))
	skin.set_stylebox("hover","Button",_game_panel(Color("#41649b"),Color("#fff0b0")))
	skin.set_stylebox("pressed","Button",_game_panel(Color("#16865c"),Color("#85ef9d")))
	dialog.theme = skin
	if dialog is AcceptDialog:
		dialog.ok_button_text = "Tamam"
		dialog.get_ok_button().custom_minimum_size = Vector2(200,64)
		_apply_premium_button(dialog.get_ok_button(),Color("#23785e"))
		var message_label = dialog.get_label()
		message_label.add_theme_font_size_override("font_size",24)
		message_label.add_theme_constant_override("line_spacing",8)

func _build_cottage_finish():
	# Timber framing and stone plinth, kept outside the walkable interior.
	for x in [-4.05,4.05]:
		for z in [-9.8,-7.0,-4.15]:
			_box(Vector3(x,1.5,z),Vector3(0.22,3.1,0.24),Color("#65432c"))
		for y in [0.35,2.85]:
			_box(Vector3(x,y,-7),Vector3(0.28,0.22,5.9),Color("#805638"))
	for x in [-3.8,0.0,3.8]:
		_box(Vector3(x,1.5,-9.76),Vector3(0.18,3.0,0.18),Color("#805638"))
	for i in range(12):
		var x = -3.85+float(i)*0.7
		_box(Vector3(x,0.23,-9.7),Vector3(0.65,0.35,0.24),Color("#8c8475"))
	for x in [-2.5,2.5]:
		_box(Vector3(x,1.18,-9.48),Vector3(1.8,0.13,0.42),Color("#765035"))
		_box(Vector3(x,1.85,-9.6),Vector3(0.07,1.25,0.13),Color("#805638"))
		_box(Vector3(x,1.85,-9.6),Vector3(1.55,0.07,0.13),Color("#805638"))
	for side in [-1,1]:
		for i in range(8):
			var z = -3.8+float(i)*0.55
			_box(Vector3(float(side)*2.8,0.22,z),Vector3(0.16,0.45,0.16),Color("#a17b50"))
		_box(Vector3(float(side)*2.8,0.34,-1.9),Vector3(0.1,0.11,4.0),Color("#805638"))
		for i in range(7):
			var z = -3.6+float(i)*0.48
			var x = float(side)*(3.2+0.16*sin(float(i)))
			_rounded(self,Vector3(x,0.16,z),Vector3(0.4,0.32,0.4),Color("#427d40"))
			_rounded(self,Vector3(x,0.37,z),Vector3(0.19,0.18,0.19),Color("#e9b747") if i%2==0 else Color("#dc7291"))
	for x in [-1.05,1.05]:
		_box(Vector3(x,0.08,-4.0),Vector3(0.18,0.15,2.5),Color("#91816d"))

func _round_adventure_button(button: Button, base: Color):
	for state in ["normal","hover","pressed"]:
		var tint = base.lightened(0.22) if state == "hover" else base
		if state == "pressed":
			tint = base.darkened(0.28)
		var skin := StyleBoxFlat.new()
		skin.bg_color = tint.darkened(0.22)
		skin.border_color = Color("#e9cb83")
		skin.set_border_width_all(2)
		skin.set_corner_radius_all(26)
		skin.shadow_color = Color(0.04,0.08,0.15,0.7)
		skin.shadow_size = 3
		skin.shadow_offset = Vector2(0,2)
		for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:
			skin.set_content_margin(side,6.0)
		button.add_theme_stylebox_override(state,skin)
	button.expand_icon = true
	button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
	button.add_theme_constant_override("icon_max_width",24)
	button.add_theme_font_size_override("font_size",20)
	button.add_theme_color_override("font_outline_color",Color("#101522"))
	button.add_theme_constant_override("outline_size",3)

func _signature_nested_controls(root: Node):
	for child in root.get_children():
		if child is Button and child.text == "Koş":
			_round_adventure_button(child,Color("#67428d"))
		_signature_nested_controls(child)

var room_rug: MeshInstance3D
const ROOM_SAVE = "user://my_life_room.json"
var room_colors = [Color("#36a5ba"), Color("#e2a84f"), Color("#7965bb"), Color("#66a66d")]
var room_color_index := 0

func _room_prop(at: Vector3, dimensions: Vector3, tint: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	node.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	node.material_override = mat
	add_child(node)
	node.position = at
	return node

func _build_my_life_room():
	room_rug = _room_prop(Vector3(2.0, 0.19, -5.6), Vector3(2.3, 0.035, 1.65), room_colors[0])
	_room_prop(Vector3(-3.55, 0.85, -5.2), Vector3(0.55, 1.5, 1.25), Color("#e3bd86"))
	for y in [0.35, 0.85, 1.35]:
		_room_prop(Vector3(-3.23, y, -5.2), Vector3(0.08, 0.08, 1.15), Color("#775034"))
		for i in range(4):
			_room_prop(Vector3(-3.2, y + 0.16, -5.62 + i * 0.25), Vector3(0.22, 0.24, 0.18), room_colors[i])
	_room_prop(Vector3(3.45, 0.25, -5.0), Vector3(0.8, 0.18, 0.8), Color("#8799b1"))
	_room_prop(Vector3(3.45, 0.37, -5.0), Vector3(0.65, 0.12, 0.65), Color("#d8e4ed"))
	_room_prop(Vector3(2, 0.78, -8), Vector3(1.35, 0.08, 1.05), Color("#367e55"))
	for i in range(6):
		_room_prop(Vector3(1.5 + (i % 3) * 0.3, 0.92, -8.25 + (i / 3) * 0.3), Vector3(0.26, 0.2, 0.26), room_colors[i % 4])
	var sign := Label3D.new()
	sign.text = "Odamı düzenle"
	sign.font_size = 40
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(sign)
	sign.position = Vector3(-3.2, 1.9, -5.2)
	if FileAccess.file_exists(ROOM_SAVE):
		var data = JSON.parse_string(FileAccess.get_file_as_string(ROOM_SAVE))
		if data is Dictionary:
			room_color_index = clampi(int(data.get("rug", 0)), 0, 3)
	_apply_room_color()

func _apply_room_color():
	var mat := room_rug.material_override as StandardMaterial3D
	mat.albedo_color = room_colors[room_color_index]

func _open_room_preferences():
	var dialog := AcceptDialog.new()
	dialog.title = "Alphan'ın odası"
	dialog.dialog_text = "Halının rengini seç ve odanı kişiselleştir."
	dialog.ok_button_text = "Kapat"
	_apply_dialog_theme(dialog)
	for i in range(4):
		dialog.add_button(["Turkuaz", "Altın", "Mor", "Yeşil"][i], true, str(i))
	add_child(dialog)
	dialog.custom_action.connect(func(action: StringName):
		room_color_index = clampi(int(String(action)), 0, 3)
		_apply_room_color()
		var file := FileAccess.open(ROOM_SAVE, FileAccess.WRITE)
		if file != null:
			file.store_string(JSON.stringify({"rug": room_color_index}))
			file.close()
	)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered(Vector2i(620, 240))

var home_action: Button
var home_location: Label

func _setup_return_navigation(hud: CanvasLayer):
	var home := Button.new()
	home.text = "Eve dön"
	hud.add_child(home)
	home.position = Vector2(960, 12)
	home.size = Vector2(200, 70)
	home.add_theme_font_size_override("font_size", 25)
	_apply_premium_button(home, Color("#245b65"))
	home.pressed.connect(_toggle_home_navigation)
	var location := Label.new()
	hud.add_child(location)
	location.position = Vector2(290, 75)
	location.add_theme_font_size_override("font_size", 22)
	location.add_theme_color_override("font_color", Color.WHITE)
	location.add_theme_color_override("font_shadow_color", Color.BLACK)
	location.add_theme_constant_override("shadow_offset_x", 2)
	location.add_theme_constant_override("shadow_offset_y", 2)
	home_action = home
	home_location = location
	_update_home_navigation()

func _is_at_home() -> bool:
	return world_index == 0 and is_instance_valid(hero) and Vector2(hero.position.x,hero.position.z + 4.0).length() < 3.0

func _update_home_navigation() -> void:
	if not is_instance_valid(home_action):
		return
	var inside := _is_at_home()
	var caption := "Mahalleye çık" if inside else "Eve dön"
	var location_text := "Konum: " + ("Ev" if inside else str(destinations[world_index]))
	if home_action.text != caption:
		home_action.text = caption
	if home_location.text != location_text:
		home_location.text = location_text

func _toggle_home_navigation() -> void:
	if _gameplay_blocked():
		return
	if _is_at_home():
		_save_progress()
		_travel_world(0)
	else:
		_return_to_home()
	_update_home_navigation()

func _return_to_home():
	_save_progress()
	_travel_world(0)
	hero.position = Vector3(0, 1, -3.5)
	cat.position = Vector3(1, 0, -3.5)
	cam.position = hero.position + Vector3(0, 4, 8)
	camera_focus_ready = false
	status.text = "Evine hoş geldin Alphan!"

var surface_cache: Dictionary = {}

func _home_surface(kind: String, tint: Color) -> StandardMaterial3D:
	var key := kind + tint.to_html()
	if surface_cache.has(key):
		return surface_cache[key] as StandardMaterial3D
	var image := Image.create(256, 256, false, Image.FORMAT_RGB8)
	var noise := FastNoiseLite.new()
	noise.seed = 71
	noise.frequency = 0.075
	for y in range(256):
		for x in range(256):
			var v := noise.get_noise_2d(float(x), float(y))
			var shade := 0.92 + v * 0.13
			if kind == "wood":
				var row := y / 32
				shade += 0.045 * sin(float(x) * 0.08 + v * 4.0)
				if y % 32 < 2 or (x + int(row) * 61) % 128 < 2:
					shade *= 0.62
			image.set_pixel(x, y, Color(shade, shade, shade))
	image.generate_mipmaps()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.albedo_texture = ImageTexture.create_from_image(image)
	mat.roughness = 0.72 if kind == "wood" else 0.94
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3(1.5, 1.5, 1.5)
	surface_cache[key] = mat
	return mat

func _apply_home_surface_upgrade():
	var parquet := _home_surface("wood", Color("#bd956b"))
	var plaster := _home_surface("plaster", Color("#e7d8c4"))
	for child in get_children():
		if not child is MeshInstance3D:
			continue
		var mesh := child as MeshInstance3D
		if not mesh.mesh is BoxMesh:
			continue
		var dimensions := (mesh.mesh as BoxMesh).size
		if mesh.position.distance_to(Vector3(0, 0.08, -7)) < 0.05 and dimensions.x > 7.9:
			mesh.material_override = parquet
		elif dimensions.y >= 2.9 and (mesh.position.distance_to(Vector3(0, 1.5, -10)) < 0.05 or mesh.position.distance_to(Vector3(-4, 1.5, -7)) < 0.05 or mesh.position.distance_to(Vector3(4, 1.5, -7)) < 0.05):
			mesh.material_override = plaster

func _soft_furniture(at: Vector3, dimensions: Vector3, tint: Color):
	var node := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radial_segments = 24
	mesh.rings = 12
	node.mesh = mesh
	node.scale = dimensions
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = 0.92
	node.material_override = mat
	add_child(node)
	node.position = at

func _build_furniture_detail():
	# Keep the existing walkable floor and furniture collision.
	_premium_round_part(Vector3(-2, 0.96, -8), Vector3(1.94, 0.25, 0.96), 0.11, Color("#e8e1d5"))
	_premium_round_part(Vector3(-2.65, 1.10, -8), Vector3(0.52, 0.20, 0.75), 0.095, Color("#fff5e4"))
	_premium_round_part(Vector3(-1.65, 1.08, -8), Vector3(1.15, 0.14, 0.96), 0.065, Color("#648eaa"))
	for i in range(8):
		_room_prop(Vector3(-2.15 + i * 0.14, 1.155, -8), Vector3(0.018, 0.009, 0.83), Color("#a7c3d1"))
	_premium_round_part(Vector3(-3.05, 1.12, -8), Vector3(0.13, 0.95, 1.12), 0.055, Color("#857264"))
	# Compact reading lamp and storage beside the bed.
	_premium_round_part(Vector3(-3.18, 0.46, -6.95), Vector3(0.62, 0.64, 0.58), 0.045, Color("#a88c6e"))
	for y in [0.35, 0.60]:
		_room_prop(Vector3(-2.855, y, -6.95), Vector3(0.035, 0.20, 0.49), Color("#d5bda0"))
		_room_prop(Vector3(-2.82, y, -6.95), Vector3(0.04, 0.035, 0.16), Color("#665548"))
	_room_prop(Vector3(-3.18, 0.89, -6.95), Vector3(0.045, 0.25, 0.045), Color("#77624c"))
	var shade := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 0.12
	cone.bottom_radius = 0.22
	cone.height = 0.23
	shade.mesh = cone
	var shade_mat := StandardMaterial3D.new()
	shade_mat.albedo_color = Color("#f4dcb3")
	shade.material_override = shade_mat
	add_child(shade)
	shade.position = Vector3(-3.18, 1.10, -6.95)
	# Workshop storage trays with visible brick colors.
	for i in range(3):
		var z := -8.48 + float(i) * 0.32
		_premium_round_part(Vector3(2.48, 0.87, z), Vector3(0.30, 0.12, 0.26), 0.035, Color("#687d91"))
		for j in range(3):
			var brick_color: Color = [Color("#e3b447"), Color("#d96857"), Color("#559a83")][(i + j) % 3]
			_room_prop(Vector3(2.39 + float(j) * 0.09, 0.95, z), Vector3(0.075, 0.055, 0.14), brick_color)
	for x in [1.4, 2.6]:
		for z in [-8.45, -7.55]:
			_room_prop(Vector3(x, 0.33, z), Vector3(0.09, 0.48, 0.09), Color("#745238"))
	for x in [-2.5, 2.5]:
		for side in [-1, 1]:
			for fold in range(5):
				var px := float(x) + float(side) * (0.52 + fold * 0.065)
				_room_prop(Vector3(px, 1.85, -9.39), Vector3(0.09, 1.45, 0.11 + 0.04 * (fold % 2)), Color("#e6d5b8"))
		_room_prop(Vector3(x, 2.62, -9.39), Vector3(1.95, 0.055, 0.055), Color("#514337"))

func _build_home_living_annex():
	# Open-front rooms adjoining the existing entrance, with a clear central aisle.
	var floor_mat := _home_surface("wood", Color("#b99774"))
	var floor := _room_prop(Vector3(0, 0.09, -2.1), Vector3(7.8, 0.12, 3.6), Color.WHITE)
	floor.material_override = floor_mat
	_box(Vector3(-3.95, 1.45, -2.1), Vector3(0.16, 2.9, 3.6), Color("#e5d8c8"))
	_box(Vector3(3.95, 1.45, -2.1), Vector3(0.16, 2.9, 3.6), Color("#e5d8c8"))
	_premium_sofa()
	_premium_kitchen()

func _upgrade_neighborhood_streets():
	var asphalt := _home_surface("plaster", Color("#555b60"))
	var pavement := _home_surface("plaster", Color("#b7b1a6"))
	# Keep the home entrance and central walking route clear.
	for side in [-1, 1]:
		var x := float(side) * 5.0
		var road := _room_prop(Vector3(x, 0.075, 4), Vector3(2.5, 0.04, 40), Color.WHITE)
		road.material_override = asphalt
		var walk := _room_prop(Vector3(float(side) * 6.65, 0.12, 4), Vector3(0.75, 0.12, 40), Color.WHITE)
		walk.material_override = pavement
		for i in range(20):
			_room_prop(Vector3(float(side) * 6.23, 0.14, -15.5 + i * 2), Vector3(0.13, 0.12, 1.96), Color("#d2cec4"))
	for i in range(6):
		var x := -8.0 if i % 2 == 0 else 8.0
		var z := -12.0 + i * 4.0
		for offset in [-1.25, 1.25]:
			_room_prop(Vector3(x + offset, 1.3, z + 2.18), Vector3(1.05, 0.09, 0.25), Color("#d7c5a8"))
			_room_prop(Vector3(x + offset, 1.8, z + 2.18), Vector3(0.045, 0.78, 0.04), Color("#e8e0d4"))
		for offset in [-1.85, 1.85]:
			_room_prop(Vector3(x + offset, 1.5, z + 2.14), Vector3(0.13, 2.9, 0.12), Color("#79563e"))
		_room_prop(Vector3(x, 2.8, z + 2.14), Vector3(3.9, 0.14, 0.13), Color("#79563e"))
	for i in range(6):
		_room_prop(Vector3(5, 0.105, 5 + i * 0.32), Vector3(2.1, 0.015, 0.15), Color("#e9e5da"))

var neighborhood_walkers: Array[Dictionary] = []

func _spawn_living_neighborhood():
	for i in range(4):
		var walker := Node3D.new()
		add_child(walker)
		var tint: Color = [Color("#527b91"), Color("#b88c55"), Color("#876f98"), Color("#56816a")][i]
		_person_placeholder(walker, tint)
		var moving_parts: Array[Node3D] = []
		for child in walker.get_children():
			if child is Node3D and (child.position.y < -0.4 or absf(child.position.x) > 0.4):
				moving_parts.append(child)
		neighborhood_walkers.append({"node":walker,"parts":moving_parts,"phase":float(i)*0.23,"lane":-6.65 if i%2==0 else 6.65})

func _update_living_neighborhood(delta: float):
	for entry in neighborhood_walkers:
		var walker: Node3D = entry["node"]
		walker.visible = world_index == 0
		if not walker.visible:
			continue
		entry["phase"] = fposmod(float(entry["phase"]) + delta * 0.025, 1.0)
		var phase: float = entry["phase"]
		var forward := phase < 0.5
		var z := lerpf(-14.0, 14.0, 1.0 - absf(phase * 2.0 - 1.0))
		walker.position = Vector3(float(entry["lane"]), 1.02 + sin(patrol_time * 9.0) * 0.025, z)
		walker.rotation.y = lerp_angle(walker.rotation.y, PI if forward else 0.0, minf(delta * 6.0, 1.0))
		_pose_pedestrian(walker, patrol_time * 7.0 + phase * TAU, delta)

var ambient_traffic: Array[Dictionary] = []

func _spawn_ambient_traffic():
	for i in range(2):
		var vehicle := Node3D.new()
		add_child(vehicle)
		var tint := Color("#537c9b") if i == 0 else Color("#c8b9a0")
		_rounded(vehicle, Vector3(0,0.48,0), Vector3(1.35,0.65,2.5), tint)
		_rounded(vehicle, Vector3(0,0.91,0.1), Vector3(1.1,0.6,1.35), Color("#394e60"))
		_rounded(vehicle, Vector3(0,1.15,0.1), Vector3(1.05,0.14,1.0), tint)
		for x in [-0.66,0.66]:
			for z in [-0.82,0.82]:
				var wheel := MeshInstance3D.new()
				var tire := CylinderMesh.new()
				tire.top_radius = 0.29
				tire.bottom_radius = 0.29
				tire.height = 0.18
				tire.radial_segments = 16
				wheel.mesh = tire
				var rubber := StandardMaterial3D.new()
				rubber.albedo_color = Color("#24272b")
				wheel.material_override = rubber
				vehicle.add_child(wheel)
				wheel.position = Vector3(x,0.3,z)
				wheel.rotation.z = PI/2
			_part(vehicle,Vector3(x*0.75,0.48,-1.15),Vector3(0.24,0.15,0.12),Color("#fff2cb"))
			_part(vehicle,Vector3(x*0.75,0.48,1.15),Vector3(0.24,0.15,0.12),Color("#a92e32"))
		ambient_traffic.append({"node":vehicle,"z":-17.0 + i*30.0,"lane":5.0 if i==0 else -5.0,"direction":1.0 if i==0 else -1.0})

func _update_ambient_traffic(delta: float):
	for entry in ambient_traffic:
		var vehicle: Node3D = entry["node"]
		vehicle.visible = world_index == 0
		if not vehicle.visible:
			continue
		var direction: float = entry["direction"]
		var z: float = entry["z"]
		var lane: float = entry["lane"]
		var blocked := absf(hero.position.x-lane)<1.7 and absf(hero.position.z-z)<3.5
		if not blocked:
			z += direction * delta * 2.2
		if z > 20.0:
			z = -20.0
		elif z < -20.0:
			z = 20.0
		entry["z"] = z
		vehicle.position = Vector3(lane,0.12,z)
		vehicle.rotation.y = PI if direction > 0 else 0.0

func _build_premium_landscape():
	var rng := RandomNumberGenerator.new()
	rng.seed = 812
	# Amasya-inspired distant riverfront skyline, outside the playable area.
	for i in range(10):
		var x := -27.0 + float(i) * 6.0
		var z := 34.0 + rng.randf_range(0.0, 2.0)
		var h := rng.randf_range(3.8, 5.5)
		_room_prop(Vector3(x,h*0.5,z),Vector3(4.8,h,4.2),Color("#e9dfcc"))
		_room_prop(Vector3(x,0.45,z),Vector3(4.9,0.9,4.3),Color("#827c70"))
		for floor_index in range(2):
			var y := 1.4 + float(floor_index)*1.7
			for dx in [-1.45,0.0,1.45]:
				_room_prop(Vector3(x+dx,y,z-2.13),Vector3(0.92,1.15,0.10),Color("#514136"))
				_room_prop(Vector3(x+dx,y,z-2.20),Vector3(0.70,0.91,0.06),Color("#7298a6"))
				_room_prop(Vector3(x+dx,y,z-2.25),Vector3(0.045,0.91,0.04),Color("#f0e5cf"))
		var roof_a := _room_prop(Vector3(x-1.27,h+0.55,z),Vector3(3.0,0.18,4.7),Color("#854c3c"))
		roof_a.rotation.z = 0.38
		var roof_b := _room_prop(Vector3(x+1.27,h+0.55,z),Vector3(3.0,0.18,4.7),Color("#854c3c"))
		roof_b.rotation.z = -0.38
		_room_prop(Vector3(x+1.1,h+0.9,z+0.6),Vector3(0.45,1.3,0.45),Color("#a78d77"))
	# Decorative river beyond the playable boundary; no gameplay collision changes.
	var river := _room_prop(Vector3(0,0.18,41),Vector3(76,0.12,7),Color("#387e89"))
	var water := StandardMaterial3D.new()
	water.albedo_color = Color("#387e89")
	water.roughness = 0.28
	water.metallic = 0.15
	river.material_override = water
	for bank_z in [37.2,44.8]:
		_room_prop(Vector3(0,0.36,bank_z),Vector3(76,0.55,0.7),Color("#a39b86"))
		_room_prop(Vector3(0,0.68,bank_z),Vector3(76,0.12,0.85),Color("#d0c5ae"))
	for bridge_x in [-14.0,14.0]:
		_room_prop(Vector3(bridge_x,0.85,41),Vector3(3.4,0.4,9.5),Color("#b3a38d"))
		for dx in [-1.55,1.55]:
			_room_prop(Vector3(bridge_x+dx,1.5,41),Vector3(0.15,0.15,9.5),Color("#514c43"))
			for j in range(7):
				_room_prop(Vector3(bridge_x+dx,1.15,36.7+float(j)*1.4),Vector3(0.13,0.7,0.13),Color("#514c43"))
	# Layered distant hills beyond the playable boundary.
	for i in range(12):
		var angle := float(i) * TAU / 12.0
		var hill := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radial_segments = 24
		mesh.rings = 12
		hill.mesh = mesh
		hill.scale = Vector3(rng.randf_range(20,32),rng.randf_range(8,15),rng.randf_range(18,26))
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("#71877b").lerp(Color("#9daaa0"),rng.randf())
		mat.roughness = 1.0
		hill.material_override = mat
		add_child(hill)
		hill.position = Vector3(cos(angle)*48,-4,sin(angle)*48)
	# Instanced tree trunks and layered crowns for a richer skyline.
	var tree_rng := RandomNumberGenerator.new()
	tree_rng.seed = 127
	var tree_positions: Array[Vector3] = []
	for i in range(28):
		tree_positions.append(Vector3(-29.0 + float(i % 14)*4.4,0,30.0 if i < 14 else 46.0))
	for layer in range(3):
		var batch := MultiMeshInstance3D.new()
		var instances := MultiMesh.new()
		instances.transform_format = MultiMesh.TRANSFORM_3D
		instances.use_colors = true
		var material := StandardMaterial3D.new()
		material.vertex_color_use_as_albedo = true
		material.roughness = 1.0
		if layer == 0:
			var trunk := CylinderMesh.new()
			trunk.top_radius = 0.13
			trunk.bottom_radius = 0.24
			trunk.height = 3.2
			trunk.radial_segments = 8
			trunk.material = material
			instances.mesh = trunk
		else:
			var canopy := SphereMesh.new()
			canopy.radial_segments = 12
			canopy.rings = 8
			canopy.material = material
			instances.mesh = canopy
		instances.instance_count = tree_positions.size()
		for i in range(tree_positions.size()):
			var p := tree_positions[i]
			var dimensions := Vector3.ONE if layer == 0 else Vector3(2.7,2.3,2.5) * (1.0 if layer == 1 else 0.75)
			p.y = 1.6 if layer == 0 else (3.1 if layer == 1 else 4.1)
			instances.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(dimensions),p))
			instances.set_instance_color(i,Color("#76563c") if layer == 0 else Color("#315d39").lerp(Color("#79994e"),tree_rng.randf()))
		batch.multimesh = instances
		add_child(batch)
	# Reusable instanced foliage, with no additional physics bodies.
	var foliage := MultiMeshInstance3D.new()
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	var crown := SphereMesh.new()
	crown.radial_segments = 12
	crown.rings = 6
	var leaves := StandardMaterial3D.new()
	leaves.vertex_color_use_as_albedo = true
	leaves.roughness = 1.0
	crown.material = leaves
	multi.mesh = crown
	multi.instance_count = 96
	for i in range(96):
		var side := -1.0 if i%2==0 else 1.0
		var x := side * rng.randf_range(17,26)
		var z := rng.randf_range(-26,26)
		var size := rng.randf_range(0.45,1.15)
		multi.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3(size,size*0.8,size)),Vector3(x,size*0.35,z)))
		multi.set_instance_color(i,Color("#416c38").lerp(Color("#8da35a"),rng.randf()))
	foliage.multimesh = multi
	add_child(foliage)

var family_animation_entries: Array[Dictionary] = []

func _bind_family_animation(parent: Node3D):
	var player := parent.find_child("AnimationPlayer",true,false) as AnimationPlayer
	var model: Node3D = null
	for child in parent.get_children():
		if child is Node3D and not child is Label3D:
			model = child
			break
	family_animation_entries.append({"parent":parent,"player":player,"model":model,"base":model.position if model != null else Vector3.ZERO})

func _update_family_animation(delta: float):
	for entry in family_animation_entries:
		var parent: Node3D = entry["parent"]
		if not parent.visible or world_index != 0:
			continue
		var player: AnimationPlayer = entry["player"]
		if is_instance_valid(player):
			for clip in player.get_animation_list():
				if "idle" in clip.to_lower():
					if player.current_animation != clip or not player.is_playing():
						player.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
						player.play(clip,0.25)
					break
		else:
			var model: Node3D = entry["model"]
			if is_instance_valid(model):
				var base: Vector3 = entry["base"]
				model.position = model.position.lerp(base + Vector3.UP * sin(patrol_time*2.0)*0.012, minf(delta*5.0,1.0))

func _setup_premium_map(hud: CanvasLayer):
	var panel := PanelContainer.new()
	panel.position = Vector2(990,100)
	panel.size = Vector2(172,172)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.045,0.085,0.12,0.86)
	style.set_corner_radius_all(14)
	style.set_border_width_all(1)
	style.border_color = Color("#78939e")
	panel.add_theme_stylebox_override("panel",style)
	hud.add_child(panel)
	var map := Control.new()
	map.custom_minimum_size = Vector2(172,172)
	map.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(map)
	map.draw.connect(func():
		var center := Vector2(86,86)
		if world_index == 0:
			map.draw_rect(Rect2(70,12,32,148),Color("#4b5d65"))
			for x in [49.0,123.0]:
				map.draw_line(Vector2(x,12),Vector2(x,160),Color("#84928e"),4)
			map.draw_rect(Rect2(70,56,32,20),Color("#d0ad79"))
			map.draw_rect(Rect2(65,122,42,20),Color("#87b5a5"))
		else:
			map.draw_rect(Rect2(12,12,148,148),Color("#31534e"),false,2)
			for reward in world_rewards:
				if is_instance_valid(reward) and reward.visible and not reward.is_queued_for_deletion():
					var p := (center + Vector2(reward.global_position.x,reward.global_position.z)*2.6).clamp(Vector2(8,8),Vector2(164,164))
					map.draw_circle(p,3,Color("#79e8b1"))
		if is_instance_valid(hero):
			var point := center + Vector2(hero.position.x,hero.position.z)*2.6
			point = point.clamp(Vector2(8,8),Vector2(164,164))
			map.draw_circle(point,5,Color("#ffffff"))
			var target := _premium_target()
			var marker := (center + Vector2(target.x,target.z)*2.6).clamp(Vector2(8,8),Vector2(164,164))
			if world_index == 0 or not world_rewards.is_empty():
				map.draw_line(point,marker,Color("#ffd35a"),2)
				map.draw_circle(marker,5,Color("#ffd35a"))
			var heading := Vector2(-sin(hero.rotation.y),-cos(hero.rotation.y))
			map.draw_line(point,point+heading*11,Color("#ffffff"),2)
	)
	var expand := Button.new()
	expand.text = "Haritayı aç"
	expand.position = Vector2(990,345)
	expand.size = Vector2(172,42)
	hud.add_child(expand)
	expand.pressed.connect(_open_city_atlas)
	var guide := Label.new()
	guide.position = Vector2(930,276)
	guide.size = Vector2(242,58)
	guide.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	guide.add_theme_font_size_override("font_size",18)
	guide.add_theme_color_override("font_color",Color("#ffd35a"))
	guide.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(guide)
	var refresh := Timer.new()
	refresh.wait_time = 0.15
	refresh.autostart = true
	hud.add_child(refresh)
	refresh.timeout.connect(func():
		panel.visible = not menu_open
		guide.visible = panel.visible
		expand.visible = panel.visible
		if panel.visible:
			guide.text = _premium_guidance()
			map.queue_redraw()
	)

# Rounded upholstery mesh with smooth normals, independent collision.
func _premium_round_part(pos: Vector3, dims: Vector3, radius: float, tint: Color) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 32
	mesh.rings = 16
	var arrays := mesh.get_mesh_arrays()
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var inner := dims * 0.5 - Vector3.ONE * radius
	for i in range(verts.size()):
		var n := normals[i]
		var q := Vector3(signf(n.x), signf(n.y), signf(n.z))
		verts[i] = q * inner + n * radius
	arrays[Mesh.ARRAY_VERTEX] = verts
	var surface := ArrayMesh.new()
	surface.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var part := MeshInstance3D.new()
	part.mesh = surface
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = 0.86
	part.material_override = mat
	add_child(part)
	part.position = pos

func _premium_sofa() -> void:
	# Layered upholstered sofa with separate arms, back and seat cushions.
	var fabric := Color("#647c77")
	var cushion := Color("#9aafa5")
	_premium_round_part(Vector3(-3.18, 0.35, -2.2), Vector3(1.06, 0.36, 2.35), 0.12, fabric)
	_premium_round_part(Vector3(-3.60, 0.81, -2.2), Vector3(0.28, 0.95, 2.35), 0.13, fabric)
	for z in [-3.27, -1.13]:
		_premium_round_part(Vector3(-3.15, 0.66, z), Vector3(1.05, 0.49, 0.25), 0.12, fabric)
	for z in [-2.86, -2.2, -1.54]:
		_premium_round_part(Vector3(-3.08, 0.58, z), Vector3(0.78, 0.23, 0.63), 0.105, cushion)
		_premium_round_part(Vector3(-3.48, 0.94, z), Vector3(0.23, 0.59, 0.62), 0.105, cushion)
	for x in [-3.55, -2.82]:
		for z in [-3.12, -1.28]:
			_room_prop(Vector3(x, 0.16, z), Vector3(0.09, 0.22, 0.09), Color("#44352a"))
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var bounds := BoxShape3D.new()
	bounds.size = Vector3(1.06, 0.85, 2.35)
	shape.shape = bounds
	body.add_child(shape)
	add_child(body)
	body.position = Vector3(-3.18, 0.48, -2.2)
	_premium_round_part(Vector3(-1.85, 0.43, -2.2), Vector3(0.76, 0.10, 1.24), 0.045, Color("#a47b55"))
	for x in [-2.12, -1.58]:
		for z in [-2.67, -1.73]:
			_room_prop(Vector3(x, 0.25, z), Vector3(0.065, 0.35, 0.065), Color("#44352a"))
	_room_prop(Vector3(-1.85, 0.49, -2.45), Vector3(0.23, 0.035, 0.31), Color("#d9b56c"))

func _premium_kitchen() -> void:
	_box(Vector3(3.4, 0.48, -2.5), Vector3(0.9, 0.9, 2.4), Color("#d9d2c3"))
	_premium_round_part(Vector3(3.4, 0.96, -2.5), Vector3(0.98, 0.09, 2.45), 0.035, Color("#45494c"))
	for z in [-3.25, -2.5, -1.75]:
		_premium_round_part(Vector3(2.93, 0.55, z), Vector3(0.055, 0.67, 0.70), 0.025, Color("#eee5d6"))
		_room_prop(Vector3(2.88, 0.76, z), Vector3(0.07, 0.035, 0.25), Color("#777b80"))
		_premium_round_part(Vector3(3.65, 1.92, z), Vector3(0.48, 0.65, 0.70), 0.025, Color("#b3a28b"))
		_room_prop(Vector3(3.38, 1.73, z), Vector3(0.07, 0.035, 0.22), Color("#777b80"))
	_room_prop(Vector3(3.4, 1.02, -3.2), Vector3(0.58, 0.035, 0.58), Color("#aab6ba"))
	_room_prop(Vector3(3.4, 1.04, -3.2), Vector3(0.43, 0.02, 0.43), Color("#596970"))
	_room_prop(Vector3(3.7, 1.15, -3.2), Vector3(0.045, 0.25, 0.045), Color("#d5dadd"))
	_room_prop(Vector3(3.61, 1.27, -3.2), Vector3(0.21, 0.045, 0.045), Color("#d5dadd"))
	_room_prop(Vector3(3.4, 1.025, -2.22), Vector3(0.68, 0.025, 0.76), Color("#22272b"))
	for x in [3.23, 3.57]:
		for z in [-2.42, -2.02]:
			var burner := MeshInstance3D.new()
			var ring := TorusMesh.new()
			ring.inner_radius = 0.095
			ring.outer_radius = 0.115
			burner.mesh = ring
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color("#85888b")
			burner.material_override = mat
			add_child(burner)
			burner.position = Vector3(x, 1.05, z)
	_box(Vector3(3.45, 0.9, -0.75), Vector3(0.8, 1.8, 0.7), Color("#dce1e3"))
	for y in [0.47, 1.37]:
		_premium_round_part(Vector3(3.02, y, -0.75), Vector3(0.09, 0.82, 0.69), 0.035, Color("#e7ebed"))
		_room_prop(Vector3(2.95, y, -0.55), Vector3(0.06, 0.32, 0.045), Color("#68757b"))

func _pose_pedestrian(parent: Node3D, phase: float, delta: float) -> void:
	var blend := minf(delta * 14.0, 1.0)
	for joint in parent.get_children():
		if not joint.has_meta("gait_kind"):
			continue
		var side: float = joint.get_meta("gait_side")
		var wave := sin(phase) * side
		var is_leg: bool = joint.get_meta("gait_kind") == "leg"
		joint.rotation.x = lerpf(joint.rotation.x, wave * (0.52 if is_leg else -0.40), blend)
		for lower in joint.get_children():
			if lower.has_meta("gait_knee"):
				lower.rotation.x = lerpf(lower.rotation.x, maxf(0.0, -wave) * 0.85, blend)
			elif lower.has_meta("gait_elbow"):
				lower.rotation.x = lerpf(lower.rotation.x, -0.20 - maxf(0.0, wave) * 0.35, blend)

var story_earned: Array[String] = []

func _story_goals() -> Array[Dictionary]:
	return [
		{"id":"friend","title":"İlk dostluk","hint":"Evde Bıdık ile ilgilen: %d/20" % pet_bond,"done":pet_bond >= 20,"xp":25},
		{"id":"student","title":"Okul yolculuğu","hint":"Okulda üç ders tamamla: %d/3" % lesson_index,"done":lesson_index >= 3,"xp":50},
		{"id":"explorer","title":"İlk kayıp ışık","hint":"Bir macera dünyasını tamamla.","done":world_completed.size() >= 1,"xp":50},
		{"id":"scholar","title":"Bilgi kahramanı","hint":"Tüm okul derslerini tamamla.","done":lesson_index >= lessons.size(),"xp":100},
		{"id":"guardian","title":"Işık muhafızı","hint":"Sekiz dünya rozetini topla: %d/8" % world_completed.size(),"done":world_completed.size() >= 8,"xp":150}
	]

func _refresh_story_quests() -> void:
	for goal in _story_goals():
		var key: String = goal["id"]
		if story_earned.has(key):
			continue
		if not bool(goal["done"]):
			break
		story_earned.append(key)
		adventure_xp += int(goal["xp"])

var premium_outfit: int = 0
var premium_accessory: MeshInstance3D

func _region_open(index: int) -> bool:
	if index < 0 or index >= destinations.size():
		return false
	if index <= 1 or world_completed.has(index):
		return true
	return world_completed.has(index - 1)

func _region_hint(index: int) -> String:
	if _region_open(index):
		return "Keşfe hazır"
	if index > 1 and index < destinations.size():
		return destinations[index - 1] + " tamamlanmalı"
	return "Bölge bulunamadı"

func _brick_reward_count() -> int:
	var count := 0
	for i in range(1, destinations.size()):
		if world_completed.has(i):
			count += 5
	return count + story_earned.size() * 2

func _premium_target() -> Vector3:
	if world_index != 0:
		var nearest := Vector3.ZERO
		var distance := INF
		for reward in world_rewards:
			if is_instance_valid(reward) and reward.visible and not reward.is_queued_for_deletion():
				var d := hero.global_position.distance_squared_to(reward.global_position)
				if d < distance:
					distance = d
					nearest = reward.global_position
		return nearest
	if not story_earned.has("friend"):
		return cat.global_position if is_instance_valid(cat) else Vector3(0,0,-7)
	if not story_earned.has("student") or not story_earned.has("scholar"):
		return Vector3(2.8,1,22)
	return Vector3.ZERO

func _premium_guidance() -> String:
	if world_index != 0:
		if world_rewards.is_empty():
			return "Bölge görevini tamamla"
		var distance := hero.global_position.distance_to(_premium_target())
		return "Parça: %d • %d m" % [world_rewards.size(), roundi(distance)]
	if not story_earned.has("friend"):
		return "Bıdık ile ilgilen"
	if not story_earned.has("student"):
		return "Okula git"
	if not story_earned.has("explorer"):
		return "Haritadan Orman'ı seç"
	if not story_earned.has("scholar"):
		return "Okul derslerini tamamla"
	for i in range(1,destinations.size()):
		if not world_completed.has(i) and _region_open(i):
			return "Keşfet: " + destinations[i]
	return "Tüm dünyalar keşfedildi"

const OUTFIT_NAMES = ["Klasik", "Orman Kaşifi", "Altın Yıldız", "Uzay Yolcusu", "Işık Muhafızı"]
const OUTFIT_XP = [0,100,200,350,500]
const OUTFIT_COLORS = [Color("#348bd1"),Color("#268b72"),Color("#e9b83f"),Color("#7769c9"),Color("#e8edf5")]
var wardrobe_dialog: AcceptDialog

func _outfit_unlocked(index: int) -> bool:
	return index >= 0 and index < OUTFIT_NAMES.size() and adventure_xp >= OUTFIT_XP[index]

func _open_premium_wardrobe() -> void:
	if is_instance_valid(wardrobe_dialog):
		return
	_close_adventure_journal()
	wardrobe_dialog = AcceptDialog.new()
	_apply_dialog_theme(wardrobe_dialog)
	wardrobe_dialog.title = "Alphan • Gardırop"
	wardrobe_dialog.ok_button_text = "Maceraya dön"
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation",10)
	wardrobe_dialog.add_child(content)
	_reward_card_label(content,"Koleksiyon • %d XP" % adventure_xp,26,Color("#ffd35a"))
	for i in range(OUTFIT_NAMES.size()):
		var line := HBoxContainer.new()
		content.add_child(line)
		var swatch := ColorRect.new()
		swatch.color = OUTFIT_COLORS[i]
		swatch.custom_minimum_size = Vector2(46,46)
		line.add_child(swatch)
		var item := Button.new()
		item.custom_minimum_size = Vector2(490,54)
		item.text = OUTFIT_NAMES[i] + (" • Giyiliyor" if premium_outfit == i else (" • Giy" if _outfit_unlocked(i) else " • %d XP gerekli" % OUTFIT_XP[i]))
		item.disabled = not _outfit_unlocked(i) or premium_outfit == i
		line.add_child(item)
		item.pressed.connect(_wardrobe_choose.bind(i))
	add_child(wardrobe_dialog)
	wardrobe_dialog.confirmed.connect(_close_premium_wardrobe)
	wardrobe_dialog.canceled.connect(_close_premium_wardrobe)
	wardrobe_dialog.popup_centered(Vector2i(650,460))

func _close_premium_wardrobe() -> void:
	if is_instance_valid(wardrobe_dialog):
		wardrobe_dialog.queue_free()
	wardrobe_dialog = null

func _wardrobe_choose(index: int) -> void:
	_select_premium_outfit(index)
	_close_premium_wardrobe()
	_open_premium_wardrobe()

func _select_premium_outfit(index: int) -> void:
	if not _outfit_unlocked(index):
		return
	premium_outfit = index
	_apply_premium_outfit()
	_save_progress()
	status.text = "Kıyafet seçildi: " + OUTFIT_NAMES[index]

func _apply_premium_outfit() -> void:
	if not is_instance_valid(hero):
		return
	if is_instance_valid(premium_accessory):
		premium_accessory.queue_free()
		premium_accessory = null
	if premium_outfit == 0:
		return
	premium_accessory = MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.38,0.42,0.19)
	premium_accessory.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = OUTFIT_COLORS[premium_outfit]
	premium_accessory.material_override = material
	hero.add_child(premium_accessory)
	premium_accessory.position = Vector3(0,0.05,0.29)
	for side in [-1.0,1.0]:
		var strap := MeshInstance3D.new()
		var strap_mesh := BoxMesh.new()
		strap_mesh.size = Vector3(0.065,0.43,0.055)
		strap.mesh = strap_mesh
		strap.material_override = material
		premium_accessory.add_child(strap)
		strap.position = Vector3(side*0.15,0,-0.18)

func _medal_catalog() -> Array[Dictionary]:
	return [
		{"name":"İlk Adım","value":world_completed.size(),"target":1},
		{"name":"Dünya Gezgini","value":world_completed.size(),"target":4},
		{"name":"Işık Muhafızı","value":world_completed.size(),"target":8},
		{"name":"Bıdık'ın Dostu","value":int(pet_bond),"target":50},
		{"name":"Bilgi Kahramanı","value":lesson_index,"target":lessons.size()},
		{"name":"Cevap Ustası","value":school_correct,"target":15},
		{"name":"Aile Kahramanı","value":family_visits,"target":5},
		{"name":"Usta Tasarımcı","value":_brick_reward_count(),"target":30}
	]

func _open_medal_center() -> void:
	_close_adventure_journal()
	world_dialog = AcceptDialog.new()
	_apply_dialog_theme(world_dialog)
	world_dialog.title = "Alphan • Başarı Merkezi"
	world_dialog.ok_button_text = "Kapat"
	var content := VBoxContainer.new()
	world_dialog.add_child(content)
	var catalog := _medal_catalog()
	var earned := 0
	for medal in catalog:
		if int(medal["value"]) >= int(medal["target"]):
			earned += 1
	_reward_card_label(content,"Madalyalar • %d/%d" % [earned,catalog.size()],28,Color("#ffd35a"))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(620,390)
	content.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	for medal in catalog:
		_adventure_goal(list,str(medal["name"]),int(medal["value"]),int(medal["target"]))
	for i in range(1,destinations.size()):
		_reward_card_label(list,("✓ " if world_completed.has(i) else "○ ") + destinations[i],22,Color("#ffd35a") if world_completed.has(i) else Color.WHITE)
	add_child(world_dialog)
	world_dialog.confirmed.connect(_close_adventure_journal)
	world_dialog.canceled.connect(_close_adventure_journal)
	world_dialog.popup_centered(Vector2i(690,500))

func _write_safe_progress(cfg: ConfigFile) -> void:
	const PRIMARY = "user://alphan_progress.cfg"
	const BACKUP = "user://alphan_progress.backup.cfg"
	const TEMP = "user://alphan_progress.tmp.cfg"
	if cfg.save(TEMP) != OK:
		push_warning("Progress temporary save failed")
		return
	var check := ConfigFile.new()
	if check.load(TEMP) != OK:
		push_warning("Progress verification failed")
		return
	var previous := ConfigFile.new()
	if previous.load(PRIMARY) == OK and previous.has_section_key("progress","lesson"):
		if previous.save(BACKUP) != OK:
			push_warning("Progress backup failed")
			return
	var result := DirAccess.rename_absolute(ProjectSettings.globalize_path(TEMP),ProjectSettings.globalize_path(PRIMARY))
	if result != OK:
		push_warning("Progress replacement failed; previous save retained")

var pet_care_cooldown: float = 0.0

func _family_daily_message(parent_name: String) -> String:
	var greeting := "Günaydın Alphan!" if world_clock < 12.0 else ("İyi akşamlar Alphan!" if world_clock >= 18.0 else "Hoş geldin Alphan!")
	if pet_hunger > 55.0:
		return greeting + "\nBıdık acıkmış. Ona mama vermek ister misin?"
	if lesson_index < lessons.size():
		return greeting + "\nBugün yeni bir şey öğrenelim. Okulda %d ders seni bekliyor." % (lessons.size() - lesson_index)
	if world_completed.size() < 8:
		return greeting + "\nDerslerini tamamladın! Haritadan yeni bir macera seçebilirsin."
	return greeting + "\nTüm maceraları tamamladın! Seninle gurur duyuyorum."


# Optional childhood memory quest; independent of existing world progression.
var memory_bird_found := false
var memory_bird: Node3D
var memory_wings: Array[Node3D] = []
var memory_phase := 0.0
var memory_visit_ready := true
var memory_flight_time := 0.0
var sky_treasures: Array[Node3D] = []
var sky_quest_done := false

func _setup_memory_bird() -> void:
	memory_bird = Node3D.new()
	add_child(memory_bird)
	_rounded(memory_bird, Vector3.ZERO, Vector3(0.65,0.65,1.0), Color("#655044"))
	_rounded(memory_bird, Vector3(0,0.23,-0.48), Vector3(0.34,0.38,0.38), Color("#e5d5ba"))
	_rounded(memory_bird, Vector3(0,0.18,-0.73), Vector3(0.17,0.15,0.28), Color("#d9a54b"))
	for side in [-1.0,1.0]:
		var wing := Node3D.new()
		memory_bird.add_child(wing)
		wing.position.x = side * 0.25
		_rounded(wing, Vector3(side*0.62,0,0.12), Vector3(1.4,0.13,0.72), Color("#57473e"))
		_rounded(wing, Vector3(side*1.12,0,0.22), Vector3(0.75,0.1,0.48), Color("#382f2a"))
		for feather in range(5):
			_rounded(wing, Vector3(side*(0.65+feather*0.14),-0.025,0.38+feather*0.035), Vector3(0.18,0.09,0.56-feather*0.045), Color("#302824"))
		memory_wings.append(wing)
	var signpost := Label3D.new()
	signpost.text = "Akbaba • Gizli hatıra"
	signpost.position = Vector3(0,0.9,0)
	signpost.font_size = 42
	signpost.pixel_size = 0.008
	signpost.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	memory_bird.add_child(signpost)
	memory_bird.hide()

func _update_memory_bird(delta: float) -> void:
	if not is_instance_valid(memory_bird):
		return
	memory_bird.visible = world_index == 0
	if not memory_bird.visible:
		return
	memory_phase = fposmod(memory_phase + delta * 0.55, TAU)
	memory_bird.position = Vector3(-12 + cos(memory_phase)*2.0, 2.2 + sin(memory_phase*2.0)*0.3, 12 + sin(memory_phase)*2.0)
	memory_bird.rotation.y = -memory_phase
	if memory_flight_time > 0.0:
		memory_bird.position = hero.position + Vector3(0,0.65,-0.2).rotated(Vector3.UP,hero.rotation.y)
		memory_bird.rotation.y = hero.rotation.y
	for i in range(memory_wings.size()):
		memory_wings[i].rotation.z = sin(memory_phase*18.0)*0.35 * (-1.0 if i == 0 else 1.0)
	var distance := Vector2(hero.position.x-memory_bird.position.x,hero.position.z-memory_bird.position.z).length()
	if distance > 5.0:
		memory_visit_ready = true
	if memory_flight_time <= 0.0 and distance < 2.8 and memory_visit_ready and not is_instance_valid(reward_dialog) and not is_instance_valid(school_quiz) and not is_instance_valid(school_feedback):
		memory_visit_ready = false
		var first_visit := not memory_bird_found
		if first_visit:
			memory_bird_found = true
			adventure_xp += 50
			_save_progress()
			_play_reward_sound()
		axis = Vector2.ZERO
		finger = -1
		reward_dialog = AcceptDialog.new()
		_apply_dialog_theme(reward_dialog)
		reward_dialog.title = "İlk Kelimem • Akbaba"
		reward_dialog.dialog_text = ("İlk Kelimem rozeti • +50 XP\n\n" if first_visit else "Gökyüzündeki dostun seni bekliyordu!\n\n") + "Babandan sana: Senin ilk kelimen akbabaydı oğlum. Şimdi kanatlarını aç ve hayallerinin peşinden git. Seni çok seviyorum."
		reward_dialog.ok_button_text = "Maceraya devam"
		reward_dialog.add_button("Akbabayla uç",true,"fly")
		reward_dialog.custom_action.connect(func(_action):
			_close_reward()
			memory_flight_time = 20.0
			status.text = "Uçuş: yön çubuğuyla ilerle, Zıpla ile iniş yap."
		)
		add_child(reward_dialog)
		reward_dialog.confirmed.connect(_close_reward)
		reward_dialog.canceled.connect(_close_reward)
		reward_dialog.popup_centered(Vector2i(720,340))


func _setup_sky_treasures() -> void:
	if sky_quest_done:
		return
	for at in [Vector3(-12,7,8),Vector3(-7,7,4),Vector3(0,7,0),Vector3(7,7,4),Vector3(12,7,8)]:
		var treasure := Node3D.new()
		add_child(treasure)
		treasure.position = at
		_rounded(treasure, Vector3.ZERO, Vector3(0.7,0.7,0.7), Color("#ffd35a"))
		var glow := Label3D.new()
		glow.text = "★"
		glow.font_size = 96
		glow.pixel_size = 0.012
		glow.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		glow.modulate = Color.GOLD
		treasure.add_child(glow)
		treasure.hide()
		sky_treasures.append(treasure)

func _update_sky_treasures(delta: float) -> void:
	for treasure in sky_treasures.duplicate():
		treasure.visible = world_index == 0 and memory_flight_time > 0.0
		if not treasure.visible:
			continue
		treasure.rotate_y(delta * 2.0)
		if hero.global_position.distance_to(treasure.global_position) < 1.7:
			sky_treasures.erase(treasure)
			treasure.queue_free()
			_play_reward_sound()
			status.text = "Gökyüzü yıldızları: %d/5" % (5-sky_treasures.size())
			if sky_treasures.is_empty() and not sky_quest_done:
				sky_quest_done = true
				adventure_xp += 100
				_save_progress()
				status.text = "Gökyüzü Kaşifi! +100 XP"


var village_root: Node3D
var village_built := 0
var village_materials := 0
var village_robot := false
var village_names := ["Alphan'ın Evi","Bıdık'ın Kulübesi","Akbaba Yuvası","Köy Bahçesi"]
var village_dialog: AcceptDialog

func _setup_village() -> void:
	village_root = Node3D.new()
	add_child(village_root)
	var marker := Label3D.new()
	marker.text = "Hayal Köyü • Konuş tuşu"
	marker.position = Vector3(18,2,-18)
	marker.font_size = 48
	marker.pixel_size = 0.012
	marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	village_root.add_child(marker)
	for i in range(village_built):
		_build_village_item(i)
	if village_robot:
		_build_village_robot()

func _build_village_item(i: int) -> void:
	var at := Vector3(15 + (i%2)*7,0,-23 + floori(i/2.0)*7)
	match i:
		0:
			_rounded(village_root,at+Vector3(0,1.2,0),Vector3(3.5,2.4,3.5),Color("#f0d1a0"))
			_rounded(village_root,at+Vector3(0,2.65,0),Vector3(3.9,0.65,3.9),Color("#a44b38"))
			_rounded(village_root,at+Vector3(0,0.8,1.78),Vector3(0.8,1.6,0.12),Color("#754c32"))
		1:
			_rounded(village_root,at+Vector3(0,0.45,0),Vector3(1.4,0.9,1.4),Color("#c58e57"))
			_rounded(village_root,at+Vector3(0,1,0),Vector3(1.6,0.3,1.6),Color("#537c92"))
		2:
			_rounded(village_root,at+Vector3(0,1.5,0),Vector3(0.35,3,0.35),Color("#795338"))
			_rounded(village_root,at+Vector3(0,3,0),Vector3(1.6,0.35,1.6),Color("#b18a55"))
		3:
			for j in range(6):
				_rounded(village_root,at+Vector3((j%3)-1,0.25,floori(j/3.0)),Vector3(0.6,0.5,0.6),Color("#59a647"))
	var label := Label3D.new()
	label.text = village_names[i]
	label.position = at+Vector3(0,3.7,0)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size = 32
	label.pixel_size = 0.009
	village_root.add_child(label)

func _open_village() -> void:
	if is_instance_valid(village_dialog):
		return
	axis = Vector2.ZERO
	village_dialog = AcceptDialog.new()
	_apply_dialog_theme(village_dialog)
	village_dialog.title = "Alphan'ın Hayal Köyü"
	village_dialog.dialog_text = "Yapılar: %d/4 • Malzeme: %d" % [village_built,village_materials]
	village_dialog.add_button("Malzeme üret",true,"materials")
	village_dialog.add_button("Kodlama atölyesi",true,"coding")
	village_dialog.add_button("Zihin Akademisi",true,"mind")
	village_dialog.add_button("Gelişim raporu",true,"learning_report")
	village_dialog.add_button("Hafıza oyunu",true,"memory_game")
	if not village_robot:
		village_dialog.add_button("Robot kur (10)",true,"robot")
	if village_built < 4:
		village_dialog.dialog_text += "\nSıradaki yapı: " + village_names[village_built] + "\nGerekli deneyim: %d XP (harcanmaz)" % (village_built*50)
		village_dialog.add_button("İnşa et",true,"build")
	village_dialog.custom_action.connect(func(action):
		if action == "memory_game":
			_close_village()
			_open_memory_game()
			return
		if action == "learning_report":
			_close_village()
			_open_learning_report()
			return
		if action == "mind":
			_close_village()
			_open_mind_academy()
			return
		if action == "coding":
			_close_village()
			_open_robot_coding()
			return
		if action == "materials":
			village_materials += 3 if village_robot else 1
			_save_progress()
			status.text = "Malzeme üretildi!"
		elif action == "robot":
			if not village_robot and village_materials >= 10:
				village_materials -= 10
				village_robot = true
				_build_village_robot()
				_save_progress()
				status.text = "Robot hazır! Üretim artık üç kat hızlı."
			else:
				status.text = "Robot için 10 malzeme gerekli."
		elif village_built < 4 and adventure_xp >= village_built*50:
			_build_village_item(village_built)
			village_built += 1
			_save_progress()
			_play_reward_sound()
			status.text = "Yeni yapı tamamlandı!"
		else:
			status.text = "Daha fazla macera ile deneyim kazan."
		_close_village()
	)
	village_dialog.confirmed.connect(_close_village)
	village_dialog.canceled.connect(_close_village)
	add_child(village_dialog)
	village_dialog.popup_centered(Vector2i(720,340))

func _close_village() -> void:
	if is_instance_valid(village_dialog):
		village_dialog.queue_free()
	village_dialog = null


func _build_village_robot() -> void:
	var at := Vector3(18,0,-20)
	_rounded(village_root,at+Vector3(0,0.8,0),Vector3(0.8,0.9,0.6),Color("#548bb4"))
	_rounded(village_root,at+Vector3(0,1.55,0),Vector3(0.75,0.55,0.65),Color("#b8d6e5"))
	for side in [-1.0,1.0]:
		_rounded(village_root,at+Vector3(side*0.55,0.8,0),Vector3(0.22,0.75,0.22),Color("#8297a8"))
		_rounded(village_root,at+Vector3(side*0.23,0.25,0),Vector3(0.28,0.5,0.35),Color("#344b60"))
		_rounded(village_root,at+Vector3(side*0.17,1.6,0.34),Vector3(0.12,0.12,0.08),Color("#36e5ff"))


func _adaptive_review_index() -> int:
	var best_score := -1.0
	var candidates: Array[int] = []
	for i in range(lessons.size()):
		var record: Dictionary = subject_progress.get(str(lessons[i][0]),{})
		var attempts := int(record.get("attempts",0))
		var correct := int(record.get("correct",0))
		var score := 1.0 - float(correct+1)/float(attempts+2)
		if score > best_score + 0.0001:
			best_score = score
			candidates.clear()
		if absf(score-best_score) < 0.0001:
			candidates.append(i)
	return candidates[school_review % candidates.size()] if not candidates.is_empty() else 0


var social_people: Array[Node3D] = []
var social_met: Array[int] = []
var social_names := ["Öğretmen","Efe","Zeynep","Deniz"]
var social_root: Node3D
var social_ball: Node3D
var social_bike: Node3D
var social_park: Node3D
var social_dialog: AcceptDialog

func _setup_social_neighborhood() -> void:
	var positions := [Vector3(5,0,19),Vector3(-6,0,16),Vector3(-18,0,5),Vector3(-18,0,-5)]
	for i in range(positions.size()):
		social_people.append(_npc(social_names[i],positions[i],Color.from_hsv(float(i)*0.21,0.55,0.85)))
	social_root = Node3D.new()
	add_child(social_root)
	social_ball = Node3D.new()
	social_root.add_child(social_ball)
	social_ball.position = Vector3(-18,0.4,8)
	_rounded(social_ball,Vector3.ZERO,Vector3(0.65,0.65,0.65),Color("#f4f4f4"))
	social_bike = Node3D.new()
	social_root.add_child(social_bike)
	social_bike.position = Vector3(-20,0,-8)
	for x in [-0.65,0.65]:
		_rounded(social_bike,Vector3(x,0.42,0),Vector3(0.8,0.8,0.15),Color("#25333b"))
	_rounded(social_bike,Vector3(0,0.65,0),Vector3(1.2,0.16,0.15),Color("#e35b46"))
	_rounded(social_bike,Vector3(0.5,1.0,0),Vector3(0.12,0.7,0.12),Color("#e35b46"))
	_rounded(social_bike,Vector3(-0.25,1.0,0),Vector3(0.45,0.12,0.3),Color("#25333b"))
	social_park = Node3D.new()
	social_root.add_child(social_park)
	social_park.position = Vector3(-23,0,-15)
	for x in [-1.5,1.5]:
		_rounded(social_park,Vector3(x,1.5,0),Vector3(0.2,3,0.2),Color("#48a6ba"))
	_rounded(social_park,Vector3(0,3,0),Vector3(3.2,0.2,0.2),Color("#48a6ba"))
	for x in [-0.45,0.45]:
		_rounded(social_park,Vector3(x,1.8,0),Vector3(0.06,2.2,0.06),Color("#b6b6b6"))
	_rounded(social_park,Vector3(0,0.7,0),Vector3(1.1,0.15,0.55),Color("#f5bc43"))

func _update_social_neighborhood(_delta: float) -> void:
	if not is_instance_valid(social_root):
		return
	social_root.visible = world_index == 0
	for person in social_people:
		person.visible = world_index == 0
	social_ball.visible = adventure_xp >= 100 and social_met.size() >= 1
	social_bike.visible = adventure_xp >= 200 and social_met.size() >= 2
	social_park.visible = adventure_xp >= 300 and social_met.size() >= 3

func _talk_social_neighbor() -> bool:
	if is_instance_valid(social_dialog):
		return true
	for i in range(social_people.size()):
		if hero.position.distance_to(social_people[i].position) > 2.8:
			continue
		if not social_met.has(i):
			social_met.append(i)
			adventure_xp += 20
			_save_progress()
			_play_reward_sound()
		axis = Vector2.ZERO
		social_dialog = AcceptDialog.new()
		_apply_dialog_theme(social_dialog)
		social_dialog.title = social_names[i]
		social_dialog.dialog_text = ["Merhaba Alphan! Okulda birlikte yeni şeyler öğrenelim.","Selam! Futbol oynamayı sever misin?","Merhaba! Birlikte bisiklet parkuru keşfedelim.","Haydi mahallemizi güzelleştirelim!"][i] + "\n\nTanışılan kişi: %d/4\nTop: 100 XP + 1 tanışma\nBisiklet: 200 XP + 2 tanışma\nPark: 300 XP + 3 tanışma" % social_met.size()
		add_child(social_dialog)
		if i == 0:
			social_dialog.add_button("Ders çalış",true,"lesson")
			social_dialog.add_button("Okul yolculuğum",true,"academic")
			social_dialog.custom_action.connect(func(action):
				_close_social_dialog()
				if action == "lesson":
					_open_lesson.call_deferred()
				else:
					_open_academic_path.call_deferred()
			)
		social_dialog.confirmed.connect(_close_social_dialog)
		social_dialog.canceled.connect(_close_social_dialog)
		social_dialog.popup_centered(Vector2i(720,340))
		return true
	return false

func _close_social_dialog() -> void:
	if is_instance_valid(social_dialog):
		social_dialog.queue_free()
	social_dialog = null


func _open_academic_path() -> void:
	if is_instance_valid(academic_dialog):
		return
	academic_dialog = AcceptDialog.new()
	_apply_dialog_theme(academic_dialog)
	academic_dialog.title = "Okul yolculuğum"
	var stage := "İlkokul" if academic_grade == 4 else ("Ortaokul" if academic_grade <= 8 else "Lise")
	academic_dialog.dialog_text = "%s • %d. sınıf\n\nOyun seviyen: %d\nMevcut eğitim bankası: 4. sınıf\nDiğer sınıfların içerikleri henüz hazırlanıyor.\nSınıfını gerçek okul yılına göre ailenle seç." % [stage,academic_grade,1+int(adventure_xp/100.0)]
	if academic_grade > 4:
		academic_dialog.add_button("Önceki sınıf",true,"previous")
	if academic_grade < 12:
		academic_dialog.add_button("Sonraki sınıf",true,"next")
	academic_dialog.custom_action.connect(func(action):
		academic_grade = clampi(academic_grade + (1 if action == "next" else -1),4,12)
		_save_progress()
		_close_academic_path()
		_open_academic_path.call_deferred()
	)
	academic_dialog.confirmed.connect(_close_academic_path)
	academic_dialog.canceled.connect(_close_academic_path)
	add_child(academic_dialog)
	academic_dialog.popup_centered(Vector2i(720,380))

func _close_academic_path() -> void:
	if is_instance_valid(academic_dialog):
		academic_dialog.queue_free()
	academic_dialog = null


var coding_stage := 0
var coding_dialog: AcceptDialog
var coding_commands: Array[Vector2i] = []
var coding_label: Label
var coding_targets := [Vector2i(2,0),Vector2i(2,2),Vector2i(3,1)]

func _open_robot_coding() -> void:
	if is_instance_valid(coding_dialog):
		return
	coding_commands.clear()
	coding_dialog = AcceptDialog.new()
	_apply_dialog_theme(coding_dialog)
	coding_dialog.title = "Robotik kodlama • Görev %d/3" % mini(coding_stage+1,3)
	coding_dialog.ok_button_text = "Kapat"
	var panel := VBoxContainer.new()
	coding_dialog.add_child(panel)
	coding_label = Label.new()
	coding_label.add_theme_font_size_override("font_size",22)
	panel.add_child(coding_label)
	var controls := HBoxContainer.new()
	panel.add_child(controls)
	var names := ["Sağ","Sol","İleri","Geri"]
	var steps := [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]
	for i in range(4):
		var b := Button.new()
		b.text = names[i]
		b.custom_minimum_size = Vector2(100,55)
		controls.add_child(b)
		var step: Vector2i = steps[i]
		b.pressed.connect(func():
			if coding_commands.size() < 12:
				coding_commands.append(step)
				_refresh_coding_board(false)
		)
	coding_dialog.add_button("Temizle",true,"clear")
	coding_dialog.add_button("Çalıştır",true,"run")
	coding_dialog.custom_action.connect(func(action):
		if action == "clear":
			coding_commands.clear()
			_refresh_coding_board(false)
		else:
			_refresh_coding_board(true)
	)
	coding_dialog.confirmed.connect(_close_robot_coding)
	coding_dialog.canceled.connect(_close_robot_coding)
	add_child(coding_dialog)
	_refresh_coding_board(false)
	coding_dialog.popup_centered(Vector2i(720,420))

func _refresh_coding_board(run: bool) -> void:
	var target: Vector2i = coding_targets[mini(coding_stage,2)]
	var pos := Vector2i.ZERO
	var valid := true
	var sequence := ""
	for step in coding_commands:
		sequence += ("→" if step.x == 1 else ("←" if step.x == -1 else ("↑" if step.y == 1 else "↓"))) + " "
		pos += step
		if pos.x < 0 or pos.x > 3 or pos.y < 0 or pos.y > 3:
			valid = false
	var board := "Robotu R noktasından H hedefine götür.\n"
	for y in range(3,-1,-1):
		for x in range(4):
			var cell := Vector2i(x,y)
			board += ("R" if cell == (pos if run else Vector2i.ZERO) else ("H" if cell == target else "·")) + "     "
		board += "\n"
	board += "Komutlar: " + sequence
	if run:
		if valid and pos == target:
			board += "\nHarika! Algoritman çalıştı."
			if coding_stage < 3:
				coding_stage += 1
				adventure_xp += 30
				village_materials += 3
				_save_progress()
				coding_commands.clear()
				board += " +30 XP, +3 malzeme. Yeni görev için yeniden aç."
				coding_dialog.get_ok_button().text = "Sonraki görev"
				for child in coding_dialog.get_children():
					if child is VBoxContainer:
						for control in child.get_children():
							if control is HBoxContainer:
								for button in control.get_children():
									button.disabled = true
		else:
			board += "\nYolu kontrol et ve tekrar dene!"
	coding_label.text = board

func _close_robot_coding() -> void:
	if is_instance_valid(coding_dialog):
		coding_dialog.queue_free()
	coding_dialog = null


var mind_profile: Dictionary = {}
var mind_dialog: AcceptDialog
var mind_tasks := [
	["Mantık","2, 4, 6, ?","8","9","Her adımda 2 ekleniyor."],
	["Uzamsal","Kuzeye bakarken sağa dönersen hangi yöne bakarsın?","Doğu","Batı","Kuzeyin sağı doğudur."],
	["Sözel","Elma, armut, kalem: hangisi farklı?","Kalem","Armut","Kalem meyve değildir."],
	["Sayısal","3 kutuda dörder taş var. Toplam kaç taş?","12","7","3 × 4 = 12."],
	["Strateji","10 malzemen var. Köprü 6, ev 8 istiyor. Önce köprü yaparsan kaç kalır?","4","2","10 - 6 = 4."],
	["Mantık","3, 6, 12, 24, ?","48","36","Her sayı öncekinin iki katı."],
	["Uzamsal","Doğuya iki, batıya bir adım atarsan başlangıca göre neredesin?","Bir adım doğuda","Bir adım batıda","2 - 1 = 1."],
	["Sözel","Kuş için yuva, arı için nedir?","Kovan","Ahır","Arılar kovanda yaşayabilir."],
	["Sayısal","4 paket 6 taş içeriyor. Yarısını kullanırsan kaç kalır?","12","18","4 × 6 ÷ 2 = 12."],
	["Strateji","İki yol var: 8+3 adım veya 5+4 adım. Hangisi kısa?","5+4","8+3","9 adım, 11 adımdan kısa."]
]

func _open_mind_academy() -> void:
	if is_instance_valid(mind_dialog):
		return
	var chosen := 0
	var least := 2147483647
	for i in range(5):
		var rec: Dictionary = mind_profile.get(mind_tasks[i][0],{})
		var count := int(rec.get("attempts",0))
		if count < least:
			least = count
			chosen = i
	var record: Dictionary = mind_profile.get(mind_tasks[chosen][0],{})
	if int(record.get("streak",0)) >= 2:
		chosen += 5
	var task: Array = mind_tasks[chosen]
	mind_dialog = AcceptDialog.new()
	_apply_dialog_theme(mind_dialog)
	mind_dialog.title = "Zihin Akademisi • " + str(task[0])
	mind_dialog.dialog_text = str(task[1]) + "\n\nSüre sınırı yok. Düşün ve dene!"
	mind_dialog.ok_button_text = "Kapat"
	var first := randi()%2 == 0
	mind_dialog.add_button(str(task[2] if first else task[3]),true,"a")
	mind_dialog.add_button(str(task[3] if first else task[2]),true,"b")
	mind_dialog.custom_action.connect(func(action):
		var correct: bool = (action == "a") == first
		var key := str(task[0])
		var rec: Dictionary = mind_profile.get(key,{})
		rec["attempts"] = int(rec.get("attempts",0))+1
		rec["correct"] = int(rec.get("correct",0))+(1 if correct else 0)
		rec["streak"] = int(rec.get("streak",0))+1 if correct else 0
		mind_profile[key] = rec
		_save_progress()
		_close_mind_academy()
		mind_dialog = AcceptDialog.new()
		_apply_dialog_theme(mind_dialog)
		mind_dialog.title = "Güzel çalışma!" if correct else "Birlikte öğrenelim"
		mind_dialog.dialog_text = str(task[4]) + "\n\nBu bir beceri alıştırmasıdır, IQ testi değildir."
		mind_dialog.confirmed.connect(_close_mind_academy)
		mind_dialog.canceled.connect(_close_mind_academy)
		add_child(mind_dialog)
		mind_dialog.popup_centered(Vector2i(620,280))
	)
	mind_dialog.confirmed.connect(_close_mind_academy)
	mind_dialog.canceled.connect(_close_mind_academy)
	add_child(mind_dialog)
	mind_dialog.popup_centered(Vector2i(720,340))

func _close_mind_academy() -> void:
	if is_instance_valid(mind_dialog):
		mind_dialog.queue_free()
	mind_dialog = null


func _open_learning_report() -> void:
	var report := AcceptDialog.new()
	_apply_dialog_theme(report)
	report.title = "Kişisel gelişim raporu"
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(600,300)
	report.add_child(scroll)
	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(rows)
	var heading := Label.new()
	heading.text = "Okul: %d. sınıf • Robotik: %d/3 görev" % [academic_grade,coding_stage]
	rows.add_child(heading)
	for group in ["Dersler","Zihin alıştırmaları"]:
		var label := Label.new()
		label.text = group
		rows.add_child(label)
		var data: Dictionary = subject_progress if group == "Dersler" else mind_profile
		if data.is_empty():
			var empty := Label.new()
			empty.text = "Henüz etkinlik kaydı yok."
			rows.add_child(empty)
		for key in data.keys():
			var rec: Dictionary = data[key]
			var attempts := int(rec.get("attempts",0))
			var correct := int(rec.get("correct",0))
			var item := Label.new()
			item.text = "%s: %d doğru / %d deneme" % [str(key),correct,attempts]
			rows.add_child(item)
			if attempts >= 3:
				var bar := ProgressBar.new()
				bar.max_value = 100
				bar.value = 100.0*float(correct)/float(attempts)
				rows.add_child(bar)
	var note := Label.new()
	note.text = "Yalnızca oyun içi etkinlik kayıtlarıdır. IQ ölçümü değildir."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rows.add_child(note)
	report.confirmed.connect(func(): report.queue_free())
	report.canceled.connect(func(): report.queue_free())
	add_child(report)
	report.popup_centered(Vector2i(720,440))


var memory_game_dialog: AcceptDialog
var memory_game_sequence: Array[int] = []
var memory_game_input: Array[int] = []
var memory_game_label: Label
var memory_game_buttons: Array[Button] = []
var memory_game_colors := ["Kırmızı","Mavi","Yeşil","Sarı"]

func _open_memory_game() -> void:
	if is_instance_valid(memory_game_dialog):
		return
	memory_game_sequence.clear()
	memory_game_input.clear()
	memory_game_buttons.clear()
	var rec: Dictionary = mind_profile.get("Hafıza",{})
	var length := clampi(3 + floori(int(rec.get("streak",0))/2.0),3,7)
	for i in range(length):
		memory_game_sequence.append(randi_range(0,3))
	memory_game_dialog = AcceptDialog.new()
	_apply_dialog_theme(memory_game_dialog)
	memory_game_dialog.title = "Renk hafızası"
	var panel := VBoxContainer.new()
	memory_game_dialog.add_child(panel)
	memory_game_label = Label.new()
	var sequence := ""
	for color_index in memory_game_sequence:
		sequence += memory_game_colors[color_index] + "  "
	memory_game_label.text = "Sırayı hatırla:\n" + sequence
	panel.add_child(memory_game_label)
	var ready_button := Button.new()
	ready_button.text = "Hazırım"
	panel.add_child(ready_button)
	var controls := HBoxContainer.new()
	panel.add_child(controls)
	for i in range(4):
		var b := Button.new()
		b.text = memory_game_colors[i]
		b.custom_minimum_size = Vector2(110,55)
		b.disabled = true
		controls.add_child(b)
		memory_game_buttons.append(b)
		var choice := i
		b.pressed.connect(func(): _memory_game_choose(choice))
	ready_button.pressed.connect(func():
		ready_button.disabled = true
		memory_game_label.text = "Hatırladığın sırayla renkleri seç."
		for b in memory_game_buttons:
			b.disabled = false
	)
	memory_game_dialog.confirmed.connect(_close_memory_game)
	memory_game_dialog.canceled.connect(_close_memory_game)
	add_child(memory_game_dialog)
	memory_game_dialog.popup_centered(Vector2i(720,340))

func _memory_game_choose(choice: int) -> void:
	if memory_game_input.size() >= memory_game_sequence.size():
		return
	memory_game_input.append(choice)
	memory_game_label.text = "Seçilen: %d/%d" % [memory_game_input.size(),memory_game_sequence.size()]
	if memory_game_input.size() != memory_game_sequence.size():
		return
	var correct := memory_game_input == memory_game_sequence
	var rec: Dictionary = mind_profile.get("Hafıza",{})
	rec["attempts"] = int(rec.get("attempts",0))+1
	rec["correct"] = int(rec.get("correct",0))+(1 if correct else 0)
	rec["streak"] = int(rec.get("streak",0))+1 if correct else 0
	mind_profile["Hafıza"] = rec
	_save_progress()
	memory_game_label.text = "Harika, sırayı hatırladın!" if correct else "Güzel deneme! Yeni bir sırayla tekrar oynayabilirsin."
	for b in memory_game_buttons:
		b.disabled = true

func _close_memory_game() -> void:
	if is_instance_valid(memory_game_dialog):
		memory_game_dialog.queue_free()
	memory_game_dialog = null


func _gameplay_blocked() -> bool:
	if park_ride_active:
		return true
	if is_instance_valid(park_activity):
		return true
	if menu_open:
		return true
	for child in get_children():
		if child is Window and child.visible and not child.is_queued_for_deletion():
			return true
	return false

func _set_sprint(enabled: bool) -> void:
	sprint = enabled
	if is_instance_valid(run_control):
		run_control.set_pressed_no_signal(enabled)
		run_control.text = "Yürü" if enabled else "Koş"

func _reset_gameplay_input() -> void:
	if sprint:
		_set_sprint(false)
	axis = Vector2.ZERO
	finger = -1
	camera_finger = -1
	if is_instance_valid(hero):
		hero.velocity.x = 0.0
		hero.velocity.z = 0.0
	if is_instance_valid(stick_knob):
		stick_knob.position = Vector2(48,48)


func _open_city_atlas() -> void:
	if _gameplay_blocked():
		return
	var dialog := AcceptDialog.new()
	_apply_dialog_theme(dialog)
	dialog.title = "Alphan • Şehir haritası"
	dialog.ok_button_text = "Maceraya dön"
	var layout := VBoxContainer.new()
	dialog.add_child(layout)
	var atlas := Control.new()
	atlas.custom_minimum_size = Vector2(680,420)
	atlas.clip_contents = true
	layout.add_child(atlas)
	var zoom := HSlider.new()
	zoom.min_value = 0.8
	zoom.max_value = 2.0
	zoom.step = 0.1
	zoom.value = 1.0
	layout.add_child(zoom)
	var legend := Label.new()
	legend.text = "Beyaz: Alphan   •   Altın: Görev yönü   •   Kaydırıcı: Yakınlaştır"
	layout.add_child(legend)
	atlas.draw.connect(func():
		var center := atlas.size * 0.5
		var scale_factor := 5.0 * zoom.value
		atlas.draw_rect(Rect2(Vector2.ZERO,atlas.size),Color("#243e39"))
		if world_index == 0:
			atlas.draw_rect(Rect2(center+Vector2(-35,-30)*scale_factor,Vector2(70,60)*scale_factor),Color("#65856a"))
			atlas.draw_rect(Rect2(center+Vector2(-3,-30)*scale_factor,Vector2(6,60)*scale_factor),Color("#9b9d99"))
			atlas.draw_rect(Rect2(center+Vector2(-30,-2)*scale_factor,Vector2(60,4)*scale_factor),Color("#9b9d99"))
			atlas.draw_rect(Rect2(center+Vector2(-38,37.5)*scale_factor,Vector2(76,7)*scale_factor),Color("#438eaa"))
			var places := [Vector3(0,0,-5),Vector3(0,0,20),Vector3(12,0,9),Vector3(-23,0,-15),Vector3(18,0,-18)]
			var names := ["Ev","Okul","Keşif parkı","Mahalle parkı","Köy"]
			for i in range(places.size()):
				var p: Vector3 = places[i]
				var marker := center + Vector2(p.x,p.z)*scale_factor
				atlas.draw_circle(marker,8,Color("#e8c38c"))
				atlas.draw_string(ThemeDB.fallback_font,marker+Vector2(12,-8),names[i],HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color.WHITE)
		if is_instance_valid(hero):
			var point := center+Vector2(hero.position.x,hero.position.z)*scale_factor
			var target := _premium_target()
			var destination := center+Vector2(target.x,target.z)*scale_factor
			atlas.draw_line(point,destination,Color("#ffd35a"),3,true)
			atlas.draw_circle(destination,7,Color("#ffd35a"))
			atlas.draw_circle(point,7,Color.WHITE)
	)
	zoom.value_changed.connect(func(_value): atlas.queue_redraw())
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	add_child(dialog)
	dialog.popup_centered(Vector2i(740,540))

func _build_signature_park() -> void:
	# Decorative equipment stays outside the existing central play route.
	var red := Color("#c95c48")
	var blue := Color("#387d9d")
	var wood := Color("#b58a58")
	for x in [8.0,10.0]:
		for z in [14.0,16.0]:
			_room_prop(Vector3(x,1.35,z),Vector3(0.13,2.7,0.13),blue)
	_room_prop(Vector3(9,2.65,15),Vector3(2.2,0.15,2.2),wood)
	var slide := _room_prop(Vector3(9,1.3,17.5),Vector3(0.85,0.12,3.2),red)
	slide.rotation.x = -0.65
	for x in [8.0,10.0]:
		_room_prop(Vector3(x,2.95,15),Vector3(0.12,0.6,0.12),blue)
	for i in range(6):
		_room_prop(Vector3(9,0.35+float(i)*0.4,13.85),Vector3(1.1,0.10,0.20),wood)
	for x in [14.0,17.0]:
		for z in [14.0,16.0]:
			var leg := _room_prop(Vector3(x,1.35,z),Vector3(0.14,2.9,0.14),blue)
			leg.rotation.x = 0.23 if z==14.0 else -0.23
	_room_prop(Vector3(15.5,2.7,15),Vector3(3.3,0.15,0.15),blue)
	for x in [14.7,16.3]:
		for dx in [-0.30,0.30]:
			_room_prop(Vector3(x+dx,1.65,15),Vector3(0.035,1.95,0.035),Color("#606b73"))
		_room_prop(Vector3(x,0.65,15),Vector3(0.75,0.12,0.40),wood)
	for x in [8.0,16.0]:
		for i in range(4):
			_room_prop(Vector3(x,0.85+float(i)*0.12,12.35),Vector3(1.9,0.09,0.10),wood)
	for i in range(12):
		var x := 7.0+float(i)*0.85
		_room_prop(Vector3(x,0.22,18),Vector3(0.72,0.4,0.32),Color("#a49c85"))

var park_activity: AcceptDialog
var park_score: int = 0
var park_round: int = 0
var park_target: int = 0
var park_prompt: Label
var park_buttons: Array[Button] = []

func _open_park_activity() -> void:
	if is_instance_valid(park_activity):
		return
	_reset_gameplay_input()
	park_score = 0
	park_round = 0
	park_activity = AcceptDialog.new()
	_apply_dialog_theme(park_activity)
	park_activity.title = "Keşif Parkı • Renkli top oyunu"
	park_activity.ok_button_text = "Parka dön"
	var panel := VBoxContainer.new()
	panel.add_theme_constant_override("separation",16)
	park_activity.add_child(panel)
	park_prompt = Label.new()
	park_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	park_prompt.add_theme_font_size_override("font_size",26)
	panel.add_child(park_prompt)
	var choices := HBoxContainer.new()
	choices.add_theme_constant_override("separation",12)
	panel.add_child(choices)
	park_buttons.clear()
	var names := ["Kırmızı","Mavi","Yeşil"]
	var colors := [Color("#a83f42"),Color("#245d9e"),Color("#337344")]
	for i in range(3):
		var choice := Button.new()
		choice.text = names[i]
		choice.custom_minimum_size = Vector2(170,90)
		_apply_premium_button(choice,colors[i])
		choices.add_child(choice)
		choice.pressed.connect(_park_choose.bind(i))
		park_buttons.append(choice)
	add_child(park_activity)
	park_activity.confirmed.connect(_close_park_activity)
	park_activity.canceled.connect(_close_park_activity)
	_park_next()
	park_activity.popup_centered(Vector2i(620,310))

func _park_next() -> void:
	park_target = randi_range(0,2)
	park_prompt.text = "%d/5 • %s topu seç!  |  Puan: %d" % [park_round+1,["Kırmızı","Mavi","Yeşil"][park_target],park_score]

func _park_choose(choice: int) -> void:
	if park_round >= 5:
		return
	if choice == park_target:
		park_score += 1
		_play_reward_sound()
	park_round += 1
	if park_round < 5:
		_park_next()
		return
	park_prompt.text = "Oyun tamamlandı! %d/5 doğru" % park_score
	for choice_button in park_buttons:
		choice_button.disabled = true

func _close_park_activity() -> void:
	if is_instance_valid(park_activity):
		park_activity.queue_free()
	park_activity = null
	park_buttons.clear()
	_reset_gameplay_input()

var park_ball: RigidBody3D
var park_goal_cooldown: float = 0.0

func _setup_park_ball() -> void:
	park_ball = RigidBody3D.new()
	park_ball.mass = 0.45
	park_ball.linear_damp = 0.65
	park_ball.angular_damp = 0.8
	var physics_material := PhysicsMaterial.new()
	physics_material.bounce = 0.55
	physics_material.friction = 0.65
	park_ball.physics_material_override = physics_material
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 0.30
	shape.shape = sphere
	park_ball.add_child(shape)
	var visual := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.30
	mesh.height = 0.60
	visual.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#f4a93e")
	visual.material_override = material
	park_ball.add_child(visual)
	add_child(park_ball)
	park_ball.position = Vector3(12,0.65,11)
	for x in [10.5,13.5]:
		_room_prop(Vector3(x,1.0,5.5),Vector3(0.12,2.0,0.12),Color.WHITE)
	_room_prop(Vector3(12,2.0,5.5),Vector3(3.1,0.12,0.12),Color.WHITE)
	var goal := Area3D.new()
	goal.collision_mask = park_ball.collision_layer
	var trigger := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2.8,1.8,0.5)
	trigger.shape = box
	goal.add_child(trigger)
	add_child(goal)
	goal.position = Vector3(12,0.9,5.5)
	goal.body_entered.connect(_park_goal_entered)

func _park_goal_entered(body: Node3D) -> void:
	if body != park_ball or world_index != 0 or park_goal_cooldown > 0:
		return
	park_goal_cooldown = 3.0
	status.text = "GOL! Harika vuruş Alphan!"
	_play_reward_sound()

func _update_park_ball(delta: float) -> void:
	if not is_instance_valid(park_ball):
		return
	park_goal_cooldown = maxf(0.0,park_goal_cooldown-delta)
	if park_ball.position.y < -2.0 or park_ball.position.distance_to(Vector3(12,0,9)) > 12.0:
		park_ball.position = Vector3(12,0.65,11)
		park_ball.linear_velocity = Vector3.ZERO
		park_ball.angular_velocity = Vector3.ZERO

var park_ride_active: bool = false

func _setup_park_rides() -> void:
	for item in [[Vector3(9,3.5,15),"Kaydırak"],[Vector3(15.5,3.5,15),"Salıncak"]]:
		var sign := Label3D.new()
		sign.text = str(item[1])
		sign.font_size = 36
		sign.pixel_size = 0.009
		sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		add_child(sign)
		sign.position = item[0]

func _park_ride_interact() -> bool:
	if park_ride_active:
		return true
	var slide := hero.position.distance_to(Vector3(9,0,15)) < 2.4
	var swing := hero.position.distance_to(Vector3(15.5,0,15)) < 2.4
	if not slide and not swing:
		return false
	park_ride_active = true
	_reset_gameplay_input()
	hero.velocity = Vector3.ZERO
	var ride := create_tween()
	ride.set_trans(Tween.TRANS_SINE)
	if slide:
		status.text = "Kaydırak zamanı!"
		ride.tween_property(hero,"position",Vector3(9,2.8,15),0.65)
		ride.tween_property(hero,"position",Vector3(9,0.35,19),1.1)
	else:
		status.text = "Salıncak zamanı!"
		ride.tween_property(hero,"position",Vector3(14.7,0.85,15),0.4)
		for i in range(3):
			ride.tween_property(hero,"position",Vector3(14.7,1.45,16.1),0.55)
			ride.tween_property(hero,"position",Vector3(14.7,1.45,13.9),0.55)
		ride.tween_property(hero,"position",Vector3(14.7,0.2,12.8),0.5)
	ride.finished.connect(func():
		park_ride_active = false
		status.text = "Parkta eğlence tamamlandı!"
		_play_reward_sound()
	)
	return true
