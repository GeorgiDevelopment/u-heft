#!/usr/bin/env bash
# Releases für Google Play und App Store über deren APIs.
#
#   tool/release.sh check                      Zugänge zu beiden Store-APIs prüfen (nur lesend; iOS ohne ASC-Daten übersprungen)
#   tool/release.sh android [Optionen]         prüfen → App Bundle bauen und prüfen → Smoke-Test → Upload → Tag
#       --track internal|alpha|beta            Test-Track (Standard: internal; Produktion in der Play Console)
#       --draft                                nur als Entwurf anlegen statt sofort für Tester freigeben
#       --smoke <gerät>                        Smoke-Test im Release-Build auf <gerät> (deinstalliert dort die App)
#       --no-upload                            Probelauf: alles bis einschließlich Bundle-Prüfung
#   tool/release.sh promote --to alpha|beta [--from internal] [--draft]
#                                              hochgeladene Version in einen weiteren Test-Track übernehmen
#                                              (z. B. interner → geschlossener Test „alpha“), ohne neuen Upload
#   tool/release.sh ios [--no-upload]          prüfen → signierter iOS-Build → TestFlight (interne und externe Tester) → Tag
#   tool/release.sh testflight                 hochgeladenen Build der aktuellen Version den externen Testern freigeben
#   tool/release.sh listing android|ios        nur Store-Eintrag aus fastlane/metadata hochladen
#
# Zugangsdaten: ~/.georgi-development/uheft/release.env (Vorlage tool/release.env.example), Upload-Schlüssel
# für Android in android/key.properties. Das Skript zeigt keine Geheimnisse an.
set -euo pipefail
cd "$(dirname "$0")/.."

usage() { sed -n 2,18p "$0" | sed 's/^# \{0,1\}//'; exit 1; }
step() { printf '\n\033[1m▸ %s\033[0m\n' "$1"; }
die() { echo "✗ $1" >&2; exit 1; }
confirm() {
  [ -t 0 ] || die "$1 – ohne Terminal nicht bestätigbar"
  read -r -p "$1 [j/N] " answer
  [[ "$answer" =~ ^[jJyY]$ ]] || die "Abgebrochen"
}

env_file=${RELEASE_ENV:-$HOME/.georgi-development/uheft/release.env}
if [ -f "$env_file" ]; then
  [ "$(stat -f '%Lp' "$env_file" 2>/dev/null || stat -c '%a' "$env_file")" = 600 ] ||
    echo "⚠ $env_file ist für andere lesbar – chmod 600 empfohlen"
  set -a
  # shellcheck source=/dev/null
  source "$env_file"
  set +a
fi

version=$(sed -nE 's/^version:[[:space:]]*([0-9.]+)\+([0-9]+).*/\1+\2/p' pubspec.yaml)
name=${version%+*}
tag="v$name"

fastlane() {
  [ -f "$env_file" ] || die "Zugangsdaten fehlen: $env_file (Vorlage: tool/release.env.example)"
  bundle config set --local path vendor/bundle >/dev/null
  bundle check >/dev/null 2>&1 || bundle install --quiet
  LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8 FASTLANE_OPT_OUT_USAGE=YES FASTLANE_SKIP_UPDATE_CHECK=1 \
    FASTLANE_HIDE_CHANGELOG=1 bundle exec fastlane "$@"
}

# Sauberer, gepushter Stand von main; Tag v<name> gibt es noch nicht oder er zeigt auf genau diesen Stand
# (zweite Plattform derselben Version).
preflight() {
  [ -z "$(git status --porcelain)" ] || die "Arbeitskopie nicht sauber – erst committen"
  [ "$(git branch --show-current)" = main ] || die "Releases nur von main"
  git fetch -q origin main --tags
  [ "$(git rev-parse HEAD)" = "$(git rev-parse origin/main)" ] || die "main ist nicht auf dem Stand von origin/main"
  if git rev-parse -q --verify "refs/tags/$tag" >/dev/null &&
    [ "$(git rev-list -n1 "$tag")" != "$(git rev-parse HEAD)" ]; then
    die "Tag $tag zeigt auf einen älteren Stand – Version in pubspec.yaml erhöhen"
  fi
}

checks() {
  step "Prüfen ($version)"
  flutter pub get >/dev/null
  dart run tool/store_metadata.dart --check
  tool/check_no_cloud.sh
  dart format --set-exit-if-changed . >/dev/null || die "Formatierung: dart format . ausführen"
  flutter analyze
  flutter test
}

tag_release() {
  step "Tag $tag"
  if git rev-parse -q --verify "refs/tags/$tag" >/dev/null; then
    echo "Tag $tag gibt es schon (gleicher Stand)"
  else
    git tag -a "$tag" -m "Release $version"
    echo "Tag lokal angelegt. Veröffentlichen mit: git push origin $tag"
  fi
}

cmd=${1:-}
[ -n "$cmd" ] || usage
shift

case "$cmd" in
  check)
    step "Google Play Developer API"
    fastlane android check_access
    step "App Store Connect API"
    if [ -z "${ASC_KEY_ID:-}" ] || [ -z "${ASC_ISSUER_ID:-}" ] || [ ! -f "${ASC_KEY_PATH:-}" ]; then
      echo "⚠ übersprungen: ASC_KEY_ID, ASC_ISSUER_ID oder ASC_KEY_PATH fehlt (release.env)"
    else
      fastlane ios check_access
    fi
    ;;

  android)
    track=internal status=completed upload=1 smoke=""
    while [ $# -gt 0 ]; do
      case "$1" in
        --track) track=${2:-}; shift ;;
        --draft) status=draft ;;
        --smoke) smoke=${2:-}; shift ;;
        --no-upload) upload=0 ;;
        *) usage ;;
      esac
      shift
    done
    [[ "$track" =~ ^(internal|alpha|beta)$ ]] || die "Track '$track' nicht erlaubt"
    [ -f android/key.properties ] || die "android/key.properties fehlt (Upload-Schlüssel)"
    [ $upload = 0 ] || preflight
    checks

    step "App Bundle bauen"
    flutter build appbundle --release
    tool/verify_bundle.sh

    step "Smoke-Test der Texterkennung (Release-Build)"
    if [ -n "$smoke" ]; then
      DEVICE=$smoke tool/ocr_bench.sh release
    elif [ $upload = 1 ]; then
      echo "Ohne --smoke: vorher im Emulator 'DEVICE=<gerät> tool/ocr_bench.sh release' ausführen."
      confirm "Smoke-Test für $version bestanden?"
    else
      echo "übersprungen (Probelauf)"
    fi

    if [ $upload = 0 ]; then
      step "Probelauf fertig: build/app/outputs/bundle/release/app-release.aab"
      exit 0
    fi
    step "Upload zu Google Play ($track, $status)"
    PLAY_TRACK=$track PLAY_RELEASE_STATUS=$status fastlane android upload
    tag_release
    ;;

  promote)
    from=internal to="" status=completed
    while [ $# -gt 0 ]; do
      case "$1" in
        --from) from=${2:-}; shift ;;
        --to) to=${2:-}; shift ;;
        --draft) status=draft ;;
        *) usage ;;
      esac
      shift
    done
    [[ "$from" =~ ^(internal|alpha|beta)$ && "$to" =~ ^(internal|alpha|beta)$ && "$from" != "$to" ]] ||
      die "Tracks '$from' → '$to' nicht erlaubt"
    step "Google Play: $version von $from nach $to übernehmen ($status)"
    PLAY_TRACK=$from PLAY_PROMOTE_TO=$to PLAY_RELEASE_STATUS=$status fastlane android promote
    ;;

  ios)
    upload=1
    [ "${1:-}" = --no-upload ] && upload=0
    [ $upload = 0 ] || preflight
    checks

    step "iOS-Build vorbereiten"
    # Signatur übernimmt fastlane (gym) mit IOS_TEAM_ID und dem API-Schlüssel.
    flutter build ios --release --config-only --no-codesign
    if [ $upload = 0 ]; then
      step "Probelauf fertig (signierter Build und Upload nur mit Zugangsdaten)"
      exit 0
    fi
    step "Signieren und zu TestFlight hochladen"
    fastlane ios beta
    tag_release
    ;;

  testflight)
    step "Build $version den externen Testern freigeben"
    fastlane ios testers
    ;;

  listing)
    platform=${1:-}
    [[ "$platform" =~ ^(android|ios)$ ]] || usage
    dart run tool/store_metadata.dart --check
    confirm "Store-Eintrag für $platform aus fastlane/metadata hochladen?"
    fastlane "$platform" listing
    ;;

  *) usage ;;
esac
