#!/usr/bin/env bash
set -euo pipefail
cd "${1:?APK directory required}"
[[ "$(adb shell getprop ro.kernel.qemu | tr -d '\r')" == 1 ]]
abi="$(adb shell getprop ro.product.cpu.abilist | tr -d '\r')"
[[ ",$abi," == *,arm64-v8a,* || ",$abi," == *,armeabi-v7a,* ]]
find_primary() {
  local evidence="$1" budget="$2" begin=$SECONDS
  while (( SECONDS - begin < budget )); do
    adb exec-out screencap -p > "$evidence.png"
    if python3 - "$evidence.png" <<'PYIMG'
import sys
from PIL import Image
im = Image.open(sys.argv[1]).convert("RGB")
w, h = im.size
pixels = im.load()
# The highlighted button is the only large gold rectangle in the right
# column. Detect the clickable body, independent of OCR contrast/polarity.
rows = []
for y in range(h // 5, (3*h) // 5, 2):
    xs = [x for x in range(w*55//100, w*96//100, 2)
          if (lambda rgb: all(abs(a-b) <= 7 for a,b in zip(rgb,(216,177,108))))(pixels[x,y])]
    if len(xs) >= w*9//100:
        rows.append((xs[0], xs[-1], y))
from itertools import groupby
segments = [[pair[1] for pair in group] for _, group in
            groupby(enumerate(rows), key=lambda pair: pair[1][2] - 2*pair[0])]
rows = max(segments, key=len, default=[])
if len(rows) < h//35 or rows[-1][2] - rows[0][2] > h//7:
    sys.exit(1)
left, right = min(r[0] for r in rows), max(r[1] for r in rows)
top, bottom = rows[0][2], rows[-1][2]
im.crop((left+24,top+4,right-24,bottom-4)).save(sys.argv[1][:-4] + "-button.png")
print((left + right)//2, (top + bottom)//2)
PYIMG
    then return; fi
    sleep 2
  done
  echo "Highlighted menu action not seen within ${budget}s" >&2
  return 1
}


adb shell wm size 720x1280
adb shell wm density 240
adb install after.apk | tee baseline-install.log
grep -Fx Success baseline-install.log
adb install profile.apk | tee profile-install.log
grep -Fx Success profile-install.log
for n in 1 2 3; do
  for kind in baseline profile; do
    pkg=com.alphanworld.adventure
    if [[ "$kind" == profile ]]; then pkg+=.bootlab; other=com.alphanworld.adventure; else other=com.alphanworld.adventure.bootlab; fi
    component="$(adb shell cmd package resolve-activity --brief "$pkg" | tr -d '\r' | tail -1)"
    [[ "$component" == "$pkg/"* ]]
    stem="$kind-$n"
    adb shell am force-stop "$other"
    adb shell am force-stop "$pkg"
    adb logcat -c
    adb shell am start -W -n "$component" | tee "$stem-launch.txt"
    grep -F 'Status: ok' "$stem-launch.txt"
    find_primary "$stem-menu" 150 > "$stem-tap.txt"
    read -r x y < "$stem-tap.txt"
    adb shell input tap "$x" "$y"
    deadline=$((SECONDS+150))
    while ((SECONDS < deadline)); do
      adb logcat -d -s godot:I > "$stem-game.txt"
      if [[ "$kind" == profile ]]; then
        grep -q 'ADVENTURE_BOOT_PHASE first_render_callback' "$stem-game.txt" && break
      else
        grep -q ADVENTURE_WORLD_READY "$stem-game.txt" && break
      fi
      sleep 1
    done
    grep -q ADVENTURE_WORLD_READY "$stem-game.txt"
    if [[ "$kind" == profile ]]; then grep -q 'ADVENTURE_BOOT_PHASE first_render_callback' "$stem-game.txt"; fi
    adb exec-out screencap -p > "$stem-world.png"
    adb shell 'input touchscreen motionevent DOWN 95 604; input touchscreen motionevent MOVE 95 714; sleep 4; input touchscreen motionevent UP 95 714'
    adb logcat -d -s godot:I > "$stem-game.txt"
    if [[ "$kind" == profile ]]; then grep -F 'ADVENTURE_BOOT_PHASE touch_motion_applied' "$stem-game.txt"; fi
    if grep -E 'SCRIPT ERROR|Parse Error' "$stem-game.txt"; then exit 1; fi
  done
done
python3 - <<'PY'
import re,statistics
from pathlib import Path
rows=[]
for n in (1,2,3):
 profile=Path(f'profile-{n}-game.txt').read_text()
 baseline=Path(f'baseline-{n}-game.txt').read_text()
 stamps=[(phase,int(us)) for phase,us in re.findall(r'ADVENTURE_BOOT_PHASE (\w+) us=(\d+)',profile)]
 labels=[x[0] for x in stamps]
 assert labels[0]=='ready_begin' and labels[-1]=='touch_motion_applied'
 assert labels.count('wait_neighborhood')==2 and labels.count('resume_neighborhood')==2
 required='entry_click world_begin landmarks_begin cast_begin cat_load_begin cat_instantiate_begin cat_ready home_begin park_begin streets_begin school_begin neighborhood_life_begin hud_begin progress_begin extras_begin world_built menu_released first_render_callback'.split()
 assert all(labels.count(t)==1 for t in required)
 assert [labels.index(t) for t in required]==sorted(labels.index(t) for t in required)
 spans={}
 for (phase,a),(end,b) in zip(stamps,stamps[1:]):
   assert b>=a
   spans.setdefault(f'{phase}->{end}',[]).append(round((b-a)/1000,1))
 durations=[int(re.search(r'ADVENTURE_WORLD_READY ms=\d+ load_ms=(\d+)',s)[1]) for s in (baseline,profile)]
 rows.append(durations)
 print('ADVENTURE_BOOT_DETAIL',n,spans)
 print('ADVENTURE_BOOT_COMPARE',n,'baseline/instrumented_world_ms',durations)
print('ADVENTURE_BOOT_COMPARE_MEDIAN_MS',list(map(statistics.median,zip(*rows))))
PY
