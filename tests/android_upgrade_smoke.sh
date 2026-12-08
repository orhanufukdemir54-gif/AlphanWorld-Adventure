#!/usr/bin/env bash
set -euo pipefail
cd "${1:?APK directory required}"
pkg=com.alphanworld.adventure
[[ "$(adb shell getprop ro.kernel.qemu | tr -d '\r')" == 1 ]] || {
  echo "Refusing to seed data on anything but an emulator" >&2; exit 2;
}
[[ -z "$(adb shell pm path "$pkg" | tr -d '\r')" ]] || {
  echo "The emulator already has Adventure data; use a disposable fresh AVD" >&2; exit 2;
}
abi="$(adb shell getprop ro.product.cpu.abilist | tr -d '\r')"
[[ ",$abi," == *,arm64-v8a,* || ",$abi," == *,armeabi-v7a,* ]] || {
  echo "This image cannot run the delivered ARM APKs: $abi" >&2; exit 2;
}
app_file() { adb shell -T run-as "$pkg" "$@" | tr -d '\r'; }
wait_ui() {
  local label="$1" prefix="$2" row=""
  for _ in {1..16}; do
    sleep 2
    adb exec-out screencap -p > "$prefix.png"
    tesseract "$prefix.png" "$prefix" --psm 11 tsv 2>/dev/null
    row="$(awk -F '\t' -v target="$label" 'tolower($12)==tolower(target) { print int($7+$9/2),int($8+$10/2); exit }' "$prefix.tsv")"
    if [[ -n "$row" ]]; then printf '%s\n' "$row"; return; fi
  done
  echo "UI text not found: $label" >&2
  return 1
}
launch_app() {
  local component
  component="$(adb shell cmd package resolve-activity --brief "$pkg" | tr -d '\r' | tail -1)"
  [[ "$component" == "$pkg/"* ]]
  adb shell am start -W -n "$component" | tee -a launch.log
  ! grep -Eq 'Error|Status: timeout' launch.log
}
check_version() {
  adb shell dumpsys package "$pkg" | tr -d '\r' > "package-$1.txt"
  grep -E "[[:space:]]versionCode=$1([[:space:]]|$)" "package-$1.txt"
}

adb install before.apk | tee install-before.log
grep -Fx Success install-before.log
check_version 33
launch_app
adb shell am force-stop "$pkg"
app_file mkdir -p files
save=files/alphan_progress.cfg
# Write a recognizable fixture as the app, in this disposable emulator only.
cat > fixture.cfg <<'SAVE'
[progress]
lesson=2
xp=137
worlds=[1]

[school]
attempts=4
correct=3
review=1

[pet]
bond=35
SAVE
adb shell -T "run-as $pkg sh -c 'cat > $save'" < fixture.cfg
adb install -r after.apk | tee upgrade.log
grep -Fx Success upgrade.log
check_version 34
app_file cat "$save" > carried.cfg
cmp fixture.cfg carried.cfg
printf "%s\n" ANDROID_APK_UPGRADE_AND_DATA_RETENTION_OK

launch_app
target="$(wait_ui Devam after-menu)"
read -r x y <<<"$target"
adb shell input tap "$x" "$y"
target="$(wait_ui Ana after-resume)"
read -r x y <<<"$target"
adb shell input tap "$x" "$y"
sleep 2
app_file cat "$save" > rewritten.txt
# The app, not the harness, must have rewritten the save using the new format.
for line in lesson=2 xp=137 attempts=4 correct=3 review=1 bond=35 format=1; do
  grep -Fx "$line" rewritten.txt
done
echo ANDROID_ADVENTURE_UPGRADE_OK
