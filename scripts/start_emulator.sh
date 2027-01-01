#!/bin/bash
# SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
# SPDX-License-Identifier: MIT

# Makes sure an Android emulator is running as emulator-5554, for
# scripts/take_screenshots.sh. Creates the AVD the first time,
# starts it if it is not running and waits until it has finished booting.
#
# Environment overrides:
#   YUMMEALPREP_AVD   AVD name (default YumMealPrep_Emulator)
#   YUMMEALPREP_IMAGE System image to create it from, such as
#                  "system-images;android-37.0;google_apis;x86_64". Default:
#                  the newest installed google_apis x86_64 image, downloaded
#                  if none is installed.

set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
AVD_NAME="${YUMMEALPREP_AVD:-YumMealPrep_Emulator}"
PORT=5554
SERIAL="emulator-$PORT"
FALLBACK_IMAGE="system-images;android-37.0;google_apis;x86_64"
BOOT_TIMEOUT_SECONDS=300

# The SDK: environment first, then the one Gradle uses
SDK="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}"
if [[ -z "$SDK" && -f "$PROJECT_ROOT/android/local.properties" ]]; then
    SDK="$(sed -n 's/^sdk\.dir=//p' "$PROJECT_ROOT/android/local.properties")"
fi
SDK="${SDK:-$HOME/Android/Sdk}"
if [[ ! -d "$SDK" ]]; then
    echo "Android SDK not found. Set ANDROID_HOME." >&2
    exit 1
fi

ADB="$SDK/platform-tools/adb"
EMULATOR="$SDK/emulator/emulator"
AVDMANAGER="$SDK/cmdline-tools/latest/bin/avdmanager"
SDKMANAGER="$SDK/cmdline-tools/latest/bin/sdkmanager"

booted() {
    [[ "$("$ADB" -s "$SERIAL" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" == "1" ]]
}

"$ADB" start-server >/dev/null

if booted; then
    echo "$SERIAL is already running."
    exit 0
fi

# Create the AVD if it does not exist yet
if ! "$EMULATOR" -list-avds | grep -qx "$AVD_NAME"; then
    image="${YUMMEALPREP_IMAGE:-}"
    if [[ -z "$image" ]]; then
        newest="$(find "$SDK/system-images" -mindepth 3 -maxdepth 3 -type d \
            -path '*/google_apis/x86_64' 2>/dev/null | sort -V | tail -1)"
        if [[ -n "$newest" ]]; then
            image="system-images;$(echo "${newest#"$SDK/system-images/"}" | tr '/' ';')"
        else
            image="$FALLBACK_IMAGE"
        fi
    fi
    image_dir="$SDK/$(echo "$image" | tr ';' '/')"
    if [[ ! -d "$image_dir" ]]; then
        echo "Downloading $image..."
        yes | "$SDKMANAGER" --install "$image" >/dev/null
    fi
    echo "Creating AVD $AVD_NAME from $image..."
    echo no | "$AVDMANAGER" create avd --name "$AVD_NAME" --package "$image" --device pixel_5
fi

# Something else on the port would take the serial the launch config expects
if "$ADB" devices | grep -q "^$SERIAL"; then
    echo "$SERIAL is connected but still booting."
else
    echo "Starting $AVD_NAME as $SERIAL..."
    # setsid: keep running after the VS Code task terminal closes
    setsid nohup "$EMULATOR" -avd "$AVD_NAME" -port "$PORT" -no-snapshot-save \
        >"${TMPDIR:-/tmp}/yummealprep-emulator.log" 2>&1 &
fi

echo "Waiting for $SERIAL to boot..."
deadline=$((SECONDS + BOOT_TIMEOUT_SECONDS))
until booted; do
    if ((SECONDS > deadline)); then
        echo "$SERIAL did not boot within ${BOOT_TIMEOUT_SECONDS}s." \
            "See ${TMPDIR:-/tmp}/yummealprep-emulator.log" >&2
        exit 1
    fi
    sleep 2
done
echo "$SERIAL is ready."
