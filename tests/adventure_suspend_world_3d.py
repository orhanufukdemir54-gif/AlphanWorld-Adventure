from pathlib import Path

# Experimental, applied only to the profiled Android build in this workflow.
# Keep the separate menu preview viewport and all 2D progress updates active.
p=Path("main.gd")
s=p.read_text()
key='\t\tawait _boot_step("Mahalle hazırlanıyor…")\n\t\tawait _build_world()\n\t\t_lab_mark("world_built")'
assert s.count(key)==1
s=s.replace(key, '''		await _boot_step("Mahalle hazırlanıyor…")
		var boot_viewport := get_viewport()
		var previous_3d_state := boot_viewport.disable_3d
		boot_viewport.disable_3d = true
		await _build_world()
		boot_viewport.disable_3d = previous_3d_state
		_lab_mark("world_built")''',1)
p.write_text(s)
