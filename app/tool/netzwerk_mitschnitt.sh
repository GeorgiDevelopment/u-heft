#!/usr/bin/env bash
# Netzwerkmitschnitt der Release-App auf echten Geräten (Sicherheitsaudit E1): Die App darf nur mit dem gekoppelten
# Handy im lokalen Netz sprechen (TCP, Gerätesuche per mDNS) – keine DNS-Anfragen, keine öffentlichen Adressen.
#
#   tool/netzwerk_mitschnitt.sh ios-start [UDID]   iPhone per Kabel: virtuelle Schnittstelle rvi0 + tcpdump (sudo)
#   tool/netzwerk_mitschnitt.sh ios-stop           Mitschnitt beenden, Schnittstelle entfernen, auswerten
#   tool/netzwerk_mitschnitt.sh auswerten DATEI [PROZESS]
#        Wertet einen Mitschnitt aus. iOS: nur Pakete des Prozesses (Standard „Runner“). Android: PCAPdroid mit
#        Ziel-App U-Heft, dann Verbindungen als CSV exportieren (*.csv, wertet nur U-Heft aus) oder als PCAP speichern.
#
# Exit-Code 1, wenn die App öffentliche Adressen oder DNS benutzt hat.
set -euo pipefail

dir=${MITSCHNITT_DIR:-$HOME/Desktop/uheft-mitschnitt}
pidfile="$dir/tcpdump.pid"
udidfile="$dir/udid"

# Private, Link-Local- und Multicast-Adressen (IPv4 und IPv6).
private='^(10\.|192\.168\.|172\.(1[6-9]|2[0-9]|3[01])\.|169\.254\.|127\.|224\.|239\.|255\.255\.255\.255|0\.0\.0\.0|fe80:|fc|fd|ff0|::1$)'

# Verbindungsliste von PCAPdroid (Verbindungen → Als CSV exportieren): nur Zeilen der App auswerten.
auswerten_csv() {
  local file=$1 pkg=${2:-de.georgidevelopment.uheft}
  local rows
  rows=$(awk -F, -v pkg="$pkg" 'NR > 1 && $8 == pkg { print $4 " " $5 " " $9 }' "$file")
  echo "Verbindungen von $pkg: $(printf '%s' "$rows" | grep -c . || true)"
  [ -n "$rows" ] || { echo "✓ Keine Verbindungen der App"; return 0; }
  printf '%s\n' "$rows" | sort | uniq -c | sed 's/^/  /'
  local fail=0 public
  public=$(printf '%s\n' "$rows" | awk '{ print $1 }' | grep -vE "$private" | sort -u || true)
  if [ -n "$public" ]; then echo "✗ Öffentliche Adressen:"; printf '  %s\n' $public; fail=1; fi
  if printf '%s\n' "$rows" | awk '$2 == 53' | grep -q .; then echo "✗ DNS-Anfragen der App"; fail=1; fi
  [ $fail -eq 0 ] && echo "✓ Nur lokale Gegenstellen, kein DNS"
  return $fail
}

auswerten() {
  local file=$1 proc=${2:-}
  [ -f "$file" ] || { echo "Datei fehlt: $file" >&2; exit 2; }
  case $file in *.csv) auswerten_csv "$file" "$proc"; return ;; esac
  local lines
  if [ -n "$proc" ]; then
    # macOS-tcpdump zeigt mit -k die Metadaten der Paketquelle (pktap), u. a. „proc NAME:PID“.
    local all
    all=$(tcpdump -r "$file" -nn -k NP 2>/dev/null || true)
    if ! printf '%s' "$all" | grep -q 'proc '; then
      echo "✗ Mitschnitt ohne Prozessangaben – Zuordnung zur App unmöglich (mit -k aufnehmen)" >&2
      exit 2
    fi
    lines=$(printf '%s\n' "$all" | grep -E "proc $proc:" || true)
  else
    lines=$(tcpdump -r "$file" -nn 2>/dev/null || true)
  fi
  local count
  count=$(printf '%s' "$lines" | grep -c . || true)
  echo "Pakete${proc:+ von $proc}: $count"
  [ "$count" -gt 0 ] || { echo "✓ Keine Pakete der App im Mitschnitt"; return 0; }

  # Adressen aus „A.B.C.D.PORT > E.F.G.H.PORT“ (IPv4) bzw. „ADR.PORT > ADR.PORT“ (IPv6).
  local addrs
  addrs=$(printf '%s\n' "$lines" | grep -oE '(IP6? )[^ ]+ > [^ :]+' | sed -E 's/^IP6? //; s/ > /\n/' |
    sed -E 's/\.[0-9a-z-]+$//' | sort -u)
  echo "Gegenstellen:"; printf '  %s\n' $addrs

  local fail=0 public dns
  public=$(printf '%s\n' $addrs | grep -vE "$private" || true)
  if [ -n "$public" ]; then echo "✗ Öffentliche Adressen:"; printf '  %s\n' $public; fail=1; fi
  # mDNS (Port 5353) gehört zur Gerätesuche des Familien-Syncs (`_uheft._tcp`) und bleibt im lokalen Netz;
  # klassisches DNS (Port 53) hieße, die App löst Namen im Internet auf.
  dns=$(printf '%s\n' "$lines" | grep -E '\.53[ :]' || true)
  if [ -n "$dns" ]; then echo "✗ DNS-Anfragen der App:"; printf '%s\n' "$dns" | head -5; fail=1; fi
  local mdns
  mdns=$(printf '%s\n' "$lines" | grep -cE '\.5353[ :]' || true)
  [ "$mdns" -gt 0 ] && echo "  davon mDNS (Gerätesuche im lokalen Netz): $mdns"
  [ $fail -eq 0 ] && echo "✓ Nur lokale Gegenstellen, kein DNS"
  return $fail
}

case ${1:-} in
  ios-start)
    mkdir -p "$dir"
    udid=${2:-$(xcrun xctrace list devices 2>/dev/null | sed -n '/== Devices ==/,/== Simulators ==/p' |
      grep -E 'iPhone|iPad' | grep -oE '\(([0-9A-F]{8}-[0-9A-F]{16}|[0-9a-f]{40})\)$' | tr -d '()' | head -1)}
    [ -n "$udid" ] || { echo "Kein iPhone per Kabel gefunden (entsperren, „Vertrauen“ bestätigen)" >&2; exit 2; }
    echo "$udid" > "$udidfile"
    sudo rvictl -s "$udid"
    file="$dir/ios-$(date +%Y%m%d-%H%M%S).pcapng"
    sudo tcpdump -i rvi0 -k NP -P -w "$file" >/dev/null 2>&1 &
    echo $! > "$pidfile"
    echo "Mitschnitt läuft: $file"
    echo "Jetzt die Abläufe auf dem iPhone durchgehen, danach: tool/netzwerk_mitschnitt.sh ios-stop"
    ;;
  ios-stop)
    [ -f "$pidfile" ] && sudo kill "$(cat "$pidfile")" 2>/dev/null || true
    sleep 1
    [ -f "$udidfile" ] && sudo rvictl -x "$(cat "$udidfile")" || true
    rm -f "$pidfile" "$udidfile"
    file=$(ls -t "$dir"/ios-*.pcapng | head -1)
    sudo chown "$(id -u)" "$file"
    auswerten "$file" Runner
    ;;
  auswerten)
    auswerten "${2:?Datei fehlt}" "${3:-}"
    ;;
  *)
    sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'
    exit 2
    ;;
esac
