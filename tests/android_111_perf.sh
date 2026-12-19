#!/usr/bin/env bash
set -euo pipefail
cd "${1:?APK directory required}"
mode="${2:?fresh or upgrade}"
[[ "$mode" == fresh || "$mode" == upgrade ]]
pkg=com.alphanworld.adventure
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
adb install after.apk | tee install.log
grep -Fx Success install.log
component="$(adb shell cmd package resolve-activity --brief "$pkg" | tr -d '\r' | tail -1)"
[[ "$component" == "$pkg/"* ]]
for n in 1 2 3; do
  adb shell am force-stop "$pkg"
  adb logcat -c
  adb shell am start -W -n "$component" | tee "launch-$n.txt"
  grep -F 'Status: ok' "launch-$n.txt"
  find_primary "menu-$n" 150 > "tap-$n.txt"
  read -r x y < "tap-$n.txt"
  adb shell input tap "$x" "$y"
  deadline=$((SECONDS+150))
  while ((SECONDS < deadline)); do
    adb logcat -d -s godot:I > "startup-$n.txt"
    if grep -q ADVENTURE_WORLD_READY "startup-$n.txt"; then break; fi
    sleep 1
  done
  grep -E 'ADVENTURE_(MENU|WORLD)_READY' "startup-$n.txt"
  grep -q ADVENTURE_WORLD_READY "startup-$n.txt"
  sleep 3
  adb exec-out screencap -p > "neighborhood-$n.png"
  adb shell dumpsys SurfaceFlinger --list > "layers-$n.txt"
  layer="$(tr -d '\r' < "layers-$n.txt" | grep -F "$pkg" | grep -F SurfaceView | tail -1 || true)"
  for mode in idle motion; do
    adb shell dumpsys SurfaceFlinger --timestats -enable > /dev/null || true
    adb shell dumpsys SurfaceFlinger --timestats -clear > /dev/null || true
    if [[ -n "$layer" ]]; then adb shell "dumpsys SurfaceFlinger --latency-clear '$layer'" > /dev/null || true; fi
    start="$(date +%s%N)"
    if [[ "$mode" == idle ]]; then
      sleep 7
    else
      adb shell 'input touchscreen motionevent DOWN 95 604; input touchscreen motionevent MOVE 95 714; sleep 2.5; input touchscreen motionevent UP 95 714'
      sleep 0.5
      adb shell 'input touchscreen motionevent DOWN 95 604; input touchscreen motionevent MOVE 95 475; sleep 2.5; input touchscreen motionevent UP 95 475'
      sleep 1.5
    fi
    end="$(date +%s%N)"
    echo "$(( (end-start)/1000000 ))" > "$mode-$n-window-ms.txt"
    adb shell dumpsys SurfaceFlinger --timestats -dump > "$mode-$n-timestats.txt" || true
    if [[ -n "$layer" ]]; then adb shell "dumpsys SurfaceFlinger --latency '$layer'" > "$mode-$n-latency.txt" || true; fi
    adb shell dumpsys SurfaceFlinger --timestats -disable > /dev/null || true
  done
  adb logcat -d -s godot:I > "game-$n.txt"
  if grep -q 'ALPHAN_MOTION walk' "game-$n.txt"; then echo "MOTION_OBSERVED $n"; else echo "MOTION_NOT_OBSERVED $n"; fi
  adb shell dumpsys meminfo "$pkg" > "mem-$n.txt"
done
python3 - <<'STATS'
import re,statistics
from pathlib import Path
out=[]
for i in range(1,4):
 s=Path(f'startup-{i}.txt').read_text()
 menu=int(re.search(r'ADVENTURE_MENU_READY ms=(\d+)',s)[1])
 load=int(re.search(r'ADVENTURE_WORLD_READY ms=\d+ load_ms=(\d+)',s)[1])
 launch=int(re.search(r'TotalTime: (\d+)',Path(f'launch-{i}.txt').read_text())[1])
 out.append([launch,menu,load])
print('ANDROID_111_STARTUP_SAMPLES [activity,engine_menu,menu_to_world]_ms',out)
print('ANDROID_111_STARTUP_MEDIAN_MS',list(map(statistics.median,zip(*out))))
STATS
