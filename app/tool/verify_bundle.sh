#!/usr/bin/env bash
# Prüft das Release-App-Bundle vor dem Upload zu Google Play.
# Aufruf: tool/verify_bundle.sh [pfad/zur/app-release.aab]   (Exit-Code 1 bei Verstoß)
set -euo pipefail
cd "$(dirname "$0")/.."
aab=${1:-build/app/outputs/bundle/release/app-release.aab}
# Upload-Schlüssel – mit anderem Schlüssel lehnt Google Play den Upload ab.
upload_cert="05:C4:E7:FC:30:36:1A:29:67:5B:74:8D:3A:8E:9E:EC:A2:6D:AE:CD:D3:2D:26:4B:A6:C2:CA:39:AC:E5:14:42"

fail=0
report() { echo "✗ $1"; fail=1; }
ok() { echo "✓ $1"; }

[ -f "$aab" ] || { echo "✗ $aab nicht gefunden"; exit 1; }

cert=$(keytool -printcert -jarfile "$aab" 2>/dev/null | grep -oE 'SHA256: [0-9A-F:]+' | head -1 | cut -d' ' -f2 || true)
if [ "$cert" = "$upload_cert" ]; then ok "Mit Upload-Schlüssel signiert"; else report "Falsche Signatur: ${cert:-keine}"; fi

# R8 darf per JNI genutzte Klassen der ONNX Runtime nicht entfernen (Absturz beim Scannen in 0.2.0).
# grep ohne -q: bei vorzeitigem Abbruch bekäme unzip SIGPIPE und pipefail ein falsches Ergebnis.
if [ "$(unzip -p "$aab" 'base/dex/*.dex' | LC_ALL=C grep -ac 'Lai/onnxruntime/TensorInfo;')" -gt 0 ]; then
  ok "ONNX-Runtime-Klassen vorhanden (Keep-Regeln greifen)"
else
  report "ai.onnxruntime.TensorInfo fehlt im Bundle – proguard-rules.pro prüfen"
fi

# INTERNET braucht der Familien-Sync im lokalen Netz; den Netzwerkstatus fragt die App nie ab.
if [ "$(unzip -p "$aab" base/manifest/AndroidManifest.xml | LC_ALL=C grep -acE 'permission\.ACCESS_NETWORK_STATE')" -gt 0 ]; then
  report "Manifest fragt den Netzwerkstatus ab"
else
  ok "Manifest ohne ACCESS_NETWORK_STATE"
fi

for model in assets/ocr/det.onnx assets/ocr/rec.onnx assets/ocr/dict.txt; do
  unzip -l "$aab" "base/$model" >/dev/null 2>&1 || report "OCR-Modell fehlt: $model"
done
[ $fail = 0 ] && ok "OCR-Modelle enthalten"

exit $fail
