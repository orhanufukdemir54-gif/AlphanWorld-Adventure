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
  check_version 104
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
  adb install -r after.apk | tee install-106.log
  app_file cat "$backup" > carried.cfg
  cmp fixture.cfg carried.cfg
  echo FIXTURE_RETAINED_IN_UPGRADE
else
  adb install after.apk | tee install-106.log
fi
grep -Fx Success install-106.log
check_version 106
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
box=tuple(int(v) for v in (l+323*s,t+476*s,l+483*s,t+522*s))
crop=im.crop(box)
crop.resize((crop.width*2,crop.height*2)).save("dialog-close.png")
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
adb exec-out screencap -p > neighborhood.png
# Use the visible playfield (which intentionally retains 16:9) for real touch tests.
read -r move_x move_y end_y camera_x camera_y menu_x menu_y < <(python3 - <<'PYTOUCH'
from PIL import Image
im = Image.open("neighborhood.png")
w, h = im.size
scale = min(w / 1280.0, h / 720.0)
left, top = (w-1280*scale)/2,(h-720*scale)/2
print(int(left+95*scale),int(top+624*scale),int(top+505*scale),
      int(left+1097*scale),int(top+45*scale),int(left+1212*scale),int(top+57*scale))
PYTOUCH
)
sleep 1
adb exec-out screencap -p > neighborhood-idle.png
adb shell input swipe "$move_x" "$move_y" "$move_x" "$end_y" 1200
sleep 2
adb exec-out screencap -p > after-movement.png
adb shell input tap "$camera_x" "$camera_y"
sleep 2
adb exec-out screencap -p > after-camera.png
python3 - <<'PYMOTION'
from PIL import Image, ImageChops, ImageStat
def scene(path):
    im=Image.open(path).convert("RGB")
    w,h=im.size
    return im.crop((int(w*.31),int(h*.24),int(w*.68),int(h*.77))).resize((160,100))
def delta(a,b):
    return sum(ImageStat.Stat(ImageChops.difference(a,b)).mean)/3
first=scene("neighborhood.png")
idle=scene("neighborhood-idle.png")
moved=scene("after-movement.png")
zoomed=scene("after-camera.png")
print("SCENE_DIFFERENCES", delta(first,idle),delta(idle,moved),delta(moved,zoomed))
assert delta(idle,moved) > max(3,1.5*delta(first,idle)), "Joystick swipe did not visibly change the playfield"
assert delta(moved,zoomed) > max(3,1.5*delta(first,idle)), "Camera button did not visibly change the playfield"
PYMOTION
adb shell input tap "$menu_x" "$menu_y"
sleep 3
find_primary return-menu 45 > return-position.txt
tesseract return-menu-button.png stdout --psm 7 2>/dev/null | grep -Ei devam
app_file cat "$save" > save-after-menu.txt
grep -Fx "family_visits=1" save-after-menu.txt
if [[ "$mode" == upgrade ]]; then
  for line in lesson=2 xp=137 attempts=4 correct=3 review=1 grade=5 built=1 materials=7 bond=12; do grep -Fx "$line" save-after-menu.txt; done
  if cmp -s fixture.cfg save-after-menu.txt; then echo "File unchanged: game rewrite unproven" >&2; exit 1; fi
  app_file cat "$backup" > legacy-after.txt
  cmp fixture.cfg legacy-after.txt
  echo GAME_REOPENED_AND_REWROTE_FIXTURE
else
  grep -Fx 'lesson=0' save-after-menu.txt
  echo FRESH_SAVE_CREATED
fi
