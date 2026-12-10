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
find_button() {
  local word="$1" evidence="$2" budget="$3" row="" begin=$SECONDS
  while ((SECONDS - begin < budget)); do
    adb exec-out screencap -p > "$evidence.png"
    python3 - "$evidence" <<'PYIMG'
import sys
from PIL import Image, ImageOps
name = sys.argv[1]
image = Image.open(name + ".png")
image = ImageOps.autocontrast(ImageOps.grayscale(image))
image.resize((image.width * 2, image.height * 2)).save(name + "-ocr.png")
PYIMG
    tesseract "$evidence-ocr.png" "$evidence" --psm 11 tsv 2>/dev/null
    row="$(awk -F '\t' -v target="$word" 'tolower($12)==tolower(target) { print int(($7+$9/2)/2),int(($8+$10/2)/2); exit }' "$evidence.tsv")"
    if [[ -n "$row" ]]; then printf '%s\n' "$row"; return; fi
    sleep 3
  done
  echo "UI not seen within ${budget}s: $word" >&2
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
  check_version 101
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
  adb install -r after.apk | tee install-138.log
  app_file cat "$backup" > carried.cfg
  cmp fixture.cfg carried.cfg
  echo FIXTURE_RETAINED_IN_UPGRADE
else
  adb install after.apk | tee install-138.log
fi
grep -Fx Success install-138.log
check_version 102
component="$(adb shell cmd package resolve-activity --brief "$pkg" | tr -d '\r' | tail -1)"
[[ "$component" == "$pkg/"* ]]
started=$SECONDS
adb shell am start -W -n "$component" | tee launch.log
grep -Fx 'Status: ok' launch.log
word=Yeni
[[ "$mode" == upgrade ]] && word=devam
find_button "$word" menu 150 > title-position.txt
grep -Eiq 'Ayarlar|Alphan' menu.tsv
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
adb shell input keyevent KEYCODE_ESCAPE
sleep 3
find_button Yeni return-menu 45 > return-position.txt
app_file cat "$save" > save-after-menu.txt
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
