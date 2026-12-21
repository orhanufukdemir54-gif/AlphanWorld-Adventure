#!/usr/bin/env bash
set -euo pipefail
cd "${1:?APK directory required}"
pkg=com.alphanworld.adventure
[[ "$(adb shell getprop ro.kernel.qemu | tr -d '\r')" == 1 ]]
[[ -z "$(adb shell pm path "$pkg" | tr -d '\r')" ]]
abi="$(adb shell getprop ro.product.cpu.abilist | tr -d '\r')"
[[ ",$abi," == *,arm64-v8a,* || ",$abi," == *,armeabi-v7a,* ]]
printf "%s  after.apk\n" 6a034f3c91fdcad9e0dcac674bcf1d6e1a936ca1b50b5b66561e613e269a2ade | sha256sum -c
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
# Stage 2 fixture captured after two real touch actions on the same APK.
cat > stage2.txt <<'FIXTURE'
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
hunger=24.328
energy=97.836

[chapter]

bidik_trail=2

[world]

clock=8.80148

[meta]

schema=2
FIXTURE
printf '%s  stage2.txt\n' 9bfed6684eead2c612cda0233348dd04ce6b361c302c477720d188f177ac722d | sha256sum -c
adb shell -T "run-as $pkg sh -c 'cat > $save'" < stage2.txt
app_file cat "$save" > fixture-on-device.txt
cmp stage2.txt fixture-on-device.txt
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
trail_action_visible() {
  python3 - "$1" <<'PYPAW'
from PIL import Image
import sys
im=Image.open(sys.argv[1]+".png").convert("RGB")
w,h=im.size
s=min(w/1280,h/720)
x,y=(w-1280*s)/2,(h-720*s)/2
crop=im.crop(tuple(int(v) for v in (x+766*s,y+646*s,x+851*s,y+681*s))).convert("L")
crop.resize((crop.width*5,crop.height*5)).point(lambda value: 0 if value>125 else 255).save(sys.argv[1]+"-label.png")
PYPAW
  tesseract "$1-label.png" stdout --psm 7 2>/dev/null > "$1-label.txt"
  grep -Eiq 'incel[e:]?|inceie' "$1-label.txt"
}


# Use the real home shortcut and context action; do not modify location or stage.
tap_game 949 45
for n in $(seq 1 12); do
  adb exec-out screencap -p > trail-3-visible.png
  if trail_action_visible trail-3-visible; then break; fi
  sleep 1
done
trail_action_visible trail-3-visible
tap_game 811 664
for n in $(seq 1 8); do
  app_file cat "$save" > trail-save-3.txt
  grep -Fxq bidik_trail=3 trail-save-3.txt && break
  sleep 1
done
grep -Fx bidik_trail=3 trail-save-3.txt
sleep 2
adb exec-out screencap -p > trail-3-dialog.png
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

tap_game 1210 310
sleep 2
adb exec-out screencap -p > trail-reopened-journal.png
app_file cat "$save" > trail-reopened-save.txt
for entry in bidik_trail=3 xp=25 materials=2 lesson=1; do grep -Fx "$entry" trail-reopened-save.txt; done
# Read both displayed badge labels; full frames are retained for visual review.
python3 - <<'PYBADGE'
from PIL import Image, ImageOps
for f,box in [('trail-3-dialog',(195,170,1090,440)),('trail-reopened-journal',(125,32,1150,510))]:
    im=Image.open(f+'.png').convert('L').resize((1280,720))
    im=im.crop(box)
    ImageOps.autocontrast(im.resize((im.width*2,im.height*2))).save(f+'-ocr.png')
PYBADGE
for f in trail-3-dialog trail-reopened-journal; do
    tesseract "$f-ocr.png" stdout --psm 11 2>/dev/null > "$f-ocr.txt"
    cat "$f-ocr.txt"
    grep -Ei 'Mahalle.{1,5}Ka[sş][iıIl]f' "$f-ocr.txt"
done
echo ANDROID_STAGE3_BADGE_PERSISTED
