#!/bin/sh
# Ce que sont devenues les notes qu'un chantier a déposées dans la boîte d'un autre.
#
#   notes-traitees.sh [REPERTOIRE]
#
# Au début d'une session, appelé par qui.sh --arrivee : dit les notes de ce chantier rangées
# depuis la dernière fois dans le traites/ d'une boîte, avec leur ligne « Traité le », puis
# celles qui attendent encore. Une note traitée n'est dite qu'une fois : la liste des notes
# déjà dites est dans le répertoire git du chantier (notes-traitees-vues), ni suivie ni vue
# par git status, commune au chantier et à ses postes.
#
# Une note est de ce chantier quand son nom est AAAA-MM-JJ-<chantier>-<sujet>.md, <chantier>
# étant le nom du dépôt sans le préfixe CARE-CHANTIER- ni les « = » (CURRICULUM-VITAE= donne
# CURRICULUM-VITAE). Mode d'emploi des boîtes : ~/00-CHANTIERS-CARE/=BOITES/=LISEZ-MOI.md.
# CARE_BOITES remplace le dossier des boîtes, pour les essais.
# Appelé par un hook : ne sort jamais en erreur. [16 décembre 2026]

[ -n "${1:-}" ] && { cd "$1" 2>/dev/null || exit 0; }
BOITES=${CARE_BOITES:-$HOME/00-CHANTIERS-CARE/=BOITES}
[ -d "$BOITES" ] || exit 0
COMMUN=$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null) || exit 0
case $COMMUN in */.git) DEPOT=$(dirname "$COMMUN") ;; *) DEPOT=$COMMUN ;; esac
NOM=$(basename "$DEPOT" | sed 's/^CARE-CHANTIER-//; s/=//g')
[ -n "$NOM" ] || exit 0
VUES=$COMMUN/notes-traitees-vues

neuves=""; attente=""
for b in "$BOITES"/*/; do
  b=${b%/}; boite=$(basename "$b")
  case $boite in .*|=*) continue ;; esac
  for f in "$b"/traites/[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]-"$NOM"-*; do
    [ -f "$f" ] || continue
    cle="$boite/$(basename "$f")"
    grep -qxF "$cle" "$VUES" 2>/dev/null && continue
    titre=$(sed -n 's/^# //p' "$f" | sed -n 1p)
    fait=$(grep 'Traité le' "$f" | sed 's/^[- ]*//' | tr '\n' ' ')
    neuves="$neuves  - dans la boîte de $boite : ${titre:-$(basename "$f")}
    ${fait:-Pas de ligne « Traité le » dans la note.}
"
    printf '%s\n' "$cle" >> "$VUES" 2>/dev/null
  done
  for f in "$b"/[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]-"$NOM"-*; do
    [ -f "$f" ] && attente="$attente  - dans la boîte de $boite : $(basename "$f")
"
  done
done
[ -n "$neuves$attente" ] || exit 0
echo
echo "--- Tes notes dans les boîtes des autres chantiers (notes-traitees.sh) ---"
[ -n "$neuves" ] && { echo "Traitées depuis la dernière fois :"; printf '%s' "$neuves"; }
[ -n "$attente" ] && { echo "En attente :"; printf '%s' "$attente"; }
exit 0
