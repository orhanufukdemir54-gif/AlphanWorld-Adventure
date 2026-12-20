#!/usr/bin/env bash
set -euo pipefail
cd "${1:?APK directory required}"
mode="${2:?fresh or upgrade}"
[[ "$mode" == fresh || "$mode" == upgrade ]]
pkg=com.alphanworld.adventure
[[ "$(adb shell getprop ro.kernel.qemu | tr -d '\r')" == 1 ]]
[[ -z "$(adb shell pm path "$pkg" | tr -d '\r')" ]]
abi="$(adb shell getprop ro.product.cpu.abilist | tr -d '\r')"
[[ ",$abi," == *,arm64-v8a,* || ",$abi," == *,armeabi-v7a,* ]]
sha256sum before.apk after.apk | tee apk-hashes.txt
app_file() { adb shell -T run-as "$pkg" "$@" | tr -d '\r'; }
check_version() { adb shell dumpsys package "$pkg" | tr -d '\r' > "package-$1.txt"; grep -E "[[:space:]]versionCode=$1([[:space:]]|$)" "package-$1.txt"; }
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
save=files/alphan_progress.cfg
adb shell wm size 720x1280
adb shell wm density 240
adb install after.apk | tee install-113.log
grep -Fx Success install-113.log
check_version 113
app_file mkdir -p files
# Exact synthetic school-reopened ConfigFile from same APK fresh run 50686224196.
cat > verified-school-save.txt <<'FIXTURE'
[memory]

first_word=false
sky_quest=false

[social]

met=Array[int]([])

[village]

built=0
materials=2
robot=false

[premium]

outfit=0

[progress]

lesson=1
worlds=Array[int]([])
xp=25
family_visits=1

[school]

subjects={
"Matematik": {
"attempts": 2,
"correct": 1
}
}
grade=4
attempts=2
correct=1
review=0

[coding]

stage=0

[mind]

profile={}

[quests]

earned=Array[String]([])

[pet]

bond=0
hunger=22.018
energy=98.991

[chapter]

bidik_trail=0

[world]

clock=8.3737

[meta]

schema=2
FIXTURE
adb shell -T "run-as $pkg sh -c 'cat > $save'" < verified-school-save.txt
app_file cat "$save" > fixture-on-device.txt
cmp verified-school-save.txt fixture-on-device.txt
component="$(adb shell cmd package resolve-activity --brief "$pkg" | tr -d '\r' | tail -1)"
[[ "$component" == "$pkg/"* ]]
adb shell am start -W -n "$component" | tee trail-launch.log
find_primary trail-title 150 > title-position.txt
read -r px py < title-position.txt
adb logcat -c
adb shell input tap "$px" "$py"
for _ in $(seq 1 60); do
  adb logcat -d -s godot:I > trail-start-game.txt
  grep -q ADVENTURE_WORLD_READY trail-start-game.txt && break
  sleep 2
done
grep ADVENTURE_WORLD_READY trail-start-game.txt
sleep 4
adb exec-out screencap -p > neighborhood.png
tap_game() {
  local x y
  read -r x y < <(python3 - "$1" "$2" <<'PYCOORD'
from PIL import Image
import sys
w,h=Image.open("neighborhood.png").size
s=min(w/1280,h/720)
print(int((w-1280*s)/2+int(sys.argv[1])*s),int((h-720*s)/2+int(sys.argv[2])*s))
PYCOORD
)
  adb shell input tap "$x" "$y"
}
frame_xy() {
  python3 - "$1" "$2" <<'PY'
from PIL import Image
import sys
w,h=Image.open("neighborhood.png").size
scale=min(w/1280,h/720)
print(int((w-1280*scale)/2+int(sys.argv[1])*scale),int((h-720*scale)/2+int(sys.argv[2])*scale))
PY
}
read -r walk_x walk_top < <(frame_xy 95 508)
read -r _ walk_bottom < <(frame_xy 95 689)
tap_dialog_phrase() {
  local stem="$1" pattern="$2" top="$3" bottom="$4"
  local start=$SECONDS
  while (( SECONDS-start < 35 )); do
    adb exec-out screencap -p > "$stem.png"
    python3 - "$stem" "$top" "$bottom" <<'PY'
from PIL import Image
import sys
stem=sys.argv[1]
top,bottom=map(int,sys.argv[2:])
im=Image.open(stem+".png").convert("L")
w,h=im.size
s=min(w/1280,h/720)
l,t=(w-1280*s)/2,(h-720*s)/2
box=tuple(int(v) for v in (l+398*s,t+top*s,l+895*s,t+bottom*s))
crop=im.crop(box)
crop.resize((crop.width*3,crop.height*3)).point(lambda v: 0 if v>=160 else 255).save(stem+"-read.png")
PY
    tesseract "$stem-read.png" stdout --psm 7 tsv 2>/dev/null > "$stem.tsv"
    if xy="$(python3 - "$stem" "$pattern" "$top" <<'PY'
from PIL import Image
import csv, re, sys
stem, pattern, crop_y=sys.argv[1:]
w,h=Image.open(stem+".png").size
s=min(w/1280,h/720)
l,t=(w-1280*s)/2,(h-720*s)/2
groups={}
with open(stem+".tsv") as file:
 for row in csv.DictReader(file,delimiter="\t"):
  if row["level"]=="5" and row["text"].strip():
   groups.setdefault(tuple(row[k] for k in ("block_num","par_num","line_num")),[]).append(row)
for rows in groups.values():
 for i in range(len(rows)):
  for count in range(1,4):
   words=rows[i:i+count]
   if len(words)!=count: continue
   if not re.fullmatch(pattern," ".join(r["text"] for r in words),re.I): continue
   left=min(int(r["left"]) for r in words)
   right=max(int(r["left"])+int(r["width"]) for r in words)
   top=min(int(r["top"]) for r in words)
   bottom=max(int(r["top"])+int(r["height"]) for r in words)
   print(int(l+398*s+(left+right)/6),int(t+int(crop_y)*s+(top+bottom)/6))
   sys.exit(0)
sys.exit(1)
PY
)"; then
      read -r px py <<<"$xy"
      adb shell input tap "$px" "$py"
      return
    fi
    sleep 2
  done
  echo "Dialog action not found: $pattern" >&2
  return 1
}
trail_action_visible() {
  python3 - "$1" <<'PYPAW'
from PIL import Image
import sys
im=Image.open(sys.argv[1]+".png").convert("RGB")
w,h=im.size
s=min(w/1280,h/720)
x,y=(w-1280*s)/2,(h-720*s)/2
crop=im.crop(tuple(int(v) for v in (x+760*s,y+648*s,x+880*s,y+681*s)))
crop.save(sys.argv[1]+"-action.png")
core=im.crop(tuple(int(v) for v in (x+775*s,y+650*s,x+845*s,y+681*s)))
num=sum(1 for r,g,b in core.getdata() if 130<r<201 and g>205 and b>201 and g-r>36 and b-r>25)
assert num>80, num
gray=core.convert("L")
gray.resize((gray.width*4,gray.height*4)).point(lambda p: 0 if p>151 else 255).save(sys.argv[1]+"-label.png")
PYPAW
  tesseract "$1-label.png" stdout --psm 7 2>/dev/null > "$1-label.txt"
  grep -Eiq 'incel|incei' "$1-label.txt"
}

seek_clue() {
  local n="$1" from="$2" to="$3" found=0 capture i
  for i in $(seq 1 50); do
    capture="trail-$n-try-$i"
    adb exec-out screencap -p > "$capture.png"
    if trail_action_visible "$capture" 2>/dev/null; then
      cp "$capture.png" "trail-$n-visible.png"
      found=1
      break
    fi
    if [[ "$from" == "$to" ]]; then sleep 1; continue; fi
    # Short controlled drags avoid passing the 2.4m interaction area.
    # Both directions start inside the joystick, never in Android's gesture region.
    local center
    read -r _ center < <(frame_xy 95 604)
    adb shell "input touchscreen motionevent DOWN $walk_x $center; input touchscreen motionevent MOVE $walk_x $to; sleep 0.8; input touchscreen motionevent UP $walk_x $to"
    sleep 1
  done
  [[ "$found" == 1 ]] || { echo "Clue $n was not reachable using touch" >&2; return 1; }
  tap_game 811 664
  for _ in $(seq 1 9); do
    app_file cat "$save" > "trail-save-$n.txt"
    grep -Fxq "bidik_trail=$n" "trail-save-$n.txt" && break
    sleep 1
  done
  grep -Fx "bidik_trail=$n" "trail-save-$n.txt"
  adb exec-out screencap -p > "trail-$n-dialog.png"
  if [[ "$n" -lt 3 ]]; then
    tap_dialog_phrase "trail-$n-close" '[Iiİl]zi takip et' 440 497
  else
    tap_dialog_phrase "trail-$n-close" 'Maceraya devam et' 440 497
  fi
  sleep 2
}
seek_clue 1 "$walk_top" "$walk_bottom"
seek_clue 2 "$walk_bottom" "$walk_top"
tap_game 949 45
sleep 3
seek_clue 3 "$walk_top" "$walk_top"
adb shell am force-stop "$pkg"
adb shell am start -W -n "$component" | tee trail-relaunch.log
find_primary trail-reopen 150 > trail-reopen-position.txt
read -r px py < trail-reopen-position.txt
adb logcat -c
adb shell input tap "$px" "$py"
for _ in $(seq 1 60); do
  adb logcat -d -s godot:I > trail-reopen-game.txt
  grep -q ADVENTURE_WORLD_READY trail-reopen-game.txt && break
  sleep 2
done
grep ADVENTURE_WORLD_READY trail-reopen-game.txt
sleep 4
tap_game 1212 57
find_primary trail-reopen-menu 60 > trail-reopen-menu-position.txt
app_file cat "$save" > trail-reopened-save.txt
for entry in bidik_trail=3 xp=25 materials=2 lesson=1; do grep -Fx "$entry" trail-reopened-save.txt; done
echo ANDROID_BIDIK_TRAIL_PERSISTED
