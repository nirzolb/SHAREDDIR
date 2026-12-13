---
description: Début de session - relire le cahier, situer le dépôt, proposer la suite
---
Début de session sur ce chantier. Ne modifie rien pour l'instant.
1. Lis CLAUDE.md et AGENTS.md, qu'il importe, puis les deux dernières entrées de NOTES.md.
2. Lance `make sha` et, si `lib/` manque, `make deps`. Puis `git fetch`, et `make qui`.
3. Si le hook de démarrage ou `make qui` dit que le chantier n'est pas libre, ou que la
   version la plus avancée d'un fichier est ailleurs que dans l'arbre de travail, dis-le
   à Olivier en premier, avant tout le reste. De même s'il dit que le chantier n'a aucune
   copie hors de ce disque : pose alors la question une fois, créer la copie privée sur
   GitHub, oui ou non, et écris la réponse comme le dit AGENTS.md (« Copie hors de ce
   disque »), dans `=LISEZ-MOI-SUR-CE-CHANTIER.md` et, si c'est non, dans `CHANTIER.md`.
   S'il dit que le lien avec la copie est perdu, il n'y a pas de question : dis-le, et
   donne à Olivier la commande qui renoue.
4. Résume en cinq lignes au plus où en est le chantier : dernier commit, ce qui reste à
   faire, les questions ouvertes. Si NOTES.md mentionne un fichier dans passations/, lis-le.
5. Propose la prochaine étape et attends l'accord d'Olivier. Consigne éventuelle : $ARGUMENTS
