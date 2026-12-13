#!/bin/bash
# Installe sur le Mac d'Olivier les tâches du matin qui doivent lire ce que le verrou des
# sources ferme aux assistants. Ce sont des tâches du Mac (launchd), hors de Claude : elles
# tournent à son nom, sans bac à sable.
#
#   7 h 20  fr.care.registre-chantiers  etat-chantiers.sh --fetch : le registre des chantiers,
#           y compris ceux rangés dans Papers= et Exposes= ; la tâche Claude de 7 h 39 ne fait
#           plus que le recopier dans Notion
#   7 h 30  fr.care.copie-diffusable    copie-diffusable.sh : la copie diffusable du catalogue
#
# Leurs journaux : ~/Library/Logs/<nom>.log. Un Mac en veille à l'heure dite les lance au réveil.
#
#   installer-taches-mac.sh             installe, ou réinstalle, les deux tâches
#   installer-taches-mac.sh --retirer   les retire
#   installer-taches-mac.sh --essai DIR écrit seulement les fichiers des tâches dans DIR
#
# À lancer par Olivier dans son Terminal : un assistant ne peut pas écrire dans
# ~/Library/LaunchAgents, et c'est voulu.
set -euo pipefail

ICI="$(cd "$(dirname "$0")" && pwd)"
AGENTS="$HOME/Library/LaunchAgents"
CIBLE="gui/$(id -u)"
ESSAI=0
# nom, heure, minute, script, arguments
TACHES=(
  "registre-chantiers 7 20 etat-chantiers.sh --fetch"
  "copie-diffusable 7 30 copie-diffusable.sh"
)

case "${1:-}" in
  --retirer)
    for t in "${TACHES[@]}"; do
      set -- $t; NOM="fr.care.$1"
      launchctl bootout "$CIBLE/$NOM" 2>/dev/null || true
      rm -f "$AGENTS/$NOM.plist"
      echo "Tâche $NOM retirée."
    done
    exit 0 ;;
  --essai) [ -n "${2:-}" ] || { echo "--essai DIR"; exit 2; }; AGENTS="$2"; ESSAI=1 ;;
  "") ;;
  *) sed -n '2,/^set -euo/p' "$0" | sed '$d' | sed 's/^# \{0,1\}//'; exit 2 ;;
esac

mkdir -p "$AGENTS" "$HOME/Library/Logs"
for t in "${TACHES[@]}"; do
  set -- $t
  NOM="fr.care.$1"; HEURE=$2; MINUTE=$3; SCRIPT="$ICI/$4"; shift 4
  JOURNAL="$HOME/Library/Logs/$(basename "$NOM" | sed 's/^fr\.care\.//').log"
  [ -x "$SCRIPT" ] || { echo "installer-taches-mac.sh : $SCRIPT introuvable."; exit 2; }
  ARGS="<string>/bin/bash</string><string>$SCRIPT</string>"
  for a in "$@"; do ARGS="$ARGS<string>$a</string>"; done
  PLIST="$AGENTS/$NOM.plist"
  cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>$NOM</string>
  <key>ProgramArguments</key>
  <array>$ARGS</array>
  <key>EnvironmentVariables</key>
  <dict><key>PATH</key><string>/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin</string></dict>
  <key>StartCalendarInterval</key>
  <dict><key>Hour</key><integer>$HEURE</integer><key>Minute</key><integer>$MINUTE</integer></dict>
  <key>StandardOutPath</key><string>$JOURNAL</string>
  <key>StandardErrorPath</key><string>$JOURNAL</string>
</dict>
</plist>
EOF
  plutil -lint "$PLIST" > /dev/null
  if [ "$ESSAI" = 1 ]; then echo "écrit : $PLIST"; continue; fi
  launchctl bootout "$CIBLE/$NOM" 2>/dev/null || true
  launchctl bootstrap "$CIBLE" "$PLIST"
  printf 'Tâche %s installée : chaque matin à %d h %02d, %s\n' "$NOM" "$HEURE" "$MINUTE" "$SCRIPT $*"
  echo "    journal : $JOURNAL ; pour l'essayer tout de suite : launchctl kickstart $CIBLE/$NOM"
done
