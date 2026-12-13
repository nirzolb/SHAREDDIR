#!/bin/bash
# Ouvre un chantier (Olivier Bournez et ses assistants) à partir de SHAREDDIR/SQUELETTE : un
# document LaTeX, ou, avec le type gestion, des notes et des scripts.
#
#   nouveau-chantier.sh cours|expose|doc|article|gestion NOM [--projet DIR] [--classe lipics|lncs|acm|generic] [--sans-github] [--dir BASE] [--sans-lien] [--dest FINALISE] [--doc DOC] [--parent NOM|--sans-parent] [--no-git] [--no-make]
#
#   Le plus simple, depuis un répertoire de projet (un terminal, Claude Code ou Codex lancé là) :
#       nouveau-chantier.sh expose MON-EXPOSE --projet .
#   donne, côte à côte, le chantier ./CARE-CHANTIER-MON-EXPOSE et son finalisé ./MON-EXPOSE.
#
#   NOM     : le nom du chantier ; le préfixe CARE-CHANTIER- est ajouté s'il manque (un nom
#             qui commence déjà par CARE- est pris tel quel)
#   cours   : modèle cours-minimal.tex (+ entete-cours.tex, fin-cours.tex)
#   expose  : modèle expose-minimal.tex
#   doc     : modèle tex-minimal.tex
#   article : modèle article-<classe>-minimal.tex (défaut lipics), importe CONVENTIONS-ARTICLES.md
#             et la fiche STYLE-ANGLAIS.md
#   gestion : pour tenir une affaire de la machine ou de la vie courante, sans LaTeX ni
#             finalisé : document principal NOM.md (modèle gestion-minimal.md), relevés
#             datés dans releves/, code dans scripts/ ; make y vérifie la syntaxe des
#             scripts au lieu de compiler. --dest est refusé, --projet ne crée pas de
#             finalisé.
#   --projet DIR    range le chantier dans le répertoire de projet DIR (« . » : le répertoire
#                   courant), et son finalisé à côté de lui : DIR/NOM sans le préfixe, créé au
#                   besoin, écrit dans Makefile.local (DEST). Le chantier reçoit un lien dans
#                   l'annuaire. Exclut --dir ; --dest désigne un autre finalisé.
#                   Côte à côte, jamais l'un dans l'autre : un chantier rangé dans son
#                   finalisé partirait avec toute copie de celui-ci, make publier MIRROR=1
#                   effacerait ses sources et make importer le recopierait en lui-même ;
#                   le script refuse. [24 novembre 2026]
#   --classe C      pour un article : lipics (défaut), lncs, acm ou generic
#   --sans-github   pas de copie sur GitHub. Par défaut, le script crée avec gh le dépôt
#                   privé NOM, y pousse le premier commit et vérifie que le chantier le déclare
#                   et que sa branche le suit : sans dépôt distant, un chantier n'existe que sur
#                   ce disque. Si gh manque ou échoue, le chantier est créé quand même, et la
#                   fin de la sortie dit quoi taper ; lancé par un assistant, le script lui fait
#                   demander à Olivier un make sha dans son propre terminal. --github,
#                   l'ancienne option, est accepté et ne change rien. [13 décembre 2026]
#   --dir BASE      répertoire où ranger le chantier, créé au besoin (défaut : l'annuaire,
#                   $CHANTIERS_DIR ou /Users/bournez/00-CHANTIERS-CARE). Rangé ailleurs, le
#                   chantier reçoit un lien symbolique dans l'annuaire : c'est là que le
#                   registre le cherche. Le déplacer plus tard : deplacer-chantier.sh
#   --sans-lien     pas de lien dans l'annuaire (un essai ; --no-git n'en pose pas non plus)
#   --dest FINALISE chemin du répertoire finalisé, écrit dans Makefile.local
#   --doc DOC       nom du document principal, DOC.tex et DOC.pdf, ou DOC.md pour gestion ;
#                   défaut : NOM sans le préfixe CARE-CHANTIER-, pour que les documents des
#                   chantiers se distinguent
#   --parent NOM    chantier dont celui-ci est né, écrit dans sa fiche CHANTIER.md ; défaut :
#                   le chantier où se trouve le répertoire courant, s'il y en a un
#   --sans-parent   ne pas déduire de parent : le chantier est une racine
#   --cle           donne au chantier la clé des sources des papiers et exposés,
#                   ~/archives=-OK-CARE/Papers= et Exposes=, que le verrou ferme aux sessions
#                   (donner-cle.sh). Seulement depuis le terminal d'Olivier : lancé par un
#                   assistant, le script dit quoi taper. Indispensable à un chantier rangé
#                   dans ces archives : sans clé, aucune session n'y lit ses propres fichiers
#   --no-git        ne pas initialiser git (pour un essai)
#   --no-make       ne pas lancer make deps / make à la fin
#
#   Un essai se fait avec --no-git, ou avec --sans-lien --sans-github : sans ces options, il
#   laisserait un lien dans l'annuaire et un vrai dépôt sur GitHub.
#
# Le script doit rester dans SHAREDDIR/SCRIPTS : il en déduit l'emplacement de SQUELETTE,
# LATEX-EXEMPLES, et écrit SHAREDDIR_LOCAL dans le Makefile.local du chantier.
set -euo pipefail

# L'aide : l'en-tête, jusqu'à la remarque sur l'emplacement du script.
usage() { awk 'NR==1{next} /^# Le script doit rester/{exit} /^#/{sub(/^# ?/,""); print; next} {exit}' "$0"; exit 1; }
[ $# -ge 2 ] || usage
TYPE=$1; NOM=$2; shift 2
ANNUAIRE="${CHANTIERS_DIR:-/Users/bournez/00-CHANTIERS-CARE}"
BASE="$ANNUAIRE"
GITHUB=1; DOGIT=1; DOMAKE=1; DEST=""; CLASSE=lipics; DOC=""; PARENT=""; SANSPARENT=0; LIEN=1
PROJET=""; DIRDONNE=0; CLE=0
while [ $# -gt 0 ]; do
  case "$1" in
    --github)  ;;      # l'ancienne option : la copie est désormais le défaut
    --sans-github) GITHUB=0 ;;
    --projet)  PROJET="$2"; shift ;;
    --dir)     BASE="$2"; DIRDONNE=1; shift ;;
    --sans-lien) LIEN=0 ;;
    --dest)    DEST="$2"; shift ;;
    --doc)     DOC="$2"; shift ;;
    --classe)  CLASSE="$2"; shift ;;
    --parent)  PARENT="$2"; shift ;;
    --sans-parent) SANSPARENT=1 ;;
    --no-git)  DOGIT=0 ;;
    --no-make) DOMAKE=0 ;;
    --cle)     CLE=1 ;;
    *) echo "option inconnue : $1"; usage ;;
  esac
  shift
done
# Deux familles de chantiers : LaTeX (cours, expose, doc, article), et gestion, fait de notes
# et de scripts, sans document à compiler ni finalisé. [13 décembre 2026]
FAMILLE=LATEX; EXT=tex
case "$TYPE" in
  cours)  MODELE=cours-minimal ;;
  expose) MODELE=expose-minimal ;;
  doc)    MODELE=tex-minimal ;;
  article)
    case "$CLASSE" in lipics|lncs|acm|generic) MODELE=article-$CLASSE-minimal ;; *) echo "classe inconnue : $CLASSE (lipics, lncs, acm, generic)"; exit 1 ;; esac ;;
  gestion) MODELE=gestion-minimal; FAMILLE=GESTION; EXT=md ;;
  *) echo "type inconnu : $TYPE (cours, expose, doc, article ou gestion)"; usage ;;
esac
if [ "$FAMILLE" = GESTION ] && [ -n "$DEST" ]; then echo "--dest : un chantier de gestion n'a pas de finalisé"; exit 1; fi
case "$NOM" in *[!A-Za-z0-9._-]*|"") echo "NOM : lettres, chiffres, . _ - seulement"; exit 1 ;; esac
# Le préfixe se met tout seul : « ENS-LYON » donne CARE-CHANTIER-ENS-LYON. Un nom en CARE-
# (CARE-ET-PROGRAMMATION) reste tel quel. [24 novembre 2026]
case "$NOM" in CARE-*) ;; *) NOM="CARE-CHANTIER-$NOM" ;; esac
if [ -n "$PROJET" ]; then
  [ "$DIRDONNE" = 0 ] || { echo "--projet et --dir s'excluent : --projet range déjà le chantier dans le projet"; exit 1; }
  [ -d "$PROJET" ] || { echo "--projet : $PROJET n'existe pas (créer d'abord le répertoire du projet)"; exit 1; }
  BASE="$PROJET"
fi
# Le document principal porte le nom du chantier sans le préfixe CARE-CHANTIER- (et non main) :
# des PDF tous appelés main.pdf ne se distinguent pas. [2 octobre 2026]
[ -n "$DOC" ] || DOC="${NOM#CARE-CHANTIER-}"
case "$DOC" in *[!A-Za-z0-9._-]*|"") echo "DOC : lettres, chiffres, . _ - seulement"; exit 1 ;; esac

SD=$(cd "$(dirname "$0")/.." && pwd -P)
SQ="$SD/SQUELETTE"; EX="$SD/LATEX-EXEMPLES"
[ -d "$SQ" ] && [ -d "$EX" ] || { echo "SQUELETTE ou LATEX-EXEMPLES introuvable à côté de $0"; exit 1; }
[ -f "$EX/$MODELE.$EXT" ] || { echo "modèle $EX/$MODELE.$EXT introuvable"; exit 1; }
mkdir -p "$BASE"; BASE=$(cd "$BASE" && pwd -P)
CH="$BASE/$NOM"
[ -e "$CH" ] && { echo "$CH existe déjà"; exit 1; }
# Le finalisé : celui du projet, à côté du chantier, sauf --dest. Écrit en chemin absolu dans
# Makefile.local, où un chemin relatif se lirait depuis le chantier. Un chantier de gestion
# n'en a pas : --projet le range seulement.
FINAL_CREE=0
if [ -n "$PROJET" ] && [ -z "$DEST" ] && [ "$FAMILLE" = LATEX ]; then
  F="${NOM#CARE-CHANTIER-}"
  case "$F" in CARE-*) echo "--projet : pas de nom de finalisé tiré de $NOM ; le donner par --dest"; exit 1 ;; esac
  DEST="$BASE/$F"; [ -d "$DEST" ] || FINAL_CREE=1
fi
if [ -n "$DEST" ]; then
  if [ -d "$DEST" ]; then DEST=$(cd "$DEST" && pwd -P)
  elif [ -d "$(dirname "$DEST")" ]; then DEST="$(cd "$(dirname "$DEST")" && pwd -P)/$(basename "$DEST")"
  fi
  case "$DEST" in /*) ;; *) echo "--dest : $DEST introuvable (son répertoire parent doit exister)"; exit 1 ;; esac
  # Côte à côte, jamais l'un dans l'autre (voir --projet). [24 novembre 2026]
  case "$CH/" in "$DEST"/*) echo "Le chantier serait rangé dans son finalisé $DEST : il partirait avec toute copie du"
    echo "finalisé, make publier MIRROR=1 effacerait ses sources, make importer le recopierait en lui-même."
    echo "Les ranger côte à côte : --projet \"$DEST\" met le chantier et le finalisé dans ce répertoire."; exit 1 ;; esac
  case "$DEST/" in "$CH"/*) echo "Le finalisé $DEST serait dans le chantier : le mettre à côté."; exit 1 ;; esac
fi
# Hors de l'annuaire, le chantier y aura un lien, pour que le registre le trouve.
POSER=""
if [ "$LIEN" = 1 ] && [ "$DOGIT" = 1 ] && [ -d "$ANNUAIRE" ]; then
  A=$(cd "$ANNUAIRE" && pwd -P)
  case "$CH/" in "$A"/*) ;; *) POSER="$A/$NOM" ;; esac
fi
if [ -n "$POSER" ] && { [ -e "$POSER" ] || [ -L "$POSER" ]; }; then echo "$POSER existe déjà dans l'annuaire"; exit 1; fi

# Le parent : le chantier dont celui-ci est né. Par défaut, celui où se trouve le répertoire
# courant, reconnu à sa fiche ou à son mode d'emploi ; depuis un poste (worktree), on remonte
# au dépôt. SHAREDDIR, d'où l'on lance souvent ce script, n'est le parent de personne.
if [ -n "$PARENT" ] && [ "$SANSPARENT" = 1 ]; then echo "--parent et --sans-parent s'excluent"; exit 1; fi
DEDUIT=""
if [ -z "$PARENT" ] && [ "$SANSPARENT" = 0 ]; then
  T=$(git worktree list --porcelain 2>/dev/null | sed -n '1s/^worktree //p' || true)
  if [ -n "$T" ] && [ "$(cd "$T" && pwd -P)" != "$SD" ] \
     && { [ -f "$T/CHANTIER.md" ] || [ -f "$T/=LISEZ-MOI-SUR-CE-CHANTIER.md" ]; }; then
    PARENT=$(basename "$T"); DEDUIT=" (déduit du répertoire courant ; --sans-parent pour une racine)"
  fi
fi
case "$PARENT" in *[!A-Za-z0-9._=-]*) echo "--parent : un nom de chantier"; exit 1 ;; esac
[ -n "$PARENT" ] || PARENT=aucun
DATE=$(date +%Y-%m-%d)

mkdir -p "$CH"
[ "$FINAL_CREE" = 0 ] || mkdir -p "$DEST"
cp -R "$SQ/." "$CH/"
cp "$EX/$MODELE.$EXT" "$CH/$DOC.$EXT"
if [ "$TYPE" = cours ]; then cp "$EX/entete-cours.tex" "$EX/fin-cours.tex" "$CH/"; fi
# Les blocs du squelette. Une ligne seule __SI_LATEX__ ou __SI_GESTION__ ouvre un passage propre
# à cette famille, __SINON__ passe à la variante de l'autre, __FIN_SI__ ferme le bloc. On garde
# la variante de la famille du chantier et on retire les marques : les règles communes
# n'existent ainsi qu'en un exemplaire, deux squelettes divergeraient en silence. Un bloc mal
# formé arrête tout. [13 décembre 2026]
{ grep -rlIE '^__(SI_[A-Z]+|SINON|FIN_SI)__$' "$CH" || true; } | while IFS= read -r f; do
  FAMILLE="$FAMILLE" perl -ni -e '
    if (/^__SI_([A-Z]+)__$/) { die "bloc ouvert dans un bloc, ligne $.\n" if $dans; ($dans, $garde) = (1, $1 eq $ENV{FAMILLE}); next }
    if (/^__SINON__$/) { die "__SINON__ hors bloc, ligne $.\n" unless $dans; $garde = !$garde; next }
    if (/^__FIN_SI__$/) { die "__FIN_SI__ hors bloc, ligne $.\n" unless $dans; $dans = 0; next }
    print if !$dans || $garde;
    END { if ($dans) { print STDERR "bloc non fermé\n"; $? = 1 } }' "$f" \
    || { echo "squelette : bloc mal formé dans ${f#"$CH"/}"; exit 1; }
done
if [ "$FAMILLE" = GESTION ]; then
  # Ni figures ni finalisé : pas de garde-fou de finalisé (hooks/), pas de liste de ce qui n'y
  # part pas (.publier-exclude). À la place, les relevés datés et le code.
  rm -r "$CH/hooks" "$CH/figures"
  rm "$CH/.publier-exclude"
  mkdir "$CH/releves" "$CH/scripts"
  : > "$CH/releves/.gitkeep"
  : > "$CH/scripts/.gitkeep"
fi
# Les conventions à lire : importées par CLAUDE.md pour Claude Code, nommées dans AGENTS.md
# pour les assistants qui ne suivent pas les imports.
CONVENTIONS='`lib/SHAREDDIR/CONVENTIONS-LATEX.md`'
if [ "$TYPE" = article ]; then
  # Un article s'écrit en anglais : la fiche de style est là dès le premier message.
  perl -0pi -e 's/(\@lib\/SHAREDDIR\/CONVENTIONS-LATEX\.md\n)/$1\@lib\/SHAREDDIR\/CONVENTIONS-ARTICLES.md\n\@lib\/SHAREDDIR\/STYLE-ANGLAIS.md\n/' "$CH/CLAUDE.md"
  CONVENTIONS="$CONVENTIONS, "'`lib/SHAREDDIR/CONVENTIONS-ARTICLES.md`'" et, pour l'anglais, "'`lib/SHAREDDIR/STYLE-ANGLAIS.md`'
fi

# \FIGCOMMONS redéfinissable avant \input{macros} : ligne insérée avant la première commande TeX
# (un chantier de gestion n'a pas de document TeX)
[ "$FAMILLE" = GESTION ] || perl -0pi -e 's/^(\\)/\\IfFileExists{figcommons-local.tex}{\\input{figcommons-local}}{}\n$1/m' "$CH/$DOC.tex"

# Trous du squelette : .publier-exclude pour un chantier LaTeX, le document lui-même pour un
# chantier de gestion, dont le modèle porte __DOC__.
if [ "$FAMILLE" = LATEX ]; then TROUS="$CH/.publier-exclude"; else TROUS="$CH/$DOC.$EXT"; fi
NOM="$NOM" TYPE="$TYPE" MODELE="$MODELE" DATE="$DATE" DOC="$DOC" PARENT="$PARENT" CONVENTIONS="$CONVENTIONS" \
  perl -pi -e 's/__NOM__/$ENV{NOM}/g; s/__TYPE__/$ENV{TYPE}/g; s/__MODELE__/$ENV{MODELE}/g; s/__DATE__/$ENV{DATE}/g; s/__DOC__/$ENV{DOC}/g; s/__PARENT__/$ENV{PARENT}/g; s/__CONVENTIONS__/$ENV{CONVENTIONS}/g; s/__NOTES_SPECIFIQUES__/(à compléter)/g' \
  "$CH/AGENTS.md" "$CH/CLAUDE.md" "$CH/NOTES.md" "$CH/=LISEZ-MOI-SUR-CE-CHANTIER.md" "$CH/CHANTIER.md" "$TROUS"
DOC="$DOC" perl -pi -e 's/^MAIN \?= main$/MAIN ?= $ENV{DOC}/' "$CH/Makefile"

# % !TEX root en tête des fichiers inclus (entete-cours.tex, fin-cours.tex d'un cours)
if [ "$FAMILLE" = LATEX ]; then
  ( cd "$CH" && python3 "$SD/SCRIPTS/tex-root.py" "$DOC.tex" >/dev/null ) || echo "ATTENTION : tex-root.py a échoué ; make texroot plus tard."
fi

# Réglages propres à cette machine
{
  echo "# Généré par nouveau-chantier.sh le $DATE (non versionné)."
  echo "SHAREDDIR_LOCAL = $SD"
  if [ -n "$DEST" ]; then echo "DEST = $DEST"; elif [ "$FAMILLE" = LATEX ]; then echo "# DEST = /chemin/vers/le/repertoire/finalise"; fi
} > "$CH/Makefile.local"

cd "$CH"
if [ "$DOMAKE" = 1 ]; then
  make --no-print-directory deps
  if [ "$FAMILLE" = GESTION ]; then
    if make --no-print-directory check; then :; else echo "ATTENTION : make check échoue ; le chantier est créé quand même."; fi
  elif make --no-print-directory pdf; then :; else echo "ATTENTION : la compilation initiale échoue (voir $DOC.log) ; le chantier est créé quand même."; fi
fi

if [ "$DOGIT" = 1 ]; then
  git init -q -b main 2>/dev/null || { git init -q && git checkout -q -b main; }
  IDENT=()
  if [ -z "$(git config user.name || true)" ]; then IDENT=(-c user.name=Claude-Code -c user.email=claude-code@noreply.invalid); fi
  git add -A
  # ${IDENT[@]+"${IDENT[@]}"} : un tableau vide sous set -u est une erreur en bash 3.2 (macOS)
  git ${IDENT[@]+"${IDENT[@]}"} commit -q -m "Ouverture du chantier $NOM ($TYPE, modèle $MODELE)"
  # Une session de Claude Code ou de Codex lancée dans le projet n'écrit souvent que là : le
  # lien peut être refusé. Le chantier est fait, on dit quoi taper. [24 novembre 2026]
  LIEN_REFUSE=0
  if [ -n "$POSER" ]; then ln -s "$CH" "$POSER" 2>/dev/null || LIEN_REFUSE=1; fi
  # La copie privée sur GitHub, par défaut : sans elle, l'historique du chantier n'existe que
  # sur ce disque. Un échec ne défait pas le chantier ; il est dit en fin de sortie, avec la
  # commande à taper. [13 décembre 2026]
  # La copie créée, on vérifie dans la foulée que le dépôt la déclare et que la branche la
  # suit : un chantier a déjà perdu, juste après son premier envoi, la déclaration de son dépôt
  # distant, et ses enregistrements suivants ne sont jamais partis. [13 décembre 2026]
  GH_ECHEC=""; GH_URL=""
  if [ "$GITHUB" = 1 ]; then
    if ! command -v gh >/dev/null 2>&1; then
      GH_ECHEC="gh est introuvable ici (absent de la machine, ou hors de portée de cette session)"
    elif gh repo create "$NOM" --private --source=. --remote=origin --push; then
      if ! git remote get-url origin >/dev/null 2>&1; then
        GH_ECHEC="la copie a été créée sur GitHub, mais ce dépôt ne la déclare pas"
        GH_URL=$(gh repo view "$NOM" --json url -q .url 2>/dev/null)
        GH_URL=${GH_URL:-https://github.com/<compte>/$NOM}
      elif ! git rev-parse --abbrev-ref '@{u}' >/dev/null 2>&1; then
        GH_ECHEC="la copie a été créée sur GitHub, mais la branche ne la suit pas"
      fi
    else
      GH_ECHEC="gh a échoué (pas connecté, réseau refusé à cette session, ou un dépôt $NOM existe déjà sur GitHub)"
    fi
  fi
fi
# Lancé par un assistant ? Une écriture de .git/config faite dans son bac à sable peut, semble-t-il,
# ne pas lui survivre alors que l'envoi a eu lieu : la vérification ci-dessus passerait, et la
# perte ne se verrait que plus tard, du terminal d'Olivier. [13 décembre 2026]
ASSISTANT=0
if [ -n "${CLAUDECODE:-}${CLAUDE_CODE_ENTRYPOINT:-}${CODEX_SANDBOX:-}${CODEX_SANDBOX_NETWORK_DISABLED:-}${CODEX_THREAD_ID:-}" ] || [ ! -t 1 ]; then
  ASSISTANT=1
fi

echo
echo "Chantier ouvert : $CH"
if [ -n "$POSER" ] && [ "${LIEN_REFUSE:-0}" = 0 ]; then echo "  lien dans l'annuaire, pour le registre : $POSER"; fi
if [ "$DOGIT" = 1 ] && [ "$GITHUB" = 1 ] && [ -z "${GH_ECHEC:-}" ]; then
  echo "  copie privée sur GitHub : $(git remote get-url origin 2>/dev/null), vérifiée : déclarée,"
  echo "        et la branche $(git rev-parse --abbrev-ref HEAD 2>/dev/null) la suit"
fi
if [ -n "$DEST" ]; then
  if [ "$FINAL_CREE" = 1 ]; then echo "  finalisé, créé à côté du chantier : $DEST (DEST dans Makefile.local)"
  else echo "  finalisé : $DEST (DEST dans Makefile.local)"; fi
fi
if [ "$FAMILLE" = GESTION ]; then EN_PLUS="  releves/  scripts/"; else EN_PLUS=""; fi
echo "  $DOC.$EXT (modèle $MODELE)$EN_PLUS  AGENTS.md  CLAUDE.md  NOTES.md  Makefile  .claude/  .codex/"
echo "  =LISEZ-MOI-SUR-CE-CHANTIER.md : mode d'emploi à trous, que l'assistant de la"
echo "        première session remplit."
echo "  CHANTIER.md : la fiche du registre des chantiers ; parent : $PARENT$DEDUIT"
echo
echo "Suite : travailler dans une NOUVELLE session ouverte dans le chantier ; celle qui a lancé ce"
echo "        script n'en a ni les règles, ni la signature, ni les hooks."
echo "        cd \"$CH\" && claude        (première fois : accepter la confiance du répertoire)"
echo "        ou ouvrir ce répertoire dans Codex : les règles sont les mêmes, dans AGENTS.md"
if [ -n "$DEST" ]; then
  echo "        finalisé : s'il devient un dépôt git partagé, y poser le garde-fou depuis le chantier,"
  echo "        hooks/install.sh \"$DEST\""
elif [ "$FAMILLE" = LATEX ]; then
  echo "        finalisé : DEST dans Makefile.local, à côté du chantier et non dedans, puis"
  echo "        hooks/install.sh /chemin/finalise s'il est sous git"
fi
echo "        registre de tous les chantiers : $SD/SCRIPTS/etat-chantiers.sh"

# Ce qui reste à faire à la main vient en dernier, là où on le lit.
if [ "${LIEN_REFUSE:-0}" = 1 ]; then
  echo
  echo "ATTENTION : le lien dans l'annuaire a été refusé (session enfermée dans son répertoire ?)."
  echo "Sans lui, le registre ne voit pas ce chantier. À taper dans ton terminal :"
  echo "    ln -s \"$CH\" \"$POSER\""
fi
if [ "$DOGIT" = 1 ] && [ -n "${GH_ECHEC:-}" ]; then
  echo
  echo "ATTENTION : la copie privée sur GitHub n'est pas en place : $GH_ECHEC."
  echo "Le chantier est créé, mais ses enregistrements ne partent pas. À taper dans ton terminal :"
  if [ -n "${GH_URL:-}" ]; then
    # la copie existe sur GitHub, le dépôt ne la déclare pas : renouer, ne pas recréer
    echo "    cd \"$CH\" && git remote add origin $GH_URL.git && git push -u origin main"
  elif git remote get-url origin >/dev/null 2>&1; then
    # le dépôt est créé sur GitHub, seul l'envoi du premier commit a manqué
    echo "    cd \"$CH\" && git push -u origin main"
  else
    echo "    cd \"$CH\" && gh repo create $NOM --private --source=. --remote=origin --push"
  fi
fi
if [ "$DOGIT" = 1 ] && [ "$GITHUB" = 1 ] && [ "$ASSISTANT" = 1 ]; then
  echo
  if [ -z "${GH_ECHEC:-}" ]; then echo "Assistant qui a lancé ce script : dire à Olivier de vérifier la copie dans son propre terminal :"
  else echo "Assistant qui a lancé ce script : dire à Olivier, une fois la commande ci-dessus passée, de vérifier"; echo "la copie dans son propre terminal :"; fi
  echo "    cd \"$CH\" && make sha"
  echo "doit répondre « Commits non poussés : 0 ». Une écriture de .git/config faite dans un bac à"
  echo "sable peut ne pas lui survivre : la copie existe alors, mais le chantier ne la connaît plus."
fi
if [ "$DOGIT" = 1 ] && [ "$GITHUB" = 0 ]; then
  echo
  echo "Pas de copie hors de ce disque, comme demandé (--sans-github) : ce chantier n'a aucun dépôt"
  echo "distant, son historique n'existe que sur ce disque. Pour créer la copie privée plus tard :"
  echo "    cd \"$CH\" && gh repo create $NOM --private --source=. --remote=origin --push"
  echo "D'ici là, le hook de début de session le rappelle à chaque session, jusqu'à ce que la"
  echo "décision soit écrite dans CHANTIER.md : - Copie distante : aucune, voulu (date)"
fi

# La clé des sources des papiers et exposés (donner-cle.sh) : donnée ici sur --cle quand le
# script tourne dans le terminal d'Olivier ; sinon, la ligne à taper. [13 décembre 2026]
CHR=$(cd "$CH" && pwd -P)
case "$CHR/" in
  "$HOME/archives=-OK-CARE/Papers=/"*|"$HOME/archives=-OK-CARE/Exposes=/"*) DANS_VERROU=1 ;;
  *) DANS_VERROU=0 ;;
esac
echo
if [ "$CLE" = 1 ] && "$SD/SCRIPTS/donner-cle.sh" "$CH" > /dev/null 2>&1; then
  echo "Clé des sources donnée : ce chantier lit ~/archives=-OK-CARE/Papers= et Exposes=."
  echo "Pour Codex : à la première ouverture du chantier dans Codex, acceptez de lui faire"
  echo "confiance ; sinon Codex n'y lit pas la clé."
elif [ "$CLE" = 1 ] || [ "$DANS_VERROU" = 1 ]; then
  if [ "$DANS_VERROU" = 1 ] && [ "$CLE" = 0 ]; then
    echo "ATTENTION : ce chantier est rangé dans les sources verrouillées des papiers et exposés ;"
    echo "sans la clé, aucune session n'y lira ses propres fichiers."
  else
    echo "ATTENTION : la clé des sources n'a pas pu être donnée d'ici (une session d'assistant ne le peut pas)."
  fi
  echo "À taper dans ton terminal :"
  echo "    $SD/SCRIPTS/donner-cle.sh \"$CH\""
else
  echo "Sources des papiers et exposés : fermées à ce chantier. S'il doit les lire, à taper dans ton"
  echo "terminal : $SD/SCRIPTS/donner-cle.sh \"$CH\""
fi
