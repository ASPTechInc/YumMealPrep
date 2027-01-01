#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
# SPDX-License-Identifier: MIT

# Takes the screenshots of the README and the store listing on an Android
# emulator. Starts the project's emulator if none is running.
#
# Run from any folder:   ./scripts/take_screenshots.sh
# With an APK you built: ./scripts/take_screenshots.sh screenshots.apk
#
# The settings are in scripts/screenshots.conf, which also says where the screens
# are listed. This script is the same in all our Android projects.
#
# It installs a version of the application with example data and removes it
# afterwards. The old pictures are replaced only if every new one was taken.
# Needs Python 3 with Pillow.
#
# Environment overrides:
#   SCREENSHOT_SERIAL  Emulator to use (default emulator-5554)
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_ROOT"

ADB="${ANDROID_HOME:-$HOME/Android/Sdk}/platform-tools/adb"
SERIAL="${SCREENSHOT_SERIAL:-emulator-5554}"
SHOTS=assets/screenshots
STORE=fastlane/metadata/android/en-GB/images/phoneScreenshots

# Settings that screenshots.conf may change
WIDTH=720          # of the README's pictures. The store's keep their full size
TYPE=png           # of the README's pictures. Use jpg if they are full of photos
STORE_SCREENS=()   # pictures for the store, in order, such as light-theme/home
STORE_TYPE=png     # or jpg
DATE=              # the date in the pictures, such as 2026-12-31. Empty: today
INSTALL_FLAGS=()   # for adb install. -g allows everything the application asks for
prepare_device() { :; }  # anything else the emulator needs
restore_device() { :; }
finish() { :; }          # runs after the pictures are saved

# Builds the version with example data and sets APK to its path
build_apk() {
    # A profile build is as fast as a release and needs no signing key
    flutter build apk --profile --target-platform=android-x64 -t tool/screenshots_app.dart
    APK=build/app/outputs/flutter-apk/app-profile.apk
}

# Opens every screen and saves its picture in the folder $NEW. Sets RESULT to
# "done" if all went well, or else to what went wrong.
take_pictures() {
    device logcat -c
    device shell am start -n "$APP/.MainActivity" >/dev/null
    follow_log
}
# shellcheck source=/dev/null
source scripts/screenshots.conf

device() { "$ADB" -s "$SERIAL" "$@"; }
fail() { echo "Error: $*" >&2; exit 1; }

[[ "$SERIAL" == emulator-* ]] || fail "$SERIAL is not an emulator."
python3 -c 'import PIL' 2>/dev/null || fail "Pillow is missing. Run: python3 -m pip install Pillow"

APK="${1:-}"
[[ -n "$APK" ]] || build_apk

STARTED_EMULATOR=
if [[ "$(device get-state 2>/dev/null)" != device ]]; then
    [[ "$SERIAL" == emulator-5554 ]] || fail "$SERIAL is not running."
    STARTED_EMULATOR=yes
    ./scripts/start_emulator.sh
fi

# Only an emulator without the Play Store lets a script change the clock
AUTO_TIME=
set_date() {
    device root >/dev/null
    device wait-for-device
    AUTO_TIME="$(device shell settings get global auto_time | tr -d '\r')"
    device shell settings put global auto_time 0
    device shell date "$(date -d "$DATE" +%m%d1000%Y.00)" >/dev/null ||
        fail "The date cannot be set. Use an emulator image without the Play Store."
}
restore_date() {
    device shell date -u "$(date -u +%m%d%H%M%Y.%S)" >/dev/null
    device shell settings put global auto_time "$AUTO_TIME"
    device unroot >/dev/null
    device wait-for-device
}

# The application writes a line to Android's log when a screen is ready and then
# waits while its picture is taken
follow_log() {
    local marker name
    coproc LOG { exec "$ADB" -s "$SERIAL" logcat -v raw -e '^SCREENSHOT '; }
    LOG_READER=$LOG_PID
    while read -r -t 60 marker name; do
        [[ "$marker" == SCREENSHOT ]] || continue
        name="${name%$'\r'}"
        if [[ "$name" == done || "$name" == failed:* ]]; then
            RESULT="$name"
            break
        fi
        mkdir -p "$NEW/$(dirname "$name")"
        # Android's notices can come back at any time
        demo notifications -e visible false </dev/null
        device exec-out screencap -p >"$NEW/$name.png" </dev/null
        echo "$name"
    done <&"${LOG[0]}"
}

NEW="$(mktemp -d)"
INSTALLED=
LOG_READER=
demo() { device shell am broadcast -a com.android.systemui.demo -e command "$@" >/dev/null; }
cleanup() {
    [[ -n "$LOG_READER" ]] && kill "$LOG_READER" 2>/dev/null
    if [[ -n "$INSTALLED" ]]; then
        demo exit || true
        [[ -z "$AUTO_TIME" ]] || restore_date || true
        restore_device || true
        device uninstall "$APP" >/dev/null 2>&1 || true
    fi
    [[ -n "$STARTED_EMULATOR" ]] && device emu kill >/dev/null 2>&1
    rm -r "$NEW"
}
trap cleanup EXIT

# Removing it at the end would also delete what somebody saved in it
if device shell pm list packages "$APP" | tr -d '\r' | grep -qx "package:$APP"; then
    fail "$APP is already on $SERIAL. Uninstall it there first, if you do not need its data."
fi
INSTALLED=yes
device install "${INSTALL_FLAGS[@]}" "$APK" >/dev/null
[[ -z "$DATE" ]] || set_date
prepare_device

# A tidy status bar: 10:00, full battery and signal, no notifications
device shell settings put global sysui_demo_allowed 1
demo enter
demo clock -e hhmm 1000
demo battery -e level 100 -e plugged false
demo network -e wifi show -e level 4 -e fully true
demo notifications -e visible false
# Android's notices have an icon there too. They come back after a week
device shell cmd notification list | tr -d '\r' | while read -r notice; do
    device shell "cmd notification snooze --for 604800000 '$notice'" </dev/null >/dev/null
done

RESULT="it stopped answering"
take_pictures
[[ "$RESULT" == done ]] || fail "No picture was changed. ${RESULT#failed: }"

python3 - "$NEW" "$SHOTS" "$WIDTH" "$TYPE" "$STORE" "$STORE_TYPE" "${STORE_SCREENS[@]}" <<'PYTHON'
import sys
from pathlib import Path

from PIL import Image

new, shots, width, kind, store, store_kind, *store_screens = sys.argv[1:]
new, width = Path(new), int(width)
taken = {path: Image.open(path).convert('RGB') for path in sorted(new.rglob('*.png'))}

# A single colour means that Android did not allow the picture
for path, shot in taken.items():
    body = shot.crop((0, shot.height // 10, shot.width, shot.height * 9 // 10))
    if len(body.getcolors(maxcolors=body.width * body.height)) == 1:
        sys.exit(f'Error: {path.stem} is empty. No picture was changed.')

missing = [name for name in store_screens if new / f'{name}.png' not in taken]
if missing:
    sys.exit(f'Error: STORE_SCREENS has unknown pictures: {missing}. Nothing was changed.')


def save(shot, target):
    target.parent.mkdir(parents=True, exist_ok=True)
    if target.suffix == '.jpg':
        shot.save(target, quality=90)
    else:
        shot.save(target, optimize=True)


for number, name in enumerate(store_screens, 1):
    save(taken[new / f'{name}.png'], Path(store) / f'{number}.{store_kind}')

for path, shot in taken.items():
    small = shot.resize((width, shot.height * width // shot.width), Image.LANCZOS)
    if kind == 'png':
        # 256 colours are enough for an interface and make the file much smaller
        small = small.quantize(256, dither=Image.Dither.NONE)
    save(small, (Path(shots) / path.relative_to(new)).with_suffix(f'.{kind}'))
PYTHON
finish
if ((${#STORE_SCREENS[@]})); then
    echo "Done. Check the pictures in $SHOTS and $STORE."
else
    echo "Done. Check the pictures in $SHOTS."
fi
