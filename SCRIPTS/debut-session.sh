#!/bin/sh
# Ce qu'un assistant doit savoir en ouvrant une session dans un chantier : où en est le
# dépôt, la fin du cahier, et si le chantier est libre. Appelé par le hook de démarrage de
# chaque assistant ; ce qui sort ici entre dans son contexte.
#
#   debut-session.sh NOM
#
# NOM est le nom d'intervenant : Claude-Code, Codex... À lancer depuis la racine du chantier.
# La logique vit ici, dans SHAREDDIR, et non dans les hooks du chantier, qui ne sont que des
# relais : une correction arrive ainsi dans tous les chantiers par le lien lib/SHAREDDIR.
NOM=${1:-}
ICI=$(dirname "$0")
echo "=== Reprise automatique du chantier (hook de démarrage) ==="
make --no-print-directory sha 2>/dev/null || git log -1 --format='Commit : %h  %ad  %an  %s' --date=short 2>/dev/null
# La copie hors de ce disque. Sans dépôt distant, l'historique du chantier n'existe que sur ce
# Mac : on le dit fort, à chaque session, tant qu'Olivier n'a pas décidé. Seule sa décision,
# écrite dans la fiche (« - Copie distante : aucune, voulu (date) »), fait taire
# l'avertissement ; l'habitude, jamais. [13 décembre 2026]
if git rev-parse --git-dir >/dev/null 2>&1; then
  if [ -z "$(git remote 2>/dev/null)" ]; then
    FICHE="$(git rev-parse --show-toplevel 2>/dev/null)/CHANTIER.md"
    if grep -qiE '^- Copie distante[[:space:]]*:[[:space:]]*`?aucune' "$FICHE" 2>/dev/null; then
      echo "Aucun dépôt distant, comme Olivier l'a décidé (CHANTIER.md) : ce chantier n'existe que sur ce disque."
    else
      # le nom du dépôt : celui du chantier, même depuis un poste (worktree)
      DEPOT=$(git worktree list --porcelain 2>/dev/null | sed -n '1s/^worktree //p')
      DEPOT=$(basename "${DEPOT:-$(pwd)}")
      echo
      echo "ATTENTION : ce chantier n'a aucune copie hors de ce disque (aucun dépôt distant)."
      echo "À dire à Olivier en premier, et à lui demander une fois : créer la copie privée, oui ou non ?"
      echo "Pour la créer :"
      echo "    gh repo create $DEPOT --private --source=. --remote=origin --push"
      echo "S'il n'en veut pas, sa décision s'écrit dans CHANTIER.md, « - Copie distante : aucune,"
      echo "voulu (date) », et dans =LISEZ-MOI-SUR-CE-CHANTIER.md ; cet avertissement se tait alors."
    fi
  elif ! git rev-parse --abbrev-ref '@{u}' >/dev/null 2>&1; then
    B=$(git rev-parse --abbrev-ref HEAD 2>/dev/null)
    R=$(git remote | grep -x origin || git remote | sed -n 1p)
    if [ -n "$B" ] && [ "$B" != HEAD ]; then
      echo "La branche $B n'a pas de suivi sur le dépôt distant : git push -u $R $B, la première fois."
    fi
  fi
fi
echo
echo "--- Dernières entrées de NOTES.md ---"
# les deux dernières entrées (titres '## '), sinon les 30 dernières lignes
awk '/^## /{c++} {l[NR]=$0} END{s=1; n=0; for(i=NR;i>=1;i--){ if(l[i]~/^## /){n++; if(n==2){s=i; break}} } if(n<2)s=(NR>30?NR-29:1); for(i=s;i<=NR;i++)print l[i]}' NOTES.md 2>/dev/null
echo
if [ -n "$NOM" ] && [ -x "$ICI/qui.sh" ]; then "$ICI/qui.sh" --arrivee "$NOM"; echo; fi
echo "Consigne : lire AGENTS.md, ne rien modifier avant d'avoir compris où en est le chantier"
echo "et, si le chantier n'est pas libre, avant d'en avoir parlé à Olivier."
exit 0
