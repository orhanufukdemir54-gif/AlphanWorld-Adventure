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
adb shell am start -W -n "$component" | tee launch.log
find_primary menu-init 150 > menu-init.txt
read -r x y < menu-init.txt
adb shell input tap "$x" "$y"
deadline=$((SECONDS+150))
until adb logcat -d -s godot:I | grep ADVENTURE_WORLD_READY > /dev/null; do
  ((SECONDS < deadline)) || exit 1
  sleep 2
done
tap_caption() {
  local stem="$1" expected="$2"; shift 2
  for j in {1..12}; do
    adb exec-out screencap -p > "$stem.png"
    python3 - "$stem" "$@" <<'CROP'
from PIL import Image
import sys
stem=sys.argv[1]
img=Image.open(stem+".png").crop(tuple(map(int,sys.argv[2:])))
img.resize((img.width*2,img.height*2)).save(stem+"-crop.png")
CROP
    tesseract "$stem-crop.png" stdout --psm 11 tsv > "$stem.tsv" 2>/dev/null || true
    if python3 - "$stem" "$expected" "$1" "$2" > "$stem-xy.txt" <<'CAPTION'
import csv,re,sys,unicodedata
stem,pat,x,y=sys.argv[1:]
def ascii_form(t):
 return ''.join(c for c in unicodedata.normalize('NFKD',t.casefold().replace('ı','i')) if not unicodedata.combining(c))
with open(stem+'.tsv') as f:
 for row in csv.DictReader(f,delimiter='\t'):
  if row['level']=='5' and re.search(pat,ascii_form(row['text'] or '')):
   print(int(x)+(int(row['left'])+int(row['width'])//2)//2,int(y)+(int(row['top'])+int(row['height'])//2)//2)
   break
 else: raise SystemExit(1)
CAPTION
    then
      local a b; read -r a b < "$stem-xy.txt"
      adb shell input tap "$a" "$b"
      return
    fi
    sleep 1
  done
  echo "Could not verify caption $expected" >&2; return 1
}
measure() {
  local phase="$1"
  adb exec-out screencap -p > "scene-$phase.png"
  adb shell dumpsys SurfaceFlinger --timestats -enable > /dev/null
  adb shell dumpsys SurfaceFlinger --timestats -clear > /dev/null
  sleep 10
  adb shell dumpsys SurfaceFlinger --timestats -dump > "timestats-$phase.txt"
  adb shell dumpsys SurfaceFlinger --timestats -disable > /dev/null
}
toggle_shadows() {
  local phase="$1"
  adb shell input tap 1210 53
  tap_caption "settings-$phase" 'ayarlar' 650 140 1270 635
  tap_caption "shadow-$phase" 'dinamik' 360 165 920 370
  # Fixed AVD, 1280x720: validate the visible switch state and the green
  # confirmation button before using the observed button coordinates.
  local seen=0
  for j in {1..8}; do
    adb exec-out screencap -p > "checked-$phase.png"
    if python3 - "$phase" <<'PANEL'
from PIL import Image
import sys
phase = sys.argv[1]
im = Image.open("checked-" + phase + ".png").convert("RGB")
def green_button():
    r,g,b = im.getpixel((610,519))
    return 55 < r < 115 and g-r > 40 and g-b > 12
def brightness(x):
    return sum(im.getpixel((x,189)))
middle,right = brightness(877),brightness(883)
assert im.size == (1280,720) and green_button()
assert (middle < 250 and right < 250) if phase == "off" else (middle > 500 and right < 250)
PANEL
    then seen=1; break; fi
    sleep 1
  done
  (( seen == 1 )) || { echo "Shadow switch not in expected state: $phase" >&2; return 1; }
  adb shell input tap 637 523
  # The world scene remains in memory while the main menu is open.
  # Use the previously verified continue button, then check that gameplay
  # has returned by comparing the fixed HUD button with the baseline.
  sleep 2
  find_primary "resume-$phase" 60 > "resume-$phase.txt"
  local x y; read -r x y < "resume-$phase.txt"
  adb shell input tap "$x" "$y"
  for j in {1..12}; do
    sleep 1
    adb exec-out screencap -p > "resumed-$phase.png"
    if python3 - "$phase" <<'HUD'
from PIL import Image, ImageChops, ImageStat
import sys
def hud(p):
    return Image.open(p).convert("RGB").crop((1100,35,1215,73))
diff = ImageChops.difference(hud("scene-on1.png"), hud(f"resumed-{sys.argv[1]}.png"))
assert max(ImageStat.Stat(diff).mean) < 14
HUD
    then return; fi
  done
  echo "Neighborhood HUD did not return: $phase" >&2
  return 1
}
sleep 4
measure on1
toggle_shadows off
measure off
toggle_shadows on2
measure on2
python3 - <<'STATS'
import re
from pathlib import Path
for phase in ('on1','off','on2'):
 s=Path(f'timestats-{phase}.txt').read_text()
 layer=re.search(r'layerName = SurfaceView\[com\.alphanworld\.adventure/[^\n]+\n(.*?)(?=\nlayerName|\Z)',s,re.S)
 if not layer: raise SystemExit('Missing app layer: '+phase)
 print('SHADOW_PROBE',phase, re.findall(r'(?:totalFrames|averageFPS) = [\d.]+',layer[1]))
STATS
