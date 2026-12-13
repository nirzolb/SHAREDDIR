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
# Pour Claude Code, une clé tient en deux pièces : l'entrée sandbox.filesystem.allowRead de
# CHANTIER/.claude/settings.local.json, qui rouvre le bac à sable de Bash, et la ligne du
# chantier dans ~/.claude/cles-sources.txt, sans laquelle le hook de garde refuse tout.
# Pour Codex, c'est la ligne default_permissions = "cle-sources" en tête de
# CHANTIER/.codex/config.toml (verrou-codex.py), commitée seule dans le chantier, au nom
# d'Olivier ; Codex ne la lit que dans un chantier qu'il tient pour sûr (il le demande à la
# première ouverture). Une clé vaut pour les sessions ouvertes à la racine du chantier après
# qu'elle est posée : une session déjà ouverte se relance.
#
# À lancer par Olivier dans son Terminal. Aucun assistant ne peut écrire ces fichiers, et
# c'est voulu : s'il suffisait de demander, un assistant pourrait se donner la clé.
set -euo pipefail

export CLES="${GARDE_CLES:-$HOME/.claude/cles-sources.txt}"
export ICI="$(cd "$(dirname "$0")" && pwd)"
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
import datetime, json, os, re, subprocess, sys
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

def codex(ch):
    return os.path.join(ch, ".codex", "config.toml")

def cle_codex(ch):
    try:
        return 'default_permissions = "cle-sources"' in open(codex(ch), encoding="utf-8").read()
    except PermissionError:
        return None
    except OSError:
        return False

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
        ch = x.split("\t")[0]
        ok, cx = a_la_cle(ch), cle_codex(ch)
        print(("! " if False in (ok, cx) else "  ") + x.replace("\t", "   depuis le ")
              + ("   (rangé dans les sources : clé invérifiable d'ici)" if None in (ok, cx) else
                 "   (clé incomplète pour Claude : relancer donner-cle.sh)" if ok is False else
                 "   (pas de clé pour Codex : relancer donner-cle.sh)" if cx is False else ""))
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
# Le registre d'abord : lancé d'une session, son écriture échoue, et rien d'autre n'est écrit.
# Dans l'autre ordre, le chantier aurait gardé une moitié de clé, que le hook prend pour forgée.
entete = ["# Les chantiers qui ont la clé des sources des papiers et exposés. Tenu par",
          "# SHAREDDIR/SCRIPTS/donner-cle.sh, lancé par Olivier ; lu par le hook de garde."]
ecrire(CLES, "\n".join(entete + [x for x in reste if not x.startswith("#")]) + "\n")
if d:
    ecrire(p, json.dumps(d, ensure_ascii=False, indent=2) + "\n")
elif os.path.isfile(p):
    os.remove(p)
nom = os.path.basename(ch)

# Codex : la ligne en tête de .codex/config.toml, commitée seule dans le chantier, sauf si ce
# fichier portait déjà des changements non commités : ceux-là ne sont pas les nôtres.
g = lambda *a: subprocess.run(["git", "-C", ch, *a], capture_output=True, text=True)
racine = g("rev-parse", "--show-toplevel").stdout.strip()
depot = bool(racine) and os.path.realpath(racine) == ch
sale = depot and bool(g("diff", "--quiet", "--", ".codex/config.toml").returncode
                      or g("diff", "--cached", "--quiet", "--", ".codex/config.toml").returncode)
r = subprocess.run(["/usr/bin/python3", "-I", os.path.join(os.environ["ICI"], "verrou-codex.py"),
                    "projet", action, codex(ch)], capture_output=True, text=True)
if r.returncode:
    etat_codex = (r.stderr or r.stdout).strip()
elif not depot:
    etat_codex = "écrite (le chantier n'est pas un dépôt git : rien à commiter)"
elif sale:
    etat_codex = "écrite, PAS COMMITÉE : ce fichier avait déjà des changements non commités"
else:
    g("add", "--", ".codex/config.toml")
    if g("diff", "--cached", "--quiet", "--", ".codex/config.toml").returncode:
        m = "Clé des sources pour Codex" if action == "donner" else "Clé des sources reprise à Codex"
        c = g("commit", "-q", "-m", m, "--", ".codex/config.toml")
        etat_codex = ("commitée dans le chantier (%s)" % g("rev-parse", "--short", "HEAD").stdout.strip()
                      if c.returncode == 0 else "PAS COMMITÉE : " + (c.stderr or c.stdout).strip()[:200])
    else:
        etat_codex = "déjà en place"

def codex_sur():
    """Codex tient-il le chantier pour sûr ? Sinon il ne lit pas son .codex/config.toml."""
    p = os.environ.get("VERROU_CODEX") or os.path.join(H, ".codex", "config.toml")
    try:
        ls = [l.strip() for l in open(p, encoding="utf-8")]
    except OSError:
        return None
    noms = {'[projects."%s"]' % c for c in (ch, os.path.abspath(os.path.expanduser(cible)))}
    for i, l in enumerate(ls):
        if l in noms:
            for m in ls[i + 1:]:
                if m.startswith("["):
                    break
                if re.match(r'trust_level\s*=\s*"trusted"', m):
                    return True
    return False

if action == "donner":
    print("Clé donnée à %s : il lit Papers= et Exposes=, pour Claude Code et pour Codex." % nom)
    print("    Codex : .codex/config.toml, %s." % etat_codex)
    if codex_sur() is False:
        print("    ATTENTION : Codex ne tient pas encore ce chantier pour sûr, et n'y lira pas la clé.")
        print("    À la première ouverture du chantier dans Codex, acceptez de lui faire confiance.")
    print("    La clé vaut pour les sessions ouvertes à sa racine à partir de maintenant ;")
    print("    une session déjà ouverte dans ce chantier se relance.")
else:
    print("Clé reprise à %s : ses prochaines sessions ne liront plus les sources." % nom)
    print("    Codex : .codex/config.toml, %s." % etat_codex)
EOF
done
