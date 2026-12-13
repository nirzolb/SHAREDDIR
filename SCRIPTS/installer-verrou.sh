#!/bin/bash
# Pose, ou retire, le verrou des sources des papiers et exposés d'Olivier :
# ~/archives=-OK-CARE/Papers= et ~/archives=-OK-CARE/Exposes= deviennent illisibles pour toute
# session de Claude Code, sauf dans les chantiers qui ont la clé (donner-cle.sh).
#
#   installer-verrou.sh            pose le verrou, ou le remet à jour après une correction
#   installer-verrou.sh --retirer  le retire ; les clés restent, sans effet
#
# Ce qui est fait, et rien d'autre :
#   - garde-sources.py est copié dans ~/.claude/hooks/, où aucun assistant ne peut écrire :
#     la copie de SHAREDDIR, qu'un assistant peut modifier, n'est jamais celle qui tourne ;
#   - dans ~/.claude/settings.json : les deux arbres dans sandbox.filesystem.denyRead (ce qui
#     ferme Bash), l'interdiction d'écrire les clés, le journal et le hook (permissions.deny),
#     et les deux hooks de garde, PreToolUse (ce qui ferme Read, Grep, Edit...) et
#     SessionStart (l'annonce, au début de chaque session, de l'état des sources).
# Une sauvegarde de settings.json est faite à la première pose : settings.json.avant-verrou.
# Les sessions déjà ouvertes ne voient le verrou qu'une fois relancées.
#
# À lancer par Olivier dans son Terminal : un assistant ne peut écrire ni ~/.claude/settings.json
# ni ~/.claude/hooks, et c'est voulu. Le verrou ne vaut que pour Claude Code ; Codex a le sien.
set -euo pipefail

REGLAGES="${VERROU_REGLAGES:-$HOME/.claude/settings.json}"   # VERROU_* : pour les essais
HOOKS="${VERROU_HOOKS:-$HOME/.claude/hooks}"
SOURCE="$(cd "$(dirname "$0")" && pwd)/garde-sources.py"

case "${1:-}" in
  --retirer) ACTION=retirer ;;
  "") ACTION=poser ;;
  *) sed -n '2,/^set -euo/p' "$0" | sed '$d' | sed 's/^# \{0,1\}//'; exit 2 ;;
esac

if [ "$ACTION" = poser ]; then
  /usr/bin/python3 -I -m py_compile "$SOURCE"
  mkdir -p "$HOOKS"
  cp "$SOURCE" "$HOOKS/garde-sources.py.tmp" && mv "$HOOKS/garde-sources.py.tmp" "$HOOKS/garde-sources.py"
  chmod 644 "$HOOKS/garde-sources.py"
  [ -f "$REGLAGES.avant-verrou" ] || cp -p "$REGLAGES" "$REGLAGES.avant-verrou"
fi

/usr/bin/python3 -I - "$ACTION" "$REGLAGES" "$HOOKS/garde-sources.py" <<'EOF'
import json, os, sys
action, p, garde = sys.argv[1:]
d = json.load(open(p, encoding="utf-8"))
ARBRES = ["~/archives=-OK-CARE/Papers=", "~/archives=-OK-CARE/Exposes="]
INTERDITS = ["Edit(~/.claude/cles-sources.txt)", "Edit(~/.claude/garde-sources.log)",
             "Edit(~/.claude/hooks/**)"]
G = '/usr/bin/python3 -I "' + garde.replace(os.path.expanduser("~"), "$HOME", 1) + '"'

fs = d.setdefault("sandbox", {}).setdefault("filesystem", {})
dr = fs.setdefault("denyRead", [])
deny = d.setdefault("permissions", {}).setdefault("deny", [])
h = d.setdefault("hooks", {})
# Toute entrée de garde, y compris celle de l'essai du 13 décembre, part d'abord.
for ev in list(h):
    h[ev] = [e for e in h[ev] if not any("garde-sources.py" in x.get("command", "") for x in e.get("hooks", []))]
if action == "poser":
    dr += [a for a in ARBRES if a not in dr]
    deny += [r for r in INTERDITS if r not in deny]
    h.setdefault("PreToolUse", []).append(
        {"matcher": "Read|Edit|Write|MultiEdit|NotebookEdit|Grep|Glob|Bash",
         "hooks": [{"type": "command", "command": G + " pre", "timeout": 10}]})
    h.setdefault("SessionStart", []).append(
        {"hooks": [{"type": "command", "command": G + " start", "timeout": 10}]})
else:
    fs["denyRead"] = [a for a in dr if a not in ARBRES]
    d["permissions"]["deny"] = [r for r in deny if r not in INTERDITS]
# Ne pas laisser de clés vides derrière soi.
for parent, cle in ((fs, "denyRead"), (d["sandbox"], "filesystem"), (d, "sandbox"),
                    (d["permissions"], "deny"), (d, "permissions")):
    if not parent.get(cle) and cle in parent:
        del parent[cle]
for ev in list(h):
    if not h[ev]:
        del h[ev]
if not h:
    del d["hooks"]
tmp = p + ".tmp-verrou"
with open(tmp, "w", encoding="utf-8") as f:
    json.dump(d, f, ensure_ascii=False, indent=2)
    f.write("\n")
json.load(open(tmp, encoding="utf-8"))
os.replace(tmp, p)
EOF

if [ "$ACTION" = poser ]; then
  echo "Verrou posé dans $REGLAGES : Papers= et Exposes= sont fermés aux sessions sans clé."
  echo "Hook de garde : $HOOKS/garde-sources.py ; sauvegarde des réglages : $REGLAGES.avant-verrou"
  echo "Les sessions déjà ouvertes ne le voient qu'une fois relancées."
  echo "Les clés : $(dirname "$SOURCE")/donner-cle.sh --liste"
else
  echo "Verrou retiré de $REGLAGES. Les clés restent, sans effet ; le hook copié aussi, inutilisé."
fi
