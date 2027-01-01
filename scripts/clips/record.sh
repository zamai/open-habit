#!/bin/bash
# Records the feature clips that What's New, the README and the website share.
#   scripts/clips/record.sh <output directory> [iOS runtime, such as iOS-26-3]
# Performs FeatureClipRecorder on a throwaway Simulator at real speed, then cuts out the waiting.
# On macOS 15 the iOS 26 Simulator draws emoji as "?", so use iOS 18 there, or a newer macOS.
set -euo pipefail
cd "$(dirname "$0")/../.."
OUT="${1:?usage: record.sh <output directory> [iOS runtime]}"
RUNTIME="com.apple.CoreSimulator.SimRuntime.${2:-iOS-18-6}"
mkdir -p "$OUT"
WORK=$(mktemp -d "${TMPDIR:-/tmp}/open-habit-clips.XXXXXX")
DEVICE=$(xcrun simctl create "OpenHabit-clips-${WORK##*.}" com.apple.CoreSimulator.SimDeviceType.iPhone-16 "$RUNTIME")
RECORDER=""
cleanup() {
  [ -z "$RECORDER" ] || kill -INT "$RECORDER" 2>/dev/null || true
  xcrun simctl shutdown "$DEVICE" >/dev/null 2>&1 || true
  xcrun simctl delete "$DEVICE" >/dev/null 2>&1 || true
  rm -rf "$WORK/DerivedData"
}
trap cleanup EXIT

XCODEBUILD=(xcodebuild -project OpenHabit.xcodeproj -scheme OpenHabit
  -destination "platform=iOS Simulator,id=$DEVICE" -derivedDataPath "$WORK/DerivedData")
perform() {
  TEST_RUNNER_CLIP_DIR="$WORK" "${XCODEBUILD[@]}" test-without-building \
    -only-testing:"OpenHabitUITests/FeatureClipRecorder/$1" > "$WORK/$1.log" 2>&1 \
    || { grep -E "error:" "$WORK/$1.log" | cut -c1-400 >&2; echo "$1 failed; log in $WORK" >&2; exit 1; }
}

echo "Building and starting the Simulator"
xcrun simctl boot "$DEVICE"
"${XCODEBUILD[@]}" build-for-testing > "$WORK/build.log" 2>&1 || { grep -E "error:" "$WORK/build.log" >&2; exit 1; }
xcrun simctl bootstatus "$DEVICE" >/dev/null
xcrun simctl ui "$DEVICE" appearance light
# Without these, the keyboard introduces itself in the middle of a clip.
for key in DidShowContinuousPathIntroduction DidShowGestureKeyboardIntroduction; do
  xcrun simctl spawn "$DEVICE" defaults write com.apple.keyboard.preferences "$key" -bool true
done
# On iOS 26 the Simulator opens a keyboard behind the Home Screen's Edit menu. Telling iOS that a
# hardware keyboard is attached keeps it away, but SpringBoard only reads that when it starts.
xcrun simctl spawn "$DEVICE" defaults write com.apple.keyboard.preferences HardwareKeyboardLastSeen -bool true
for domain in com.apple.keyboard.preferences com.apple.Preferences; do
  xcrun simctl spawn "$DEVICE" defaults write "$domain" AutomaticMinimizationEnabled -bool true
done
xcrun simctl shutdown "$DEVICE"
xcrun simctl bootstatus "$DEVICE" -b >/dev/null
xcrun simctl status_bar "$DEVICE" override --time 9:41 --batteryLevel 100 --batteryState charged --cellularBars 4
perform testPrepare

record() {
  local test=$1 name=$2 started
  echo "Recording $name"
  : > "$WORK/recorder.log"
  xcrun simctl io "$DEVICE" recordVideo --codec h264 --force "$WORK/$name.mov" 2> "$WORK/recorder.log" &
  RECORDER=$!
  until grep -q "Recording started" "$WORK/recorder.log"; do sleep 0.1; done
  started=$(python3 -c 'import time; print(time.time())')
  perform "$test"
  kill -INT "$RECORDER"; wait "$RECORDER" || true; RECORDER=""
  cp "$WORK/marks.txt" "$WORK/$name.marks"
  python3 - "$WORK/$name.marks" "$started" > "$WORK/$name.filter" <<'PY'
import sys
started = float(sys.argv[2])
windows = []
for line in open(sys.argv[1]):
    begin, seconds = map(float, line.split())
    begin -= started
    if windows and begin <= windows[-1][1]:
        windows[-1][1] = max(windows[-1][1], begin + seconds)
    else:
        windows.append([begin, begin + seconds])
keep = "+".join(f"between(t,{a:.2f},{b:.2f})" for a, b in windows)
print(f"fps=30,select='{keep}',setpts=N/30/TB,scale=560:1216,tpad=stop_mode=clone:stop_duration=1.5")
PY
  ffmpeg -v error -y -i "$WORK/$name.mov" -vf "$(cat "$WORK/$name.filter")" -an \
    -c:v libx264 -preset slow -crf 27 -pix_fmt yuv420p -movflags +faststart "$OUT/$name.mp4"
}
record testTodayWidget whats-new-today-widget
record testDarkIcon whats-new-dark-icon
ls -lh "$OUT"
