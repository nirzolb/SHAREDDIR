#!/bin/bash
# Installe sur le Mac d'Olivier la tâche qui remet chaque matin, à 7 h 30, la copie diffusable
# du catalogue au niveau (copie-diffusable.sh). C'est une tâche du Mac (launchd), hors de
# Claude : elle tourne au nom d'Olivier, sans bac à sable, et peut donc lire les sources que
# le verrou ferme aux assistants. Son journal : ~/Library/Logs/copie-diffusable.log.
#
#   installer-copie-diffusable.sh            installe, ou réinstalle, la tâche
#   installer-copie-diffusable.sh --retirer  la retire
#
# À lancer par Olivier dans son Terminal : un assistant ne peut pas écrire dans
# ~/Library/LaunchAgents, et c'est voulu.
set -euo pipefail

NOM=fr.care.copie-diffusable
PLIST="$HOME/Library/LaunchAgents/$NOM.plist"
SCRIPT="$(cd "$(dirname "$0")" && pwd)/copie-diffusable.sh"
JOURNAL="$HOME/Library/Logs/copie-diffusable.log"
CIBLE="gui/$(id -u)"

case "${1:-}" in
  --retirer)
    launchctl bootout "$CIBLE/$NOM" 2>/dev/null || true
    rm -f "$PLIST"
    echo "Tâche $NOM retirée."
    exit 0 ;;
  "") ;;
  *) sed -n '2,/^set -euo/p' "$0" | sed '$d' | sed 's/^# \{0,1\}//'; exit 2 ;;
esac

[ -x "$SCRIPT" ] || { echo "installer-copie-diffusable.sh : $SCRIPT introuvable."; exit 2; }
mkdir -p "$(dirname "$PLIST")" "$(dirname "$JOURNAL")"
cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>$NOM</string>
  <key>ProgramArguments</key>
  <array><string>/bin/bash</string><string>$SCRIPT</string></array>
  <key>EnvironmentVariables</key>
  <dict><key>PATH</key><string>/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin</string></dict>
  <key>StartCalendarInterval</key>
  <dict><key>Hour</key><integer>7</integer><key>Minute</key><integer>30</integer></dict>
  <key>StandardOutPath</key><string>$JOURNAL</string>
  <key>StandardErrorPath</key><string>$JOURNAL</string>
</dict>
</plist>
EOF
plutil -lint "$PLIST" > /dev/null
launchctl bootout "$CIBLE/$NOM" 2>/dev/null || true
launchctl bootstrap "$CIBLE" "$PLIST"
echo "Tâche $NOM installée : chaque matin à 7 h 30, $SCRIPT"
echo "Journal : $JOURNAL"
echo "Pour l'essayer tout de suite : launchctl kickstart $CIBLE/$NOM ; puis : tail $JOURNAL"
