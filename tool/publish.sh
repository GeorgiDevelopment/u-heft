#!/usr/bin/env bash
# Veröffentlicht `main` und Tags bewusst auf GitHub (kein automatischer Mirror).
# Aufruf:  tool/publish.sh [--dry-run]
#   PUBLISH_REMOTE   Name des Remotes (Standard: github)
# Bricht ab, wenn etwas nicht passt – vor dem Push, nie danach.
set -euo pipefail
cd "$(dirname "$0")/.."

remote=${PUBLISH_REMOTE:-github}
dry=""
[ "${1:-}" = "--dry-run" ] && dry="--dry-run"

step() { echo; echo "▸ $1"; }
fail() { echo "✗ $1" >&2; exit 1; }

step "Stand prüfen"
[ "$(git symbolic-ref --short HEAD)" = main ] || fail "Nur von main veröffentlichen."
git diff --quiet && git diff --cached --quiet || fail "Nicht committete Änderungen."
git remote get-url "$remote" >/dev/null 2>&1 || fail "Remote '$remote' fehlt (git remote add $remote git@github.com:GeorgiDevelopment/u-heft.git)."
command -v gitleaks >/dev/null || fail "gitleaks fehlt (brew install gitleaks)."

step "Mit $remote abgleichen"
git fetch --quiet --tags "$remote"
if git rev-parse --verify --quiet "refs/remotes/$remote/main" >/dev/null; then
  git merge-base --is-ancestor "$remote/main" HEAD ||
    fail "$remote/main hat Commits, die hier fehlen (z. B. zusammengeführte Pull Requests): erst 'git pull $remote main'."
  range="$remote/main..HEAD"
else
  range="HEAD"
fi
[ -n "$(git rev-list "$range")" ] || { echo "Nichts Neues für $remote."; }

step "Gesperrte Pfade"
blocked='^(docs/|vorlage/|\.claude/|\.vscode/)|(^|/)(AGENTS|CLAUDE|CONTRIBUTING)\.md$|(^|/)(key\.properties|google-services\.json|GoogleService-Info\.plist)$|\.(jks|keystore|p8|p12|mobileprovision)$|(^|/)\.env$|(^|/)service[-_]account[^/]*\.json$'
if hits=$(git ls-tree -r --name-only HEAD | grep -E "$blocked"); then
  echo "$hits"; fail "Diese Dateien gehören nicht ins öffentliche Repo."
fi
echo "✓ keine"

step "Geheimnisse (gitleaks, Commits $range)"
gitleaks git --no-banner --redact --log-opts="$range" . || fail "gitleaks hat etwas gefunden."

step "App prüfen"
(cd app && flutter analyze && flutter test && tool/check_no_cloud.sh) || fail "Prüfungen in app/ nicht grün."

step "Push nach $remote ${dry:+(Probelauf)}"
git push $dry "$remote" main --follow-tags
echo; echo "✓ Veröffentlicht${dry:+ (Probelauf, nichts geschoben)}."
