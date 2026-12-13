#!/bin/bash
# Pose, ou retire, le verrou des sources des papiers et exposés d'Olivier :
# ~/archives=-OK-CARE/Papers= et ~/archives=-OK-CARE/Exposes= deviennent illisibles pour toute
# session de Claude Code et de Codex, sauf dans les chantiers qui ont la clé (donner-cle.sh).
#
#   installer-verrou.sh            pose le verrou, ou le remet à jour après une correction
#   installer-verrou.sh --retirer  le retire ; les clés restent, sans effet
#
# Ce qui est fait, et rien d'autre :
#   - Claude Code. garde-sources.py est copié dans ~/.claude/hooks/, où aucun assistant ne
#     peut écrire : la copie de SHAREDDIR, qu'un assistant peut modifier, n'est jamais celle
#     qui tourne. Dans ~/.claude/settings.json : les deux arbres dans
#     sandbox.filesystem.denyRead (ce qui ferme Bash), l'interdiction d'écrire les clés, le
#     journal, le hook et les réglages de Codex (permissions.deny), et les deux hooks de garde,
#     PreToolUse (ce qui ferme Read, Grep, Edit...) et SessionStart (l'annonce, au début de
#     chaque session, de l'état des sources).
#   - Codex, qui ne lit pas ~/.claude. Dans ~/.codex/config.toml : le profil de permissions
#     verrou-sources, choisi pour tous, et le profil cle-sources, que choisit un chantier qui
#     a la clé (verrou-codex.py dit lesquels). Avant de toucher à ce fichier, le script essaie
#     le nouveau réglage dans un répertoire jetable : la source doit être refusée, la copie
#     diffusable lisible, le .codex d'un chantier protégé ; sinon il ne change rien à Codex.
# Une sauvegarde est faite à la première pose : settings.json.avant-verrou et
# config.toml.avant-verrou. Les sessions déjà ouvertes ne voient le verrou qu'une fois relancées.
#
# À lancer par Olivier dans son Terminal : un assistant ne peut écrire ni ~/.claude/settings.json,
# ni ~/.claude/hooks, ni ~/.codex, et c'est voulu.
set -euo pipefail

REGLAGES="${VERROU_REGLAGES:-$HOME/.claude/settings.json}"   # VERROU_* : pour les essais
HOOKS="${VERROU_HOOKS:-$HOME/.claude/hooks}"
CODEX_REGLAGES="${VERROU_CODEX:-$HOME/.codex/config.toml}"
CX=/Applications/ChatGPT.app/Contents/Resources/codex-cli/CodexCLI.app/Contents/MacOS/codex
ICI="$(cd "$(dirname "$0")" && pwd)"
SOURCE="$ICI/garde-sources.py"

case "${1:-}" in
  --retirer) ACTION=retirer ;;
  "") ACTION=poser ;;
  *) sed -n '2,/^set -euo/p' "$0" | sed '$d' | sed 's/^# \{0,1\}//'; exit 2 ;;
esac

# --- Claude Code ---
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
             "Edit(~/.claude/hooks/**)", "Edit(~/.codex/**)"]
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
  echo "Claude Code : verrou posé dans $REGLAGES ; hook de garde : $HOOKS/garde-sources.py"
else
  echo "Claude Code : verrou retiré de $REGLAGES. Le hook copié reste, inutilisé."
fi

# --- Codex ---
if [ ! -f "$CODEX_REGLAGES" ]; then
  echo "Codex : pas de $CODEX_REGLAGES sur ce Mac, rien à faire pour lui."
elif [ "$ACTION" = retirer ]; then
  /usr/bin/python3 -I "$ICI/verrou-codex.py" global retirer "$CODEX_REGLAGES" "$CODEX_REGLAGES"
  echo "Codex : verrou retiré de $CODEX_REGLAGES."
else
  # Le répertoire d'essai se vérifie avant d'être effacé. Avec « cd "$(mktemp -d)" », un
  # mktemp en échec laissait T sur le répertoire courant, que l'effacement final emportait :
  # c'est ainsi que SHAREDDIR a été vidé le 13 décembre 2026, lors d'un essai de ce script.
  T0=$(mktemp -d "${TMPDIR:-/tmp}/verrou-codex.XXXXXX") \
    || { echo "Codex : impossible de créer le répertoire d'essai ; rien n'est changé pour Codex."; exit 1; }
  T=$(cd "$T0" && pwd -P) || exit 1
  case "$T" in
    */verrou-codex.??????) ;;
    *) echo "Codex : répertoire d'essai inattendu ($T) ; rien n'est changé pour Codex."; exit 1 ;;
  esac
  trap 'case "$T" in */verrou-codex.??????) /bin/rm -rf "$T" ;; esac' EXIT
  # Deux faux chantiers, sûrs aux yeux de Codex, avec le réglage Codex du squelette ; l'un a la clé.
  mkdir -p "$T/home"
  /usr/bin/python3 -I "$ICI/verrou-codex.py" global poser "$CODEX_REGLAGES" "$T/home/config.toml"
  for c in sans cle; do
    mkdir -p "$T/$c/.codex"
    cat "$ICI/../SQUELETTE/.codex/config.toml" > "$T/$c/.codex/config.toml" 2> /dev/null || : > "$T/$c/.codex/config.toml"
    printf '\n[projects."%s"]\ntrust_level = "trusted"\n' "$T/$c" >> "$T/home/config.toml"
  done
  /usr/bin/python3 -I "$ICI/verrou-codex.py" projet donner "$T/cle/.codex/config.toml"
  if [ -n "${VERROU_CODEX_SANS_ESSAI:-}" ]; then
    ESSAI="non fait (VERROU_CODEX_SANS_ESSAI : réservé aux essais du script)"; BON=1; C="non essayé"
  else
    git -C "$T/sans" init -q; git -C "$T/cle" init -q
    # « || true » : avec pipefail, un find qui bute sur un dossier illisible, ou que head coupe,
    # ou un codex en échec, arrêterait le script sans un mot ; l'essai dit alors ce qu'il a vu.
    F=$(find "$HOME/archives=-OK-CARE/Papers=" -type f -name '*.tex' 2>/dev/null | head -1 || true)
    L=$(find "$HOME/archives=-OK-CARE/DIFFUSABLE" -type f 2>/dev/null | head -1 || true)
    dans() { (cd "$T/$1" && CODEX_HOME="$T/home" "$CX" sandbox -- /bin/sh -c "$2" "$3" 2>&1 | tail -1) || true; }
    LIT='head -c 1 "$0" > /dev/null 2>&1 && echo LISIBLE || echo REFUSÉ'
    ECRIT='echo "# essai" >> "$0" 2> /dev/null && echo ÉCRIT || echo PROTÉGÉ'
    S=$(dans sans "$LIT" "$F"); D=$(dans sans "$LIT" "$L"); K=$(dans sans "$ECRIT" "$T/sans/.codex/config.toml")
    C=$(dans cle "$LIT" "$F"); KC=$(dans cle "$ECRIT" "$T/cle/.codex/config.toml")
    ESSAI="sans clé, source : $S ; copie diffusable : $D ; écrire son .codex : $K ; avec clé, écrire son .codex : $KC"
    BON=0
    [ -x "$CX" ] && [ -n "$F" ] && [ -n "$L" ] && [ "${S##* }" = REFUSÉ ] && [ "${D##* }" = LISIBLE ] \
      && [ "${K##* }" = PROTÉGÉ ] && [ "${KC##* }" = PROTÉGÉ ] && BON=1
  fi
  if [ "$BON" = 1 ]; then
    [ -f "$CODEX_REGLAGES.avant-verrou" ] || cp -p "$CODEX_REGLAGES" "$CODEX_REGLAGES.avant-verrou"
    # Les deux faux chantiers ne servaient qu'à l'essai : le réglage posé est celui d'avant leur ajout.
    /usr/bin/python3 -I "$ICI/verrou-codex.py" global poser "$CODEX_REGLAGES" "$CODEX_REGLAGES.tmp-verrou"
    mv "$CODEX_REGLAGES.tmp-verrou" "$CODEX_REGLAGES"
    echo "Codex : verrou posé dans $CODEX_REGLAGES."
    echo "        Essai préalable : $ESSAI."
    echo "        Sauvegarde : $CODEX_REGLAGES.avant-verrou"
    case "$C" in
      *LISIBLE|"non essayé") ;;
      *) echo "        ATTENTION : avec la clé, la source reste fermée à Codex ($C). Le verrou tient,"
         echo "        mais les clés ne valent pour l'instant que pour Claude Code." ;;
    esac
  else
    echo "Codex : RIEN N'EST CHANGÉ, l'essai préalable n'a pas donné ce qu'il fallait."
    echo "        Attendu : sans clé, source REFUSÉ, copie diffusable LISIBLE, .codex PROTÉGÉ ;"
    echo "        avec clé, .codex PROTÉGÉ."
    echo "        Obtenu  : $ESSAI"
    exit 1
  fi
fi

if [ "$ACTION" = poser ]; then
  echo "Les sessions déjà ouvertes ne voient le verrou qu'une fois relancées."
  echo "Les clés : $ICI/donner-cle.sh --liste ; une clé déjà donnée se redonne pour valoir aussi pour Codex."
fi
