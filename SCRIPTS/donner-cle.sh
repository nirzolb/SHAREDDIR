#!/bin/bash
# Donne, retire ou liste les clés des sources des papiers et exposés d'Olivier,
# ~/archives=-OK-CARE/Papers= et ~/archives=-OK-CARE/Exposes=, que le verrou ferme à toute
# session d'assistant (installer-verrou.sh).
#
#   donner-cle.sh CHANTIER...             donne la clé : ces chantiers liront les deux arbres
#   donner-cle.sh --retirer CHANTIER...   la leur reprend
#   donner-cle.sh --liste                 dit quels chantiers l'ont, et si leur clé est entière
#
# CHANTIER est le chemin de la racine d'un chantier (« . » : le répertoire courant).
#
# Une clé tient en deux pièces : l'entrée sandbox.filesystem.allowRead de
# CHANTIER/.claude/settings.local.json, qui rouvre le bac à sable de Bash, et la ligne du
# chantier dans ~/.claude/cles-sources.txt, sans laquelle le hook de garde refuse tout. Elle
# vaut pour les sessions ouvertes à la racine du chantier après qu'elle est posée : une
# session déjà ouverte se relance.
#
# À lancer par Olivier dans son Terminal. Aucun assistant ne peut écrire ces deux fichiers,
# et c'est voulu : s'il suffisait de demander, un assistant pourrait se donner la clé.
set -euo pipefail

export CLES="${GARDE_CLES:-$HOME/.claude/cles-sources.txt}"
case "${1:-}" in
  --liste) ACTION=liste ;;
  --retirer) ACTION=retirer; shift ;;
  ""|-*) sed -n '2,/^set -euo/p' "$0" | sed '$d' | sed 's/^# \{0,1\}//'; exit 2 ;;
  *) ACTION=donner ;;
esac
[ "$ACTION" = liste ] || [ $# -ge 1 ] || { echo "donner-cle.sh : quel chantier ?"; exit 2; }
[ "$ACTION" = liste ] && set -- ""

for CIBLE in "$@"; do
/usr/bin/python3 -I - "$ACTION" "$CIBLE" <<'EOF'
import datetime, json, os, sys
action, cible = sys.argv[1], sys.argv[2]
H = os.path.expanduser("~")
CLES = os.environ["CLES"]
A = os.environ.get("GARDE_ARCHIVES") or "~/archives=-OK-CARE"  # GARDE_ARCHIVES : pour les essais
ARBRES = [A + "/Papers=", A + "/Exposes="]

def lignes():
    try:
        return [l.rstrip("\n") for l in open(CLES, encoding="utf-8") if l.strip()]
    except OSError:
        return []

def ecrire(p, texte):
    os.makedirs(os.path.dirname(p), exist_ok=True)
    tmp = p + ".tmp-cle"
    with open(tmp, "w", encoding="utf-8") as f:
        f.write(texte)
    os.replace(tmp, p)

def reglages(ch):
    return os.path.join(ch, ".claude", "settings.local.json")

def lire(p):
    try:
        return json.load(open(p, encoding="utf-8"))
    except FileNotFoundError:
        return {}

def a_la_cle(ch):
    """True, False, ou None quand le verrou empêche de le savoir (lancé d'une session sans clé)."""
    try:
        d = lire(reglages(ch))
    except PermissionError:
        return None
    allow = ((d.get("sandbox") or {}).get("filesystem") or {}).get("allowRead") or []
    return all(a in allow for a in ARBRES)

if action == "liste":
    l = [x for x in lignes() if not x.startswith("#")]
    if not l:
        print("Aucun chantier n'a la clé.")
    for x in l:
        ok = a_la_cle(x.split("\t")[0])
        print(("! " if ok is False else "  ") + x.replace("\t", "   depuis le ")
              + {True: "", False: "   (clé incomplète : relancer donner-cle.sh)",
                 None: "   (rangé dans les sources : clé invérifiable d'ici)"}[ok])
    sys.exit(0)

ch = os.path.realpath(os.path.expanduser(cible))
if not os.path.isdir(ch):
    sys.exit("donner-cle.sh : %s n'est pas un dossier." % cible)
if not os.path.isfile(os.path.join(ch, "CHANTIER.md")):
    sys.exit("donner-cle.sh : %s n'a pas de CHANTIER.md ; une clé se donne à la racine d'un chantier." % ch)
p = reglages(ch)
d = lire(p)
fs = d.setdefault("sandbox", {}).setdefault("filesystem", {})
allow = fs.setdefault("allowRead", [])
reste = [x for x in lignes() if x.split("\t")[0] != ch]
if action == "donner":
    for a in ARBRES:
        if a not in allow:
            allow.append(a)
    reste.append("%s\t%s" % (ch, datetime.date.today().isoformat()))
else:
    fs["allowRead"] = [a for a in allow if a not in ARBRES]
    if not fs["allowRead"]:
        del fs["allowRead"]
    if not fs:
        del d["sandbox"]["filesystem"]
    if not d["sandbox"]:
        del d["sandbox"]
if d:
    ecrire(p, json.dumps(d, ensure_ascii=False, indent=2) + "\n")
elif os.path.isfile(p):
    os.remove(p)
entete = ["# Les chantiers qui ont la clé des sources des papiers et exposés. Tenu par",
          "# SHAREDDIR/SCRIPTS/donner-cle.sh, lancé par Olivier ; lu par le hook de garde."]
ecrire(CLES, "\n".join(entete + [x for x in reste if not x.startswith("#")]) + "\n")
nom = os.path.basename(ch)
if action == "donner":
    print("Clé donnée à %s : il lit Papers= et Exposes=." % nom)
    print("Elle vaut pour les sessions ouvertes à sa racine à partir de maintenant ;")
    print("une session déjà ouverte dans ce chantier se relance.")
else:
    print("Clé reprise à %s : ses prochaines sessions ne liront plus les sources." % nom)
EOF
done
