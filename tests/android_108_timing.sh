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
  for run in 0 1 2 3; do
    adb shell pm clear "$pkg" | grep -Fx Success
    adb logcat -c
    adb shell am start -W -n "$component" | tee "$version-$run-am.log"
    find_primary "$version-$run-title" 150 > "$version-$run-position.txt"
    read -r x y < "$version-$run-position.txt"
    adb shell "log -t AdventureBench START_WORLD; input tap $x $y"
    deadline=$((SECONDS+150))
    while (( SECONDS < deadline )); do
      adb logcat -d -v epoch -s godot:I AdventureBench:I > "$version-$run-timing.txt"
      if grep -q ADVENTURE_WORLD_READY "$version-$run-timing.txt"; then break; fi
      sleep 1
    done
    grep -q ADVENTURE_WORLD_READY "$version-$run-timing.txt"
    adb shell am force-stop "$pkg"
  done
done
python3 - <<'TIMES' | tee comparative-timings.txt
import re,statistics
from pathlib import Path
for key in ('before','after'):
    menu, world, total = [], [], []
    for trial in range(1,4):  # runner warm-up 0 excluded for both versions
        lines = Path(f'{key}-{trial}-timing.txt').read_text().splitlines()
        first = lambda marker: next(line for line in lines if marker in line)
        menu.append(int(re.search(r' ms=(\d+)',first('ADVENTURE_MENU_READY'))[1]))
        start = float(first('START_WORLD').split()[0])
        ready = float(first('ADVENTURE_WORLD_READY').split()[0])
        assert ready > start
        world.append(round((ready-start)*1000))
        total.append(int(re.search(r'TotalTime: (\d+)',Path(f'{key}-{trial}-am.log').read_text())[1]))
    for kind,samples in [('engine_menu',menu),('tap_to_world_ready',world),('android_launch',total)]:
        print(key,kind,samples,'median_ms',statistics.median(samples))
TIMES
