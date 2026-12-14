#!/usr/bin/env bash
# Prüft, dass die App keine Cloud-, Telemetrie- oder Google-Dienste enthält und die
# Android-Release-App Netzwerk nur verschlüsselt nutzt (INTERNET nur für den Familien-Sync).
# Aufruf: app/tool/check_no_cloud.sh   (Exit-Code 1 bei Verstoß)
set -euo pipefail
cd "$(dirname "$0")/.."

fail=0
report() { echo "✗ $1"; fail=1; }
ok() { echo "✓ $1"; }

# 1) Dart-Pakete
forbidden_dart='^  (firebase_[a-z_]*|cloud_[a-z_]*|google_mlkit_[a-z_]*|google_ml_kit|sentry[a-z_]*|[a-z_]*analytics[a-z_]*|[a-z_]*crashlytics[a-z_]*|cunning_document_scanner|flutter_doc_scanner|google_sign_in[a-z_]*|google_mobile_ads|google_fonts|dio|webview_flutter[a-z_]*|flutter_inappwebview[a-z_]*|posthog[a-z_]*|mixpanel[a-z_]*|amplitude[a-z_]*|bugsnag[a-z_]*|datadog[a-z_]*|onesignal[a-z_]*|appsflyer[a-z_]*|adjust_sdk|purchases_flutter|supabase[a-z_]*|grpc):'
if hits=$(grep -E "$forbidden_dart" pubspec.lock); then
  report "Verbotene Dart-Pakete in pubspec.lock:"; echo "$hits"
else
  ok "Dart-Pakete ohne Cloud-/Google-Dienste"
fi

# In einem frischen Klon fehlt der Gradle-Wrapper (von Flutter erzeugt, nicht eingecheckt).
[ -x android/gradlew ] || flutter build apk --config-only >/dev/null || { report "Gradle-Wrapper fehlt"; exit 1; }

# 2) Android-Laufzeitabhängigkeiten (Release)
# Erlaubt: AndroidX, com.google.crypto.tink (lokale Kryptobibliothek von
# flutter_secure_storage) und com.google.zxing:core (QR-Code der Kopplung lesen),
# beide ohne Netzwerkzugriff, sowie reine Build-Hilfen.
forbidden_android='com\.google\.(firebase|mlkit|android\.gms|android\.datatransport|android\.odml)|io\.sentry|com\.crashlytics|com\.facebook|com\.amplitude|com\.mixpanel'
deps=$(cd android && ./gradlew -q :app:dependencies --configuration releaseRuntimeClasspath 2>/dev/null)
if hits=$(echo "$deps" | grep -oE "($forbidden_android)[a-zA-Z0-9.:\-]*" | sort -u) && [ -n "$hits" ]; then
  report "Verbotene Android-Abhängigkeiten:"; echo "$hits"
else
  ok "Android-Abhängigkeiten ohne Firebase/Play Services/ML Kit"
fi

# 3) Android-Release-Manifest: Netzwerk nur verschlüsselt, kein Netzwerkstatus
(cd android && ./gradlew -q :app:processReleaseMainManifest >/dev/null 2>&1)
# Genau die Ausgabe dieser Task – andere merged_manifest*-Ordner können veraltet sein.
manifest=build/app/intermediates/merged_manifest/release/processReleaseMainManifest/AndroidManifest.xml
[ -f "$manifest" ] || manifest=""
if [ -z "$manifest" ]; then
  report "Zusammengeführtes Release-Manifest nicht gefunden"
elif grep -qE 'permission\.ACCESS_NETWORK_STATE"' "$manifest"; then
  report "Release-Manifest fragt den Netzwerkstatus ab ($manifest)"
elif ! grep -q 'android:usesCleartextTraffic="false"' "$manifest" ||
  ! grep -q 'android:networkSecurityConfig=' "$manifest" ||
  ! grep -q 'cleartextTrafficPermitted="false"' android/app/src/main/res/xml/network_security_config.xml; then
  report "Release-Manifest: Klartext-Verbindungen müssen verboten sein (network_security_config)"
else
  ok "Release-Manifest: Netzwerk nur verschlüsselt, kein Netzwerkstatus"
fi
# Keine App-Daten in Googles Cloud-Backup oder in die Gerät-zu-Gerät-Übertragung
if [ -n "$manifest" ]; then
  if grep -q 'android:allowBackup="false"' "$manifest" && grep -q 'android:dataExtractionRules=' "$manifest" &&
    grep -q 'android:fullBackupContent="false"' "$manifest"; then
    ok "Release-Manifest schließt System-Backups aus"
  else
    report "Release-Manifest: allowBackup=false, fullBackupContent=false und dataExtractionRules nötig"
  fi
  rules=android/app/src/main/res/xml/data_extraction_rules.xml
  if [ -f "$rules" ] && grep -q '<cloud-backup>' "$rules" && grep -q '<device-transfer>' "$rules"; then
    ok "Backup-Regeln schließen Cloud-Backup und Geräteübertragung aus"
  else
    report "$rules fehlt oder ist unvollständig"
  fi
fi

# Keine Deep Links (Sicherheitsaudit B4): Andere Apps sollen keine Startroute vorgeben können.
if [ -n "$manifest" ]; then
  if grep -A1 -E 'flutter_deeplinking_enabled' "$manifest" | grep -q 'android:value="false"'; then
    ok "Release-Manifest: Flutter-Deep-Links aus"
  else
    report "Release-Manifest: flutter_deeplinking_enabled muss false sein"
  fi
fi

# 4) iOS: Deep Links aus, keine Ausnahmen von App Transport Security
plist=ios/Runner/Info.plist
if ! /usr/libexec/PlistBuddy -c 'Print :FlutterDeepLinkingEnabled' "$plist" 2>/dev/null | grep -q false; then
  report "$plist: FlutterDeepLinkingEnabled muss false sein"
elif grep -q 'NSAppTransportSecurity' "$plist"; then
  report "$plist enthält NSAppTransportSecurity-Ausnahmen"
else
  ok "iOS: Deep Links aus, keine ATS-Ausnahmen"
fi

# 5) iOS: CocoaPods und Swift-Paket-Plugins
forbidden_ios='Firebase|Google|MLKit|GTM|Sentry|Crashlytics|nanopb|PromisesObjC'
ios_sources="ios/Podfile.lock ios/Flutter/ephemeral/Packages/FlutterGeneratedPluginSwiftPackage/Package.swift"
if hits=$(cat $ios_sources 2>/dev/null | grep -oE "($forbidden_ios)[A-Za-z_]*" | sort -u) && [ -n "$hits" ]; then
  report "Verbotene iOS-Abhängigkeiten:"; echo "$hits"
else
  ok "iOS-Abhängigkeiten ohne Google-/Cloud-SDKs"
fi

exit $fail
