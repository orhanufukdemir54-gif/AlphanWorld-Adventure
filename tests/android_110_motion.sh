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
for version in before after; do
  adb uninstall "$pkg" || true
  adb install "$version.apk" | grep -Fx Success
  component="$(adb shell cmd package resolve-activity --brief "$pkg" | tr -d '\r' | tail -1)"
  [[ "$component" == "$pkg/"* ]]
  adb logcat -c
  adb shell am start -W -n "$component" | tee "$version-motion-launch.log"
  find_primary "$version-motion-title" 150 > "$version-motion-position.txt"
  read -r x y < "$version-motion-position.txt"
  adb shell input tap "$x" "$y"
  deadline=$((SECONDS+150))
  while ((SECONDS < deadline)); do
    adb logcat -d -s godot:I > "$version-motion-log.txt"
    if grep -q ADVENTURE_WORLD_READY "$version-motion-log.txt"; then break; fi
    sleep 2
  done
  grep -q ADVENTURE_WORLD_READY "$version-motion-log.txt"
  sleep 3
  adb exec-out screencap -p > "$version-motion-idle.png"
  python3 - "$version-motion-idle.png" <<'SIZE'
import sys
from PIL import Image
assert Image.open(sys.argv[1]).size == (1280,720)
SIZE
  layer="$(adb shell dumpsys SurfaceFlinger --list | tr -d '\r' | grep -F "$pkg" | grep -F SurfaceView | tail -1 || true)"
  if [[ -n "$layer" ]]; then adb shell "dumpsys SurfaceFlinger --latency-clear '$layer'" || true; fi
  hold_stick() {
    # Send DOWN and full-deflection MOVE separately. A standard adb swipe
    # interpolates across the whole duration and never holds the outer edge.
    local y="$1" pause="$2"
    adb shell "input touchscreen motionevent DOWN 95 604; input touchscreen motionevent MOVE 95 $y; sleep $pause; input touchscreen motionevent UP 95 $y"
  }
  adb shell input swipe 95 420 95 690 1200
  sleep 2
  adb shell input tap 1085 649
  sleep 3
  adb exec-out screencap -p > "$version-motion-run-mode.png"
  python3 - "$version" <<'OCR'
from PIL import Image
import sys
version=sys.argv[1]
im=Image.open(version+'-motion-run-mode.png').convert('L').crop((1057,632,1124,667))
im.resize((im.width*4,im.height*4)).point(lambda p: 0 if p>152 else 255).save(version+'-motion-run-label.png')
OCR
  tesseract "$version-motion-run-label.png" stdout --psm 7 2>/dev/null | tee "$version-motion-run-label.txt" | grep -Ei 'Y.r.'
  hold_stick 714 2.5
  sleep 2
  adb logcat -d -s godot:I > "$version-motion-log.txt"
  if ! grep -q 'ALPHAN_MOTION run speed=' "$version-motion-log.txt"; then
    adb shell input swipe 95 420 95 700 2600
    sleep 2
    adb logcat -d -s godot:I > "$version-motion-log.txt"
    if ! grep -q 'ALPHAN_MOTION run speed=' "$version-motion-log.txt"; then
      hold_stick 475 2.5
      sleep 2
    fi
  fi
  adb exec-out screencap -p > "$version-motion-finished.png"
  adb logcat -d -s godot:I > "$version-motion-log.txt"
  python3 - "$version" <<'POSE'
import re
from pathlib import Path
import sys
s=Path(sys.argv[1]+'-motion-log.txt').read_text()
poses=re.findall(r'ALPHAN_MOTION (idle|walk|run|jump) speed=([0-9.]+)',s)
assert 'ALPHAN_MOTION_TRACKS_READY' in s, s
w=next((i for i,(p,_) in enumerate(poses) if p=='walk'),-1)
r=next((i for i,(p,v) in enumerate(poses) if p=='run' and float(v)>5.5 and i>w),-1)
assert 0 <= w < r and any(p=='idle' for p,_ in poses[r+1:]), poses
print('ANDROID_ONE_TOUCH_WALK_RUN_IDLE_OK',sys.argv[1],poses)
POSE
  if [[ -n "$layer" ]]; then adb shell "dumpsys SurfaceFlinger --latency '$layer'" > "$version-surface-timing.txt" || true; fi
done
