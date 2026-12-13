#!/bin/bash
# Tient la copie diffusable du catalogue des papiers acceptés : les PDF acceptés et leurs .tex
# Mathpix, sans aucune source d'auteur ni ses commentaires. Les sources des papiers,
# ~/archives=-OK-CARE/Papers=, sont fermées aux chantiers qui n'ont pas la clé ; cette copie,
# rangée hors de Papers=, reste lisible par tous.
#
#   copie-diffusable.sh              met la copie au niveau du catalogue, et dit ce qui change
#   copie-diffusable.sh --verifier   dit seulement si la copie est en retard ; sort en 1 si oui
#
# La référence est le catalogue, Papers=/=CAT-CP-FINAL-PDF-ETOILE-DANS-CE-DIRECTORY : on
# dépose là, puis on relance ce script ; la copie ne s'édite jamais. Seuls trois dossiers sont
# copiés : PDFs, MATH-PIXS-DE-PDFS et CAT-DE-TEX-PUBLIES-RENOMMES-AVEC-CLE-PERSO-POINT-BIB. Ni
# CAT-DE-TEX-QUASI-PUBLIES, ni le reste de Papers=, ni les PDF des exposés n'y entrent
# (décision d'Olivier, 13 décembre 2026). Un fichier retiré du catalogue l'est aussi de la copie.
# Il tourne chaque matin de lui-même, hors de Claude, par une tâche du Mac qu'installe
# installer-copie-diffusable.sh ; on peut aussi le lancer à la main après un dépôt. Le contrôle
# du matin, etat-publis.py, lit la copie quand elle existe, et signale qu'elle n'a pas été
# remise au niveau depuis plus de deux jours.
set -euo pipefail

SRC="${CATALOGUE:-$HOME/archives=-OK-CARE/Papers=/=CAT-CP-FINAL-PDF-ETOILE-DANS-CE-DIRECTORY}"
DST="${DIFFUSABLE:-$HOME/archives=-OK-CARE/DIFFUSABLE}"
DOSSIERS=(PDFs MATH-PIXS-DE-PDFS CAT-DE-TEX-PUBLIES-RENOMMES-AVEC-CLE-PERSO-POINT-BIB)
VERIF=0
case "${1:-}" in
  --verifier) VERIF=1 ;;
  "") ;;
  *) sed -n '2,/^set -euo/p' "$0" | sed '$d' | sed 's/^# \{0,1\}//'; exit 2 ;;
esac

for d in "${DOSSIERS[@]}"; do
  if ! ls "$SRC/$d" > /dev/null 2>&1; then
    echo "copie-diffusable.sh : $SRC/$d illisible ou absent. Sources fermées à cette session ?"
    exit 2
  fi
done

# Ce qui distingue la copie du catalogue, une ligne par différence.
ecart() {
  local d
  for d in "${DOSSIERS[@]}"; do
    if [ ! -d "$DST/$d" ]; then echo "absent de la copie : $d/"; continue; fi
    diff -rq -x .DS_Store "$SRC/$d" "$DST/$d" 2>&1 | sed "s|$SRC/||g; s|$DST/|copie:|g" || true
  done
}

AVANT=$(ecart)
if [ "$VERIF" = 1 ]; then
  if [ -z "$AVANT" ]; then echo "copie diffusable à jour : $DST"; exit 0; fi
  echo "copie diffusable en retard sur le catalogue ($(printf '%s\n' "$AVANT" | wc -l | tr -d ' ') différence(s)) :"
  printf '%s\n' "$AVANT" | head -20
  exit 1
fi

# Chaque passage laisse sa date, même sans rien à copier : le contrôle du matin s'inquiète
# d'une copie que personne n'a remise au niveau depuis plus de deux jours.
tamponner() { date '+%Y-%m-%d %H:%M' > "$DST/.derniere-copie"; }
if [ -z "$AVANT" ]; then tamponner; echo "copie diffusable déjà à jour : $DST"; exit 0; fi
echo "Mise à jour de la copie diffusable, $DST :"
printf '%s\n' "$AVANT" | head -40
mkdir -p "$DST"
for d in "${DOSSIERS[@]}"; do
  # --copy-unsafe-links : un lien qui sortirait du dossier est remplacé par le fichier visé,
  # qui sinon resterait derrière le verrou.
  rsync -a --delete --copy-unsafe-links --exclude=.DS_Store "$SRC/$d/" "$DST/$d/"
done
cat > "$DST/=LISEZ-MOI.txt" <<EOF
Copie diffusable du catalogue des papiers acceptés : PDF acceptés et .tex Mathpix, sans source
d'auteur. Lisible par tous les chantiers, quand les sources des papiers leur sont fermées.

Ne rien modifier ici. On dépose au catalogue,
  $SRC
puis on relance SHAREDDIR/SCRIPTS/copie-diffusable.sh, qui remet cette copie au niveau.
Dernière mise à jour : $(date '+%d/%m/%Y %H:%M').
EOF
APRES=$(ecart)
if [ -n "$APRES" ]; then
  echo "copie-diffusable.sh : la copie diffère encore du catalogue :"
  printf '%s\n' "$APRES" | head -20
  exit 1
fi
tamponner
echo "Copie à jour : $(find "$DST" -type f ! -name .DS_Store ! -name .derniere-copie | wc -l | tr -d ' ') fichiers."
