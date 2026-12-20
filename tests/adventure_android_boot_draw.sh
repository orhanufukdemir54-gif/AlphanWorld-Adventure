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
adb install control.apk | tee control-install.log
grep -Fx Success control-install.log
adb install fast.apk | tee fast-install.log
grep -Fx Success fast-install.log
for n in 1 2 3; do
  order=(control fast)
  if [[ "$n" == 2 ]]; then order=(fast control); fi
  for kind in "${order[@]}"; do
    if [[ "$kind" == fast ]]; then pkg=com.alphanworld.adventure.bootfast; other=com.alphanworld.adventure.bootlab; else pkg=com.alphanworld.adventure.bootlab; other=com.alphanworld.adventure.bootfast; fi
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
      grep -q 'ADVENTURE_BOOT_PHASE first_render_callback' "$stem-game.txt" && break
      sleep 1
    done
    grep -q ADVENTURE_WORLD_READY "$stem-game.txt"
    grep -q 'ADVENTURE_BOOT_PHASE first_render_callback' "$stem-game.txt"
    sleep 2.5
    adb exec-out screencap -p > "$stem-world.png"
    adb shell 'input touchscreen motionevent DOWN 95 604; input touchscreen motionevent MOVE 95 714; sleep 4; input touchscreen motionevent UP 95 714'
    adb logcat -d -s godot:I > "$stem-game.txt"
    grep -F 'ADVENTURE_BOOT_PHASE touch_motion_applied' "$stem-game.txt"
    if grep -E 'SCRIPT ERROR|Parse Error' "$stem-game.txt"; then exit 1; fi
  done
done
python3 - <<'PY'
import re,statistics
from pathlib import Path
all_rows=[]
for n in (1,2,3):
 rows=[]
 for mode in ("control","fast"):
  log=Path(f"{mode}-{n}-game.txt").read_text()
  points=[(p,int(v)) for p,v in re.findall(r"ADVENTURE_BOOT_PHASE (\w+) us=(\d+)",log)]
  marks=dict(points)
  assert all(b>=a for (_,a),(_,b) in zip(points,points[1:]))
  key=("entry_click","world_built","menu_released","first_render_callback","touch_motion_applied")
  assert all(sum(p==k for p,v in points)==1 for k in key)
  assert [marks[k] for k in key]==sorted(marks[k] for k in key)
  waits=sum(b-a for (p,a),(q,b) in zip(points,points[1:]) if p.startswith("wait_") and q=="resume_"+p[5:])
  rows.append([round(x/1000,1) for x in (waits,marks["world_built"]-marks["entry_click"],marks["first_render_callback"]-marks["entry_click"])])
 all_rows.append(rows)
 print("ADVENTURE_BOOT_DRAW_PAIR",n,"control/fast [awaits,build,first_draw]_ms",rows)
print("ADVENTURE_BOOT_DRAW_MEDIAN",[[statistics.median(v) for v in zip(*[row[i] for row in all_rows])] for i in (0,1)])
PY
