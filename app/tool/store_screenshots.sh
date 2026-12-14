#!/usr/bin/env bash
# Store-Screenshots aus Demo-Daten (integration_test/store_screenshots_test.dart), gerahmt mit
# Bildunterschriften aus fastlane/metadata/screenshots.de-DE.json.
#
#   tool/store_screenshots.sh ios       iPhone 6,9″ (1320×2868) und iPad 13″ (2064×2752) im Simulator
#   tool/store_screenshots.sh android   Telefon im laufenden Emulator ($DEVICE, Standard emulator-5554) → 1080×1920
#   tool/store_screenshots.sh all
#
# Die Daten auf den Geräten bleiben unberührt (Datenbank im Speicher, Fakes für Schlüsselbund und Ordner).
set -euo pipefail
cd "$(dirname "$0")/.."
target=${1:-all}
captions=fastlane/metadata/screenshots.de-DE.json
raw=build/screenshots

drive() { # $1 = Gerät, $2 = Zielordner der Rohbilder
  rm -rf "$2"
  SHOT_DIR="$2" flutter drive --driver test_driver/integration_test.dart \
    --target integration_test/store_screenshots_test.dart -d "$1"
}

simulator() { # $1 = Gerätetyp (Name in Xcode) → UDID eines verfügbaren Simulators, notfalls neu angelegt
  local udid
  udid=$(xcrun simctl list devices available | grep -F "    $1 (" | head -1 | grep -oE '[0-9A-F-]{36}' || true)
  [ -n "$udid" ] || udid=$(xcrun simctl create "U-Heft $1" "$1")
  echo "$udid"
}

ios() {
  local out=fastlane/screenshots/ios/de-DE
  rm -rf "$out" && mkdir -p "$out"
  for spec in "iPhone 17 Pro Max:1320:2868:iphone69" "iPad Pro 13-inch (M5):2064:2752:ipad13"; do
    IFS=: read -r type width height suffix <<<"$spec"
    local udid booted=0
    udid=$(simulator "$type")
    if ! xcrun simctl list devices booted | grep -q "$udid"; then
      xcrun simctl boot "$udid"
      booted=1
    fi
    xcrun simctl bootstatus "$udid" -b >/dev/null
    xcrun simctl ui "$udid" appearance light
    xcrun simctl status_bar "$udid" override --time 9:41 --batteryState charged --batteryLevel 100 \
      --wifiBars 3 --cellularMode active --cellularBars 4 --dataNetwork wifi
    drive "$udid" "$raw/$suffix"
    xcrun simctl status_bar "$udid" clear
    [ $booted = 0 ] || xcrun simctl shutdown "$udid"
    swift tool/make_store_graphics.swift "$captions" "$raw/$suffix" "$out" "$width" "$height" "{n}_$suffix.png"
  done
}

android() {
  device=${DEVICE:-emulator-5554}
  local out=fastlane/metadata/android/de-DE/images
  adb -s "$device" get-state >/dev/null || { echo "✗ Kein Gerät $device – Emulator starten oder DEVICE setzen"; exit 1; }
  # Eine Release-Version (z. B. aus Google Play) würde flutter drive samt Daten ersetzen.
  if adb -s "$device" shell pm path de.georgidevelopment.uheft >/dev/null 2>&1 &&
    ! adb -s "$device" shell dumpsys package de.georgidevelopment.uheft | grep -q DEBUGGABLE; then
    echo "✗ Auf $device ist eine Release-Version von U-Heft installiert – Abbruch, um ihre Daten nicht zu löschen."
    exit 1
  fi
  adb -s "$device" shell settings put global sysui_demo_allowed 1
  demo() { adb -s "$device" shell am broadcast -a com.android.systemui.demo -e command "$@" >/dev/null; }
  demo enter
  demo clock -e hhmm 0941
  demo battery -e level 100 -e plugged false
  demo network -e wifi show -e level 4 -e mobile show -e level 4
  demo notifications -e visible false
  adb -s "$device" shell cmd uimode night no >/dev/null
  trap 'demo exit' EXIT
  drive "$device" "$raw/android"
  demo exit
  trap - EXIT
  rm -f "$out"/phoneScreenshots/*.png
  swift tool/make_store_graphics.swift "$captions" "$raw/android" "$out/phoneScreenshots" 1080 1920 "{n}_de-DE.png" \
    --feature-graphic "$out/featureGraphic.png"
}

case "$target" in
  ios) ios ;;
  android) android ;;
  all) ios; android ;;
  *) sed -n 2,9p "$0"; exit 1 ;;
esac
dart run tool/store_metadata.dart --check
