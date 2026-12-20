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
backup=files/alphan_progress.cfg.bak
screen=720x1280
[[ "$mode" == upgrade ]] && screen=720x1600
adb shell wm size "$screen"
adb shell wm density 240
if [[ "$mode" == upgrade ]]; then
  adb install before.apk | tee install-before.log
  grep -Fx Success install-before.log
  check_version 112
  app_file mkdir -p files
  cat > fixture.cfg <<'SAVE'
[progress]
lesson=2
xp=137
worlds=[1]

[school]
attempts=4
correct=3
review=1
grade=5

[village]
built=1
materials=7

[pet]
bond=12
SAVE
  adb shell -T "run-as $pkg sh -c 'cat > $backup'" < fixture.cfg
  adb install -r after.apk | tee install-113.log
  app_file cat "$backup" > carried.cfg
  cmp fixture.cfg carried.cfg
  echo FIXTURE_RETAINED_IN_UPGRADE
else
  adb install after.apk | tee install-113.log
fi
grep -Fx Success install-113.log
check_version 113
component="$(adb shell cmd package resolve-activity --brief "$pkg" | tr -d '\r' | tail -1)"
[[ "$component" == "$pkg/"* ]]
started=$SECONDS
adb shell am start -W -n "$component" | tee launch.log
grep -Fx 'Status: ok' launch.log
find_primary menu 150 > title-position.txt
python3 - <<'PYEDGES'
from PIL import Image
im = Image.open("menu.png").convert("RGB")
w, h = im.size
assert max(im.getpixel((int(w*0.02),int(h*0.45)))) > 28, "left side is letterboxed"
assert max(im.getpixel((int(w*0.98),int(h*0.45)))) > 28, "right side is letterboxed"
print("MENU_FILLS_WIDE_VIEWPORT",w,h)
PYEDGES
tesseract menu-button.png stdout --psm 7 2>/dev/null | tee visible-action.txt
if [[ "$mode" == upgrade ]]; then
  grep -Eiq 'devam' visible-action.txt
else
  grep -Eiq 'yeni' visible-action.txt
fi
echo "MENU_VISIBLE_SECONDS=$((SECONDS-started))"
read -r tap_x tap_y < title-position.txt
tapped=$SECONDS
adb shell input tap "$tap_x" "$tap_y"
deadline=$((SECONDS+150))
while (( SECONDS < deadline )); do
  adb logcat -d -s godot:I > startup-game.txt
  if grep -q 'ADVENTURE_WORLD_READY' startup-game.txt; then break; fi
  sleep 3
done
grep 'ADVENTURE_WORLD_READY' startup-game.txt
echo "NEIGHBORHOOD_READY_SECONDS=$((SECONDS-tapped))"
sleep 3
adb exec-out screencap -p > neighborhood.png
# Touch the HUD buttons in the actual landscape playfield.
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
nav_has() {
  local image="$1" expected="$2"
  local begin=$SECONDS
  while (( SECONDS - begin < 30 )); do
    adb exec-out screencap -p > "$image.png"
  python3 - "$image" <<'PYNAV'
from PIL import Image
import sys
n=sys.argv[1]
im=Image.open(n+".png").convert("RGB")
w,h=im.size
s=min(w/1280,h/720)
l,t=(w-1280*s)/2,(h-720*s)/2
cropped=im.crop(tuple(int(x) for x in (l+867*s,t+27*s,l+1030*s,t+64*s)))
cropped.resize((cropped.width*2,cropped.height*2)).save(n+"-nav.png")
PYNAV
    tesseract "$image-nav.png" stdout --psm 7 2>/dev/null > "$image-nav.txt"
    if grep -Ei "$expected" "$image-nav.txt"; then return; fi
    sleep 2
  done
  echo "Expected navigation label $expected" >&2
  cat "$image-nav.txt" >&2
  return 1
}
nav_has outside-first 'eve'
tap_game 949 45
sleep 2
nav_has inside-first 'mahalle'
tap_game 811 664
sleep 2
adb exec-out screencap -p > family-dialog.png
for _ in $(seq 1 12); do
  app_file cat "$save" > save-after-family.txt
  grep -Fxq 'family_visits=1' save-after-family.txt && break
  sleep 2
done
grep -Fx 'family_visits=1' save-after-family.txt
adb exec-out screencap -p > family-dialog.png
# Tap the visible conversation action, then wait for the modal to be gone.
# A fixed delay after Escape can drop the next tap on the slower wide AVD.
dialog_button_text() {
  adb exec-out screencap -p > dialog-state.png
  python3 - <<'PYDIALOG'
from PIL import Image
im=Image.open("dialog-state.png").convert("RGB")
w,h=im.size
s=min(w/1280,h/720)
l,t=(w-1280*s)/2,(h-720*s)/2
box=tuple(int(v) for v in (l+328*s,t+487*s,l+480*s,t+514*s))
crop=im.crop(box)
crop.convert("L").resize((crop.width*3,crop.height*3)).point(lambda p: 0 if p>165 else 255).save("dialog-close.png")
PYDIALOG
  tesseract dialog-close.png stdout --psm 7 2>/dev/null
}
for _ in $(seq 1 12); do
  dialog_button_text > dialog-before.txt
  grep -Eiq 'bitir' dialog-before.txt && break
  sleep 1
done
grep -Ei 'bitir' dialog-before.txt
tap_game 404 498
for _ in $(seq 1 12); do
  dialog_button_text > dialog-after.txt
  grep -Eiq 'bitir' dialog-after.txt || break
  sleep 1
done
if grep -Eiq 'bitir' dialog-after.txt; then echo "Conversation did not close" >&2; exit 1; fi
tap_game 949 45
sleep 2
nav_has outside-return 'eve'
tap_game 949 45
sleep 2
nav_has inside-return 'mahalle'
tap_game 949 45
sleep 2
nav_has outside-final 'eve'
echo ANDROID_HOME_ROUNDTRIP_OK
# Move toward the school at +Z, starting from the neighborhood spawn (0,0).
# All app interaction below is through touch; run-as is used only for read-back.
frame_xy() {
  python3 - "$1" "$2" <<'PY'
from PIL import Image
import sys
w,h=Image.open("neighborhood.png").size
scale=min(w/1280,h/720)
print(int((w-1280*scale)/2+int(sys.argv[1])*scale),int((h-720*scale)/2+int(sys.argv[2])*scale))
PY
}
read -r walk_x walk_top < <(frame_xy 95 536)
read -r _ walk_bottom < <(frame_xy 95 695)
school_distance() {
  adb exec-out screencap -p > "$1.png"
  python3 - "$1" <<'PY'
from PIL import Image
import sys
p=sys.argv[1]
im=Image.open(p+".png").convert("RGB")
w,h=im.size
s=min(w/1280,h/720)
l,t=(w-1280*s)/2,(h-720*s)/2
crop=im.crop(tuple(int(v) for v in (l+29*s,t+151*s,l+285*s,t+208*s)))
crop.convert("L").resize((crop.width*3,crop.height*3)).point(lambda p: 0 if p>155 else 255).save(p+"-mission.png")
PY
  tesseract "$1-mission.png" stdout --psm 6 2>/dev/null | tee "$1-mission.txt" | sed -nE 's/.*[^0-9]([0-9]{1,2})[[:space:]]*m.*/\1/p' | head -1
}
school_action_visible() {
python3 - "$1" <<'PYACTION'
from PIL import Image
import sys
src=Image.open(sys.argv[1]+".png").convert("L")
w,h=src.size
s=min(w/1280,h/720)
l,t=(w-1280*s)/2,(h-720*s)/2
crop=src.crop(tuple(int(v) for v in (l+753*s,t+648*s,l+920*s,t+679*s)))
crop.resize((crop.width*3,crop.height*3)).point(lambda x: 0 if x>160 else 255).save(sys.argv[1]+"-action.png")
PYACTION
tesseract "$1-action.png" stdout --psm 7 2>/dev/null | tee "$1-action.txt" | grep -Ei 'Derse'
}
progress="$(school_distance school-guide)"
grep -Eiq 'okula' school-guide-mission.txt
arrival=""
for step in $(seq 1 34); do
  progress="$(school_distance "school-walk-${step}")"
  echo "SCHOOL_DISTANCE=${progress:-unreadable}"
  if [[ "$progress" =~ ^[0-4]$ ]] && school_action_visible "school-walk-${step}"; then
    arrival="school-walk-${step}"
    break
  fi
  ms=650
  if [[ "$progress" =~ ^[0-9]+$ ]]; then
    # Longer drags outside the entrance, then short steps to stay in range.
    if (( 10#$progress >= 9 )); then ms=2300
    elif (( 10#$progress >= 6 )); then ms=1400
    fi
  fi
  adb shell input swipe "$walk_x" "$walk_top" "$walk_x" "$walk_bottom" "$ms"
  sleep 1
done
if [[ -z "$arrival" ]]; then
  echo "The visible Derse başla button was not reached" >&2
  exit 1
fi
cp "$arrival.png" school-arrival.png
cp "$arrival-action.png" school-action.png
cp "$arrival-action.txt" school-action.txt
tap_game 811 664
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
tap_dialog_phrase quiz-wrong '3 paket' 452 492
for _ in $(seq 1 10); do
  app_file cat "$save" > school-incorrect.txt
  grep -Fxq 'attempts=1' school-incorrect.txt && break
  sleep 1
done
grep -Fx 'lesson=0' school-incorrect.txt
grep -Fx 'attempts=1' school-incorrect.txt
grep -Fx 'correct=0' school-incorrect.txt
grep -Fx 'xp=0' school-incorrect.txt
tap_dialog_phrase quiz-retry '(Tekrar dene|Tekrar)' 428 482
tap_dialog_phrase quiz-correct '4 paket' 452 492
for _ in $(seq 1 10); do
  app_file cat "$save" > school-reward.txt
  grep -Fxq 'lesson=1' school-reward.txt && break
  sleep 1
done
sleep 2
adb exec-out screencap -p > reward.png
for line in 'lesson=1' 'xp=25' 'attempts=2' 'correct=1' 'materials=2' 'family_visits=1'; do grep -Fx "$line" school-reward.txt; done
adb shell am force-stop "$pkg"
adb shell am start -W -n "$component" | tee relaunch.log
grep -Fx 'Status: ok' relaunch.log
find_primary reopened 150 > reopen-position.txt
tesseract reopened-button.png stdout --psm 7 2>/dev/null | grep -Ei devam
adb logcat -c
read -r px py < reopen-position.txt
adb shell input tap "$px" "$py"
for _ in $(seq 1 50); do
  adb logcat -d -s godot:I > reopen-game.txt
  grep -q 'ADVENTURE_WORLD_READY' reopen-game.txt && break
  sleep 3
done
grep 'ADVENTURE_WORLD_READY' reopen-game.txt
adb exec-out screencap -p > reopened-game.png
tap_game 1212 57
find_primary reopen-menu 60 > reopen-menu-position.txt
app_file cat "$save" > school-reopened.txt
for line in 'lesson=1' 'xp=25' 'attempts=2' 'correct=1' 'materials=2' 'family_visits=1'; do grep -Fx "$line" school-reopened.txt; done
echo ANDROID_SCHOOL_REWARD_PERSISTED
# Re-enter the saved neighborhood, then follow all clues using Android touch only.
adb logcat -c
read -r px py < reopen-menu-position.txt
adb shell input tap "$px" "$py"
sleep 5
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
num=sum(1 for r,g,b in crop.getdata() if 130<r<201 and g>205 and b>201 and g-r>36 and b-r>25)
assert num>11, num
box=im.crop(tuple(int(v) for v in (x+22*s,y+181*s,x+288*s,y+208*s))).convert("L")
box.resize((box.width*3,box.height*3)).point(lambda p: 0 if p>154 else 255).save(sys.argv[1]+"-hint.png")
PYPAW
  tesseract "$1-hint.png" stdout --psm 7 2>/dev/null > "$1-hint.txt"
  grep -Eiq 'incele|inceie|inceIe' "$1-hint.txt"
}
seek_clue() {
  local n="$1" from="$2" to="$3" found=0 capture i
  for i in $(seq 1 30); do
    capture="trail-$n-try-$i"
    adb exec-out screencap -p > "$capture.png"
    if trail_action_visible "$capture" 2>/dev/null; then
      cp "$capture.png" "trail-$n-visible.png"
      found=1
      break
    fi
    if [[ "$from" == "$to" ]]; then sleep 1; continue; fi
    # Short controlled drags avoid passing the 2.4m interaction area.
    if [[ "$n" == 2 ]]; then
      # Start well inside the game joystick. A bottom-starting upward gesture
      # can be routed to the Android task switcher instead of to the game.
      local center
      read -r _ center < <(frame_xy 95 604)
      adb shell "input touchscreen motionevent DOWN $walk_x $center; input touchscreen motionevent MOVE $walk_x $to; sleep 0.85; input touchscreen motionevent UP $walk_x $to"
    else
      adb shell input swipe "$walk_x" "$from" "$walk_x" "$to" 810
    fi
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
