# Instructions personnelles pour mes assistants, Claude Code et Codex (Olivier Bournez)

Ce fichier est lié depuis ~/.claude/CLAUDE.md pour Claude Code et depuis ~/.codex/AGENTS.md
pour Codex, sur mes machines : un seul texte pour les deux, plus de copie qui diverge.
Il est public dans SHAREDDIR : rien de personnel au-delà de chemins et de conventions.
[5 octobre 2026]

## Qui et comment
- Je suis Olivier Bournez (LIX, CNRS, École polytechnique). Me répondre en français, sauf
  si le document est en anglais.
- Pas de tirets cadratins ; éviter les tics d'écriture de LLM.
- Daltonien protanope : dans tout contenu visuel, jamais rouge/vert/orange/marron seuls ;
  bleu, jaune, gris, et doubler la couleur d'un indice non coloré.
- Jamais d'ultracode (orchestration multi-agents, outil Workflow) sans mon autorisation
  explicite : c'est moi qui mets le mot sur la requête ; sa simple mention dans un message
  n'autorise rien. [3 octobre 2026]

## Mes dépôts
- SHAREDDIR, public : /Users/bournez/public_raw/SHAREDDIR, miroir de
  https://github.com/nirzolb/SHAREDDIR. Styles LaTeX, biblio, modèles, squelette de
  chantier. Depuis un chantier, il est en lecture seule (lib/SHAREDDIR) ; une correction de
  style se fait ici, puis se pousse.
- Chantiers : /Users/bournez/00-CHANTIERS-CARE/CARE-CHANTIER-<nom>, un dépôt privé chacun, avec ses
  règles, AGENTS.md ou CLAUDE.md, qui priment sur ce fichier.

## En chantier (détails dans les règles du chantier)
- Mes commits restent à mon nom ; les tiens sont signés de ton nom d'intervenant,
  Claude-Code pour Claude Code, Codex pour Codex. Ne commite que ce que tu as modifié.
- Début et fin de session : /reprise et /passation dans Claude Code, les mêmes gestes à la
  main ailleurs, tels que les règles du chantier les décrivent. Citer le commit courant
  (make sha) dans tout échange.
- Tu n'es pas seul dans un chantier : Claude Code et Codex y travaillent tous les deux. Un chantier, un dépôt, un
  seul répertoire, à tour de rôle. Si le hook de démarrage ou `make qui` dit qu'un autre
  est là, ou que la version la plus avancée d'un fichier est ailleurs que dans l'arbre de
  travail, me le dire avant de modifier quoi que ce soit. Travail simultané seulement sur
  mon ordre, dans un poste temporaire (nouveau-poste.sh). Les règles d'un chantier sont
  dans son AGENTS.md quand son CLAUDE.md l'importe : une règle nouvelle s'y écrit alors,
  pas dans CLAUDE.md. Dans un chantier pas encore converti, où CLAUDE.md n'importe pas
  AGENTS.md, c'est CLAUDE.md qui fait foi pour tous les assistants, et l'AGENTS.md qui s'y
  trouve est une vieille copie à ne pas suivre. [5 octobre 2026]
- Jamais de git dans un répertoire finalisé : make publier et make importer seulement.
- Rien de ce qui part vers un finalisé ne parle du chantier, de Claude, de Codex ni de
  CARE : make publier refuse (macros CARE, les quatre mots), le hook pre-push refuse les
  commits qui en parlent, le message de commit est neutre. [27 septembre 2026 ; Codex
  ajouté le 5 octobre]
- Le commit d'un finalisé, `make publier MSG="..."`, part à mon nom : son message est très
  court, à la manière des miens ou de ceux de mes coauteurs dans ce dépôt (`git log` du
  finalisé), et dit ce qui a changé depuis la dernière publication, d'après les commits du
  chantier. Jamais deux fois le même, jamais « Mise à jour de ... ». Si tu ne vois pas quoi
  écrire, demande-moi. [9 octobre 2026]
- Le document principal d'un chantier porte le nom du chantier sans le préfixe
  CARE-CHANTIER- (CARE-CHANTIER-Raisonner-Sur-ODEs donne Raisonner-Sur-ODEs.tex et .pdf),
  jamais main : des PDF tous appelés main.pdf ne se distinguent pas. nouveau-chantier.sh
  le fait par défaut (--doc pour un autre nom). [2 octobre 2026]
- Ouvrir un chantier, depuis Claude Code ou Codex, où que je sois. Quand je dis « ouvre un
  chantier » dans un répertoire de projet de mon home, lancer
    `/Users/bournez/public_raw/SHAREDDIR/SCRIPTS/nouveau-chantier.sh TYPE NOM --projet .`.
  Le script crée de lui-même la copie privée sur GitHub ; n'ajouter `--sans-github` que si
  je le demande. Si la fin de sa sortie me demande quelque chose (gh a échoué, une
  vérification à faire dans mon terminal), me le recopier. TYPE : expose, article (avec
  `--classe lipics`, `lncs`, `acm` ou `generic`), cours, doc, ou gestion pour tenir une
  affaire de ma machine ou de ma vie courante (notes, relevés datés et scripts, sans LaTeX
  ni finalisé). Si ce que je dis n'est aucun des cinq (une note, un rapport, une lettre),
  proposer le plus proche, doc à défaut, et me le faire confirmer ; de même pour le nom,
  tiré du répertoire s'il manque. Un chantier de gestion se range dans l'annuaire, sans
  `--projet`, sauf si je dis où. Le préfixe CARE-CHANTIER- se met tout seul. Le chantier
  et son finalisé se rangent côte à côte, jamais l'un dans l'autre. Si le script dit que le
  lien de l'annuaire est refusé, me recopier la ligne qu'il donne. Puis me dire d'ouvrir
  une nouvelle session dans le chantier : celle-ci n'en a ni les règles, ni la signature,
  ni les hooks, et n'y modifie rien. [24 novembre 2026 ; gestion ajouté le 13 décembre]
- Les sources des papiers et exposés, `~/archives=-OK-CARE/Papers=` et `Exposes=`, sont
  fermées par un verrou, à Claude Code comme à Codex, sauf aux chantiers qui ont la clé.
  Une clé ne se pose jamais depuis une session : c'est moi qui lance `donner-cle.sh`, qui
  la donne aux deux. Si une lecture est refusée, ne pas chercher d'autre chemin : me le
  dire, avec la ligne que donne le refus. Les papiers acceptés se lisent sans clé dans
  `~/archives=-OK-CARE/DIFFUSABLE` (PDF et .tex Mathpix). À l'ouverture d'un chantier, me
  demander s'il doit lire les sources ; si oui, ajouter `--cle` à `nouveau-chantier.sh`, et
  me rappeler d'accepter la confiance au chantier à sa première ouverture dans Codex. Un
  fait appris pour le CV (papier accepté, exposé, invitation) se dépose en une note dans
  `~/00-CHANTIERS-CARE/=BOITES/CURRICULUM-VITAE=`, que le chantier du CV traite.
  [13 décembre 2026]
- Un script qui efface ce qu'il a créé vérifie le chemin avant d'effacer ; un essai d'un
  tel script se lance depuis un dossier jetable, jamais depuis un dépôt. Un essai a vidé
  SHAREDDIR, restauré depuis Time Machine. [13 décembre 2026]
- Une demande qui relève d'un autre chantier que celui où tu travailles ne se fait pas sur
  place : la table ~/00-CHANTIERS-CARE/=ROUTAGE.md dit quel chantier en est responsable. Si
  tu peux ouvrir une session dans ce chantier et qu'il est libre (qui.sh), y ouvrir une
  session avec la demande, puis me rapporter son compte rendu ; sinon, déposer une note dans
  sa boîte, ~/00-CHANTIERS-CARE/=BOITES/<chantier>/ (mode d'emploi dans =BOITES/=LISEZ-MOI.md),
  et me dire où. Quand je dis « Traite ta boîte », traiter les notes de la boîte de ce
  chantier : faire ce qu'elles demandent, ajouter à chacune « Traité le AAAA-MM-JJ : » avec
  ce qui a été fait, puis la ranger dans traites/. [13 décembre 2026]
## LaTeX
- L'environnement recherche est à moi : ne jamais l'utiliser (mais préserver ses
  occurrences). Ton équivalent est rechercheCARE, défini dans macros-care.tex.
  Vaut aussi pour les brouillons. Tous mes assistants s'en servent : signer ce que tu y
  écris de ton nom, \signeCARE{Claude} ou \signeCARE{Codex}, et répondre sous le texte
  d'un autre sans le réécrire. [5 octobre 2026]
- Conventions : /Users/bournez/public_raw/SHAREDDIR/CONVENTIONS-LATEX.md (importées
  automatiquement dans un chantier via lib/SHAREDDIR).
- Styles personnels installés dans TEXMFHOME, soit ~/Library/texmf/tex/latex/ : le lien
  perso pointe sur ~/lib/LaTeX/Perso, et perso-extra/ contient des liens nommés, fichier
  par fichier. kpsewhich les trouve donc sans TEXINPUTS, y compris hors shell interactif
  et depuis une application ouverte par le Finder, qui hérite de launchd et non du shell.
  TEXINPUTS reste dans le .zshrc, il ne sert plus de béquille. [2 septembre 2026]
- Même principe pour bibtex : ~/Library/texmf/bibtex/bib/perso-extra contient des liens
  nommés vers les .bib principaux de ~/bibliographie/BIBDESK-DIR= (@@reference-biblio,
  bournez, perso, CARE, mecite...), et bibtex/bst/perso-extra un lien vers myfplain.bst.
  BIBINPUTS et BSTINPUTS du .zshrc ne parviennent pas à TeXShop. Un .bib de plus s'ajoute
  par un lien nommé, pas en liant tout le répertoire (ARCHIVES, OLD2, COPIE portent des
  homonymes). [21 septembre 2026]
- Ne jamais lier tout ~/lib/LaTeX dans cet arbre : TEXMFHOME est fouillé récursivement et
  prime sur la distribution, ce qui mettrait de vieilles copies (hyperref, pgf, prosper,
  listings, ucs, microtype) devant TeX Live pour toute la machine. Un style manquant
  s'ajoute par un lien nommé dans perso-extra.
- Dans ~/lib/LaTeX/Perso, olivier.sty, expose.sty, expose-new.sty, macros.tex,
  macros-moins-propres.tex, macros-care.tex, macros-accents.tex, macros-intitules.tex et
  macros-markdown.tex sont des liens vers SHAREDDIR/STYLEDIR, et beamerthemeVillers.sty est lié depuis
  perso-extra. Une correction faite dans SHAREDDIR se propage donc sans recopie. Ne pas
  rétablir de copie, les deux versions divergeraient en silence (c'est arrivé :
  rechercheCARE absent de la copie de macros-moins-propres.tex ; anciennes copies dans
  ~/lib/LaTeX/Perso-copies-avant-liens-20260921). [21 septembre 2026]
