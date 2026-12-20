"""Add timing markers only; run against a pinned disposable source checkout."""
from pathlib import Path
import hashlib

p = Path("main.gd")
s = p.read_text()
assert hashlib.sha256(p.read_bytes()).hexdigest() == "6dc83042baaf92db443f51ed8596b7ee7db0016c979d551fe9b25c710fe96135", "unexpected source; no patch applied"

def one(before, after):
    global s
    assert s.count(before) == 1, repr(before)
    s = s.replace(before, after, 1)

one('func _ready():\n\t_load_audio_settings()\n\t_show_menu()',
    '''var _lab_entry_pending := false

func _lab_mark(phase: String) -> void:
	print("ADVENTURE_BOOT_PHASE ", phase, " us=", Time.get_ticks_usec())

func _ready():
	_lab_mark("ready_begin")
	_load_audio_settings()
	_lab_mark("audio_loaded")
	_show_menu()
	_lab_mark("menu_built")''')
one('\t\tvar start_ms := Time.get_ticks_msec()\n\t\tworld_loading = true',
    '\t\tvar start_ms := Time.get_ticks_msec()\n\t\t_lab_mark("entry_click")\n\t\t_lab_entry_pending = true\n\t\tworld_loading = true')
one('\t\tawait _build_world()\n\t\tworld_ready = true',
    '\t\tawait _build_world()\n\t\t_lab_mark("world_built")\n\t\tworld_ready = true')
one('\tadventure_ready.emit()\n\nfunc _boot_step',
    '''	adventure_ready.emit()
	if _lab_entry_pending:
		_lab_entry_pending = false
		_lab_mark("menu_released")
		if DisplayServer.get_name() != "headless":
			RenderingServer.frame_post_draw.connect(
				func(): _lab_mark("first_render_callback"), Object.CONNECT_ONE_SHOT)

func _boot_step''')
one('\tmenu_status.text = message\n\tawait get_tree().process_frame\n\tawait get_tree().process_frame',
    '''	var phases := {"Mahalle hazırlanıyor…": "neighborhood", "Ev hazırlanıyor…": "home", "Park hazırlanıyor…": "park", "Okul hazırlanıyor…": "school"}
	var phase: String = phases.get(message, "other")
	_lab_mark("wait_" + phase)
	menu_status.text = message
	await get_tree().process_frame
	await get_tree().process_frame
	_lab_mark("resume_" + phase)''')
tags = {
 'func _build_world() -> void:\n': 'world_begin',
 '\t_build_landmarks()\n': 'landmarks_begin',
 '\tmother = _npc("Anne", Vector3(-2,0,-7), Color.PINK)\n': 'cast_begin',
 '\tvar cat_scene = load("res://Bidik_V1.glb") as PackedScene\n': 'cat_load_begin',
 '\tvar cat_model = cat_scene.instantiate() as Node3D\n': 'cat_instantiate_begin',
 '\tprint("BIDIK_MODEL_READY")\n': 'cat_ready',
 '\t_build_home()\n': 'home_begin',
 '\t_build_park()\n': 'park_begin',
 '\t_build_transport()\n': 'streets_begin',
 '\t_build_school()\n': 'school_begin',
 '\t_spawn_living_neighborhood()\n': 'neighborhood_life_begin',
 '\tvar drive = Button.new()\n': 'hud_begin',
 '\t_load_progress()\n\t_setup_memory_bird()\n': 'progress_begin',
 '\t_setup_social_neighborhood()\n\t_apply_premium_outfit()\n': 'extras_begin',
}
for anchor, phase in tags.items():
    line = '\t_lab_mark("' + phase + '")\n'
    one(anchor, anchor + line if anchor.startswith('func ') else line + anchor)
one('\thero.move_and_slide()\n', '\thero.move_and_slide()\n\tif axis.length() > 0.12 and not _lab_touch_seen:\n\t\t_lab_touch_seen = true\n\t\t_lab_mark("touch_motion_applied")\n')
one('var _lab_entry_pending := false\n', 'var _lab_entry_pending := false\nvar _lab_touch_seen := false\n')
p.write_text(s)
