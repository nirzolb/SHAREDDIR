# SHAREDDIR

Le fonds commun d'Olivier Bournez : styles LaTeX, bibliographie, modèles, conventions,
et le squelette dont sortent les chantiers. Olivier y travaille avec ses assistants, Claude
Code et Codex. Ce fichier porte les règles du dépôt, les mêmes pour tous, et prime sur leurs
instructions générales. `CLAUDE.md` l'importe et n'ajoute que ce qui est propre à Claude
Code : une règle nouvelle s'écrit ici, sinon les autres assistants l'ignorent.

## Deux choses à savoir avant de toucher à quoi que ce soit

- **Ce dépôt est public**, https://github.com/nirzolb/SHAREDDIR. Rien de personnel n'y
  entre au-delà de chemins et de conventions, et un diff se relit avant d'être poussé.
- **Il est la source des chantiers.** Ce qui change ici change la façon dont les chantiers
  futurs seront faits, et parfois le comportement de Claude et de Codex partout, puisque
  `~/.claude/CLAUDE.md` et `~/.codex/AGENTS.md` sont des liens vers `CLAUDE-PERSO.md`.

## Qui travaille ici

- **Ton nom d'intervenant** signe tes commits et note ta présence : `Claude (CARE)` pour
  Claude Code (`.claude/settings.json`), `Codex` pour Codex (`.codex/config.toml`). Les
  commits d'Olivier restent à son nom.
- **Un seul répertoire, à tour de rôle**, sur `main`. Le hook de démarrage dit si le dépôt
  est libre (`SCRIPTS/qui.sh`). S'il avertit qu'un autre assistant a été vu depuis moins
  d'une heure, que des fichiers suivis sont modifiés sans être commités, ou qu'un autre
  vient de commiter, tu ne modifies rien avant d'en avoir parlé à Olivier.

## Ce que contient le dépôt

| | |
|---|---|
| `STYLEDIR/` | les styles et macros. `~/lib/LaTeX/Perso` y renvoie par des liens : une correction arrive dans le CV et les exposés sans recopie |
| `SQUELETTE/` | le modèle de chantier, un seul pour les deux familles (voir « Les types de chantier ») : AGENTS.md (les règles, communes aux assistants), CLAUDE.md qui l'importe, NOTES.md, Makefile, hooks, `.claude/`, `.codex/` |
| `SCRIPTS/nouveau-chantier.sh` | ouvre un chantier à partir du squelette, LaTeX (`cours`, `expose`, `doc`, `article`) ou de gestion (`gestion`) ; `--projet DIR` le range dans un répertoire de projet avec son finalisé à côté, jamais dedans (le script refuse) ; `--dir` pour le ranger ailleurs que dans l'annuaire, où il reçoit alors un lien. Crée la copie privée sur GitHub par défaut (`--sans-github` pour s'en passer ; un essai : `--no-git`, ou `--sans-lien --sans-github`). Lançable par Claude Code ou Codex depuis le répertoire du projet ; si le lien de l'annuaire est refusé ou si `gh` échoue, la fin de sa sortie dit quoi taper |
| `SCRIPTS/deplacer-chantier.sh` | déplace un chantier dans un autre répertoire : lien dans l'annuaire `~/00-CHANTIERS-CARE`, où le registre cherche, et renommage du répertoire où Claude Code range sa mémoire ; `--apres` rattrape un déplacement fait à la main. Lancé par Olivier, sessions fermées |
| `SCRIPTS/etat-chantiers.sh` | dresse le registre de tous les chantiers à partir de git et de leur fiche `CHANTIER.md` ; il l'écrit hors de ce dépôt |
| `SCRIPTS/etat-publis.py` | contrôle, sans rien modifier, la chaîne des publications : copie publique des `.bib` et du zip des `.tex`, extractions et compilation du CV (refaites dans un dossier temporaire avec les scripts de `~/bibliographie/SCRIPTS`), `perso.bib` en ligne, papiers acceptés sans `.tex` au catalogue, papiers acceptés absents de HAL, dépôts HAL absents d'ORCID. Chaque écart dit à quel chantier s'adresser et quoi demander. Il regarde aussi les boîtes des chantiers (`~/00-CHANTIERS-CARE/=BOITES`, routage dans `=ROUTAGE.md`, à côté) : une note en attente, chaque matin ; une note traitée, un mail TRAITÉ, une seule fois. Écrit `ECARTS.md` et `ECARTS.json` dans l'annuaire, hors de ce dépôt ; la tâche du matin en tire les mails |
| `SCRIPTS/copie-diffusable.sh` | la copie diffusable du catalogue des papiers acceptés (PDF et `.tex` Mathpix, sans source d'auteur), dans `~/archives=-OK-CARE/DIFFUSABLE`, lisible par les chantiers à qui les sources sont fermées ; `--verifier` dit si elle est en retard |
| `SCRIPTS/installer-taches-mac.sh` | les tâches du Mac (launchd), hors de Claude, pour ce que le verrou ferme aux assistants : à 7 h 20 le registre des chantiers (`etat-chantiers.sh --fetch`), à 7 h 30 la copie diffusable. Lancé par Olivier ; journaux dans `~/Library/Logs` |
| `SCRIPTS/installer-verrou.sh`, `garde-sources.py`, `donner-cle.sh`, `verrou-codex.py` | le verrou des sources des papiers et exposés, `~/archives=-OK-CARE/Papers=` et `Exposes=` : fermées à toute session de Claude Code par le bac à sable et par un hook global (`garde-sources.py`, copié dans `~/.claude/hooks`, où il tourne), et à Codex par un profil de permissions de `~/.codex/config.toml` (`verrou-codex.py`), sauf dans les chantiers qui ont la clé. Une clé se donne ou se reprend par `donner-cle.sh`, jamais depuis une session : c'est Olivier qui lance ces deux scripts. Pour Codex, la clé est une ligne en tête du `.codex/config.toml` du chantier, commitée seule, et Codex ne la lit que dans un chantier qu'il tient pour sûr. Le journal du hook nourrit le mail ECART ACCES. Un essai de `installer-verrou.sh` ou de tout script qui efface se lance depuis un dossier jetable, jamais depuis ce dépôt : un essai l'a vidé le 13 décembre 2026 |
| `SCRIPTS/qui.sh`, `debut-session.sh`, `notes-traitees.sh` | qui travaille dans un chantier, où est la version la plus avancée, ce que sont devenues les notes qu'il a déposées dans la boîte d'un autre (traitées depuis la dernière fois, dites une fois ; en attente), et, à chaque début de session, l'avertissement d'un chantier sans copie hors de ce disque, que seule la décision d'Olivier écrite dans la fiche fait taire, ou dont le lien avec sa copie est perdu ; appelés par `make qui` et par les hooks de démarrage. Les chantiers les atteignent par `lib/SHAREDDIR` : une correction y arrive sans portage |
| `SCRIPTS/copie-bib.sh` | recopie dans `BIBDESKDIR` les `.bib` en retard sur BibDesk (`~/bibliographie/BIBDESK-DIR=`), seulement ceux déjà publiés ; `--verifier` dit seulement lesquels. Appelé par `do-public_raw-update.command` et par le hook pre-push |
| `SCRIPTS/hook-pre-push.sh` | le hook pre-push de ce dépôt, posé par un lien `.git/hooks/pre-push` : refuse un push tant que la copie de la bibliographie est en retard |
| `SCRIPTS/tex-root.py` | pose `% !TEX root` en tête des fichiers inclus d'un chantier ; appelé par `make` (vérification) et `make texroot` (correction), et par `nouveau-chantier.sh` |
| `SCRIPTS/nouveau-poste.sh` | ouvre et retire un poste temporaire, pour le cas rare où deux assistants travaillent en même temps au même chantier |
| `SCRIPTS/style-anglais.py` | compare un texte anglais (.tex, .md, .txt) à la fiche `STYLE-ANGLAIS.md` : mesures contre la plage habituelle d'Olivier, tournures d'assistant, fautes et calques, phrases de plus de 40 mots. Sans dépendance ; atteint des chantiers par `lib/SHAREDDIR` |
| `SCRIPTS/relecture.sh`, `relecture-tournures.py`, `STYLEDIR/relecture/` | `make relecture` : la version de relecture d'un document, pour la tablette. Les mêmes pages, au trait près, chacune allongée d'une bande avec les références citées sur la page et les tournures à revoir (celles de `style-anglais.py`), surlignées et numérotées dans la page. bibtex seulement, pas biblatex ; `pdftotext` pour les tournures. Atteints des chantiers par `lib/SHAREDDIR` |
| `LATEX-EXEMPLES/` | les modèles de document que le script recopie, `gestion-minimal.md` compris |
| `BIBDESKDIR/` | la bibliographie de référence, dont `@@reference-biblio.bib`, et `LATEX-PUBLIS/`, le zip public des `.tex` Mathpix des papiers acceptés. Il se refait depuis la copie diffusable, sans clé : dans `~/archives=-OK-CARE/DIFFUSABLE`, `zip -r -X` du dossier `CAT-DE-TEX-PUBLIES-RENOMMES-AVEC-CLE-PERSO-POINT-BIB`, sans `.DS_Store` ; `etat-publis.py` dit quand il est en retard (refait le 16 décembre 2026) |
| `CONVENTIONS-LATEX.md`, `CONVENTIONS-ARTICLES.md` | importées automatiquement dans les chantiers par `lib/SHAREDDIR` |
| `STYLE-ANGLAIS.md` | la fiche de style pour l'anglais d'Olivier, à laquelle les deux conventions renvoient |
| `=README-STYLE.md` | pour Olivier : quoi demander à un assistant, dans un chantier, pour mettre un texte anglais à son style, et comment vérifier |
| `=README-RELECTURE.md` | pour Olivier : la version de relecture sur tablette (`make relecture`), ce que veulent dire les marques, comment s'en servir dans un chantier ancien ou nouveau |
| `CLAUDE-PERSO.md` | les instructions personnelles d'Olivier pour ses assistants, lues partout par les liens `~/.claude/CLAUDE.md` (Claude Code) et `~/.codex/AGENTS.md` (Codex) |
| `README-CHANTIERS.md` | l'aide-mémoire d'ensemble |
| `AGENTS.md`, `CLAUDE.md`, `.claude/`, `.codex/` | les règles de ce dépôt et les réglages des deux assistants, suivis par git |

## Les types de chantier

Deux familles de chantiers sortent du même squelette. Les chantiers LaTeX, `cours`,
`expose`, `doc` et `article`, ont un document à compiler et un finalisé. Les chantiers de
gestion, `gestion`, tiennent une affaire de la machine ou de la vie courante : un document
principal en Markdown, des relevés datés dans `releves/`, du code dans `scripts/`, ni LaTeX
ni finalisé ; `make` y vérifie la syntaxe des scripts au lieu de compiler.

Un seul squelette pour les deux : les règles communes, la présence, la passation, git, n'y
sont écrites qu'une fois, et deux copies divergeraient en silence. Ce qui diffère d'une
famille à l'autre est un bloc, ouvert par une ligne seule `__SI_LATEX__` (ou
`__SI_GESTION__`), coupé par `__SINON__`, fermé par `__FIN_SI__` ; `nouveau-chantier.sh`
garde la variante de la famille du chantier, retire les marques, et s'arrête sur un bloc mal
formé. Ce qui n'est que LaTeX, `hooks/`, `figures/` et `.publier-exclude`, le script le
retire d'un chantier de gestion. Une retouche du squelette s'essaie sur un type de chaque
famille, avec `--no-git`, dans un répertoire temporaire ; quand elle ne vise qu'une famille,
l'autre doit sortir identique, octet pour octet, à un chantier ouvert avant la retouche
(`diff -r`). [13 décembre 2026]

## Le squelette ne se propage pas tout seul

`lib/SHAREDDIR` d'un chantier est un lien : une correction de **style** ou de
**conventions** y arrive aussitôt. Mais le **squelette** est recopié à l'ouverture du
chantier, pas lié : corriger `SQUELETTE/Makefile` ou `SQUELETTE/.claude/` ne change rien
aux chantiers déjà ouverts. Il faut leur porter la correction, chantier par chantier, et
dire lesquels dans l'entrée de passation. Les scripts de `SCRIPTS/`, eux, sont atteints par
le lien : ce qui peut vivre là plutôt que dans le squelette n'a pas à être porté.

La liste des chantiers ouverts n'est plus tenue ici, elle vieillissait : c'est le registre
qui la donne (`SCRIPTS/etat-chantiers.sh`, ou `/registre`), hors de ce dépôt public. Quatre
dépôts ne se portent pas mécaniquement, leurs règles étant trop particulières : INF412,
PAGE-WEB, WORKFLOW-OMNIFOCUS-MAIL-DT-DIR, et le dépôt du CV, `/Users/bournez/CURRICULUM-VITAE=`,
qui suit les usages sans venir du squelette.

Un chantier en retard sur le squelette n'est pas un manque : rien ne se porte de soi-même,
l'entrée de passation dit seulement quels chantiers la correction pourrait intéresser.
[16 décembre 2026]

Un portage se fait sur l'ordre d'Olivier, chantier au repos, répété d'abord sur une copie
jetable quand il touche aux règles. Il laisse dans le cahier du chantier une entrée
`(code, depuis SHAREDDIR)` : le registre la reconnaît et ne compte pas ce commit comme une
activité du chantier. [5 octobre 2026]

Un portage en profite pour retirer du `=LISEZ-MOI-SUR-CE-CHANTIER.md` du chantier son chemin
absolu, que le squelette n'écrit plus : la ligne devient celle du squelette. Un chemin écrit
dans le dépôt est faux au premier déplacement. [10 octobre 2026]

## Publier

`./do-public_raw-update.command` : recopie de la bibliographie depuis BibDesk
(`SCRIPTS/copie-bib.sh`), puis `git add -A`, commit, push. Le dépôt étant public, on relit
le diff avant. Ce script faisait `git add * */*`, qui laissait de côté les fichiers
cachés, donc `.claude/` et `.gitignore` ; corrigé le 25 septembre 2026. Comme il prend tout,
un fichier non suivi qui traîne part avec : regarder `git status` avant de le lancer.

La copie de la bibliographie dans `BIBDESKDIR` est celle que voit le chat, par GitHub ; la
référence est BibDesk, chez Olivier. Le hook pre-push (`SCRIPTS/hook-pre-push.sh`, à relier
une fois par machine : `ln -s ../../SCRIPTS/hook-pre-push.sh .git/hooks/pre-push`) refuse
de pousser quand elle est en retard. Un assistant qui se voit refuser lance alors
`SCRIPTS/copie-bib.sh` et commite `BIBDESKDIR` au nom d'Olivier (`--author`), dans un commit
à part, avant de pousser : ce sont ses fichiers. [17 octobre 2026]

## Git

- Tes commits sont signés de ton nom d'intervenant, ceux d'Olivier restent à son nom. Quand il te
  demande de commiter une modification à lui, garde-le comme auteur (`--author`) et ne
  prends que la place de celui qui a passé la commande.
- Ne commite que ce que tu as modifié. Petits commits, messages en français.
- Jamais de force-push, de rebase, de `reset --hard`, ni de réécriture d'historique.

## Début et fin de session

Au démarrage, un hook donne `make sha`, la fin de `NOTES.md`, et dit si le dépôt est libre.
Claude Code a `/reprise` pour un résumé, `/passation` pour clore, `/registre` pour régénérer
le registre des chantiers et le recopier dans Notion ; une tâche planifiée de l'application le
fait aussi chaque matin, sur ce Mac. Un autre assistant fait les mêmes
gestes à la main : résumer et attendre l'accord d'Olivier au début ; à la fin, une entrée
dans `NOTES.md` (Fait, Décidé, À faire, Questions pour Olivier, puis `Base : <sha court>`),
commit des seuls fichiers qu'il a modifiés, relecture du diff, push. `make sha` et `make am`
sont les seules cibles : ce dépôt ne se construit pas.
