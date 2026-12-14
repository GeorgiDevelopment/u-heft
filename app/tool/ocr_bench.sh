#!/usr/bin/env bash
# OCR-Messung auf dem Android-Emulator/-Gerät (Debug-Build muss installiert sein).
#   tool/ocr_bench.sh push <verzeichnis>   Bilder (png/jpg) in die App kopieren
#   tool/ocr_bench.sh run                  Messung starten (integration_test)
#   tool/ocr_bench.sh pull <verzeichnis>   OCR-JSON und report.tsv abholen
#   tool/ocr_bench.sh release              Smoke-Test der Texterkennung im Release-Build
#                                          (R8/Keep-Regeln) – vor jedem Store-Upload
#   tool/ocr_bench.sh notifications        Release-Build: geplante Erinnerung erscheint
#                                          (R8/Gson, dauert 1–10 Minuten)
set -euo pipefail
cd "$(dirname "$0")/.."
pkg=de.georgidevelopment.uheft
dev=${DEVICE:-emulator-5554}
case "${1:-}" in
  push)
    if ! adb -s "$dev" shell pm path "$pkg" >/dev/null 2>&1; then
      flutter build apk --debug && adb -s "$dev" install -r build/app/outputs/flutter-apk/app-debug.apk
    fi
    adb -s "$dev" shell "run-as $pkg sh -c 'rm -rf files/ocr_bench && mkdir -p files/ocr_bench'"
    for f in "$2"/*.png "$2"/*.jpg; do
      [ -e "$f" ] || continue
      adb -s "$dev" shell "run-as $pkg sh -c 'cat > files/ocr_bench/$(basename "$f")'" < "$f"
    done
    ;;
  run) flutter test integration_test/ocr_benchmark_test.dart -d "$dev" --no-uninstall ;;
  pull)
    mkdir -p "$2"
    for f in $(adb -s "$dev" shell "run-as $pkg ls files/ocr_bench/out"); do
      adb -s "$dev" exec-out "run-as $pkg cat files/ocr_bench/out/$f" > "$2/$f"
    done
    ;;
  release)
    # flutter drive kann keinen Release-Build; der Test läuft deshalb als App
    # und meldet sein Ergebnis über das Log.
    adb -s "$dev" uninstall "$pkg" >/dev/null 2>&1 || true
    adb -s "$dev" logcat -c
    flutter run --release --target integration_test/ocr_smoke_test.dart -d "$dev" >/dev/null 2>&1 &
    run=$!
    result=""
    for _ in $(seq 1 60); do
      sleep 5
      result=$(adb -s "$dev" logcat -d | grep -oE "All tests passed|Some tests failed|JNI DETECTED ERROR[^']*" | head -1 || true)
      [ -n "$result" ] && break
    done
    kill "$run" 2>/dev/null || true
    adb -s "$dev" uninstall "$pkg" >/dev/null 2>&1 || true
    echo "${result:-Zeitüberschreitung}"
    [ "$result" = "All tests passed" ]
    ;;
  notifications)
    adb -s "$dev" uninstall "$pkg" >/dev/null 2>&1 || true
    adb -s "$dev" logcat -c
    flutter run --release --target integration_test/notification_release_test.dart -d "$dev" >/dev/null 2>&1 &
    run=$!
    # Berechtigung erteilen, sobald die App installiert ist (der Test wartet darauf).
    for _ in $(seq 1 120); do
      adb -s "$dev" shell pm grant "$pkg" android.permission.POST_NOTIFICATIONS 2>/dev/null && break
      sleep 3
    done
    result=""
    for _ in $(seq 1 150); do
      sleep 5
      result=$(adb -s "$dev" logcat -d | grep -oE "All tests passed|Some tests failed" | head -1 || true)
      [ -n "$result" ] && break
    done
    kill "$run" 2>/dev/null || true
    echo "Erinnerung angezeigt: ${result:-Zeitüberschreitung}"
    [ "$result" = "All tests passed" ] || exit 1
    adb -s "$dev" uninstall "$pkg" >/dev/null 2>&1 || true
    ;;
  *) sed -n 2,9p "$0"; exit 1 ;;
esac
