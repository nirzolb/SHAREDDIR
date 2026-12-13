# Chantiers : aide-mémoire

Deux modes. **Brouillon** : document jetable, produit dans le chat, avec les modèles de
SHAREDDIR. **Chantier** : document qui vit dans un dépôt git privé sous
`/Users/bournez/00-CHANTIERS-CARE/CARE-CHANTIER-NOM`, travaillé à deux (Olivier et Claude) dans Claude
Code, parfois depuis le chat, et publié de temps en temps vers un répertoire *finalisé*
que des tiers peuvent voir. Le dépôt est la seule source de vérité. Un chantier peut aussi
être rangé ailleurs, avec les autres documents du projet qu'il sert : voir « Ranger un
chantier ailleurs ». Un chantier de gestion, lui, n'a ni document à compiler ni finalisé :
voir le type `gestion`, plus bas.

## Ouvrir un chantier

Le préfixe `CARE-CHANTIER-` se met tout seul : `NOM` peut s'écrire sans lui.

**Dans un répertoire de projet** (le cas courant, un exposé, un article, une demande de
financement), créé d'abord dans le home, par exemple `~/2027-PROJET` :

```
cd ~/2027-PROJET
/Users/bournez/public_raw/SHAREDDIR/SCRIPTS/nouveau-chantier.sh expose NOM --projet .
cd CARE-CHANTIER-NOM && claude
```

Le projet contient alors, côte à côte, le chantier `CARE-CHANTIER-NOM` et son finalisé
`NOM`, déjà écrit dans `Makefile.local` ; l'annuaire reçoit un lien vers le chantier.
**Côte à côte, jamais l'un dans l'autre** : un chantier rangé dans son finalisé partirait
avec toute copie de celui-ci, `make publier MIRROR=1` effacerait ses sources et `make
importer` le recopierait en lui-même. Le script le refuse, `make publier` et `make
importer` aussi (chantiers ouverts depuis le 24 novembre 2026).

**Depuis Claude Code ou Codex**, lancé dans le répertoire du projet : dire « ouvre un
chantier exposé ici » (ou cours, doc, article, gestion), avec le nom si on l'a.
L'assistant lance la commande ci-dessus ; CLAUDE-PERSO.md, que les deux lisent partout, le
lui dit. Deux choses à savoir. Une session lancée hors de l'annuaire ne peut souvent pas y
écrire : le lien est alors refusé, et le script affiche la ligne `ln -s` à taper dans ton
terminal. Et la session qui ouvre le chantier n'est pas dedans : elle n'en a ni les règles,
ni la signature, ni les hooks. On travaille dans une nouvelle session, ouverte dans
`CARE-CHANTIER-NOM`.

**Sans projet**, rangé directement dans l'annuaire :

```
/Users/bournez/public_raw/SHAREDDIR/SCRIPTS/nouveau-chantier.sh cours|expose|doc|article|gestion NOM
cd /Users/bournez/00-CHANTIERS-CARE/CARE-CHANTIER-NOM && claude
```

Le document principal porte le nom du chantier sans le préfixe `CARE-CHANTIER-` (option
`--doc` pour un autre nom) : `CARE-CHANTIER-Raisonner-Sur-ODEs` compile
`Raisonner-Sur-ODEs.tex` en `Raisonner-Sur-ODEs.pdf`, et non en un `main.pdf` de plus.

Pour un article, `--classe lipics|lncs|acm|generic` (défaut lipics) ; les règles sont dans
CONVENTIONS-ARTICLES.md, et `make full` / `make strip` donnent les versions longue et sans
annexe (apxproof). Option `--dest /chemin/finalise` si le répertoire finalisé est déjà connu.

**Un chantier de gestion** (`gestion`) tient une affaire de la machine ou de la vie
courante, un compte en ligne, un rangement de fichiers, un réglage, sans LaTeX ni
finalisé. Le document principal est `NOM.md` : ce qu'on gère, où on en est, ce qui a été
décidé, ce qui reste à suivre. Les relevés datés vont dans `releves/`, le code dans
`scripts/`, et `make` vérifie la syntaxe des scripts au lieu de compiler. Ses règles
propres sont dans son `AGENTS.md` : la vérité est dans ce qu'on gère, pas dans le dépôt ;
ce qui modifie l'état se fait sur ton ordre et se note avec de quoi le défaire ; aucun
secret dans le dépôt. Sans projet, il se range dans l'annuaire ; `--dest` est refusé, et
`--projet` ne crée pas de finalisé.

**La copie hors de ce disque.** Le script crée de lui-même la copie privée du chantier sur
GitHub, avec `gh` (connecté : `gh auth status`) ; sans elle, l'historique du chantier
n'existe que sur ce disque. Si `gh` manque ou échoue, le chantier est créé quand même, et la
fin de la sortie, sous « ATTENTION », donne la commande à taper. `--sans-github` pour s'en
passer, sur demande ; un essai se fait avec `--no-git`, ou `--sans-lien --sans-github`.
`--github`, l'ancienne option, est accepté et ne change rien. Un chantier sans dépôt distant
le dit fort à chaque début de session, jusqu'à ce qu'Olivier décide : la copie, ou la ligne
`- Copie distante : aucune, voulu (AAAA-MM-JJ)` dans sa fiche `CHANTIER.md`. Et la copie ne
reçoit que ce que git suit : les PDF compilés et les fichiers ignorés n'y sont pas, la
sauvegarde du disque reste nécessaire. [13 décembre 2026]

Une copie peut aussi exister et ne plus rien recevoir : un chantier a perdu, juste après son
premier envoi, la déclaration de son dépôt distant dans `.git/config`, et pendant six
semaines rien n'est parti. La cause n'est pas établie ; la piste, non vérifiée, est une
commande lancée dans le bac à sable d'un assistant, où l'écriture de la configuration ne
survivrait pas à la commande. Le début de session le reconnaît (« ATTENTION : ce chantier a
perdu le lien avec sa copie »), `make sha` aussi dans les chantiers ouverts depuis, et la
commande donnée renoue, sans forçage. Le script vérifie la copie aussitôt créée ; lancé par un assistant, il lui fait
demander à Olivier un `make sha` dans son propre terminal, qui doit répondre « Commits non
poussés : 0 ». [13 décembre 2026]

Un chantier ouvert depuis un autre en est l'enfant : lancé dans le répertoire d'un chantier,
le script écrit ce parent dans la fiche `CHANTIER.md` du nouveau. `--parent NOM` pour en
désigner un autre, `--sans-parent` pour une racine.

Depuis un brouillon du chat : dire « on ouvre un chantier ». Claude demande le nom, le type
si besoin et l'éventuel répertoire finalisé, livre `CARE-CHANTIER-NOM.tar.gz` et rappelle
les commandes :

```
cd /Users/bournez/00-CHANTIERS-CARE && tar xzf ~/Downloads/CARE-CHANTIER-NOM.tar.gz && cd CARE-CHANTIER-NOM
gh repo create CARE-CHANTIER-NOM --private --source=. --remote=origin --push
make && claude
```

Le chat n'a pas de quoi créer la copie GitHub : c'est la deuxième ligne. Oubliée, le hook de
début de session le rappelle.

## Le registre de tous les chantiers

```
/Users/bournez/public_raw/SHAREDDIR/SCRIPTS/etat-chantiers.sh
```

écrit `/Users/bournez/00-CHANTIERS-CARE/CHANTIERS.md` : pour chaque chantier, son ouverture,
sa dernière activité et qui l'a faite, ce qui n'est ni commité ni poussé, les branches en
attente, le finalisé. Les chantiers nés d'un autre sont rangés sous lui. `--fetch` pour voir
ce qui a été poussé depuis une autre machine.
`CHANTIERS.json`, à côté, porte les mêmes données pour qui les recopie ailleurs.

Ce fichier est engendré, on ne le modifie pas. Ce que git ne sait pas se corrige dans la
fiche `CHANTIER.md` du chantier : le parent, un résumé en une ligne, et un journal d'une
ligne datée par événement (`ouvert`, `clos (raison)`, `rouvert (raison)`), dont la dernière
donne l'état. Le registre nomme des chantiers privés : il ne va jamais dans SHAREDDIR.

La base Notion « Chantiers », sous « Suivi de projets », en est la vitrine : trois vues,
l'arbre, ce qui est en cours, et par intervenant. `/registre`, dans une session Claude Code
sur SHAREDDIR, régénère le registre et l'y recopie ; une tâche planifiée de l'application
Claude le fait aussi chaque matin. On ne corrige rien dans Notion.

## Ranger un chantier ailleurs

`/Users/bournez/00-CHANTIERS-CARE` est l'annuaire : le registre y cherche les chantiers,
liens symboliques compris. Un chantier rangé ailleurs y a donc un lien, comme le CV.

```
nouveau-chantier.sh doc NOM --projet ~/2027-PROJET      l'ouvrir dans un projet, finalisé à côté
nouveau-chantier.sh doc NOM --dir ~/2027-PROJET         l'ouvrir ailleurs : le lien est posé
deplacer-chantier.sh -n NOM ~/2027-PROJET               ce que ferait un déplacement
deplacer-chantier.sh NOM ~/2027-PROJET                  le déplacer
deplacer-chantier.sh --apres ~/2027-PROJET/NOM          rattraper un déplacement fait à la main
```

`deplacer-chantier.sh` se lance depuis ton terminal, sessions fermées sur ce chantier (il
refuse sinon, de même si le chantier a des postes). Il déplace le répertoire, tient le lien
de l'annuaire, et renomme le répertoire où Claude Code range la mémoire et les conversations
du chantier, `~/.claude/projects/<chemin>`, pour qu'une session ouverte au nouvel endroit
les retrouve. Un `mv` à la main fait perdre cette mémoire et peut sortir le chantier du
registre : `--apres`, lancé ensuite sur le chantier là où il est, retrouve l'ancien
répertoire de mémoire par le nom du chantier, le renomme ou le verse dans le nouveau, et
pose le lien de l'annuaire si le registre n'atteint plus le chantier (un lien vers le
répertoire qui le contient suffit, jusqu'à trois niveaux).

Rien dans le chantier ne dépend de son emplacement : git, `lib/`, le finalisé, les hooks de
Claude Code et de Codex suivent. Ce qui ne suit pas tient aux applications, qui rangent tout
par chemin : elles redemandent la confiance du répertoire, et les conversations déjà listées
dans l'application de bureau gardent l'ancien chemin. On rouvre le chantier par son vrai
chemin, pas par le lien. Enfin, pour qu'une session ouverte dans SHAREDDIR puisse porter une
correction dans un chantier rangé hors de l'annuaire, le répertoire qui le contient s'ajoute
à `additionalDirectories` et à `allowWrite` dans `SHAREDDIR/.claude/settings.local.json`.

Un chantier rangé sous un répertoire que `~/.claude/settings.json` interdit de lire à Claude
Code (les règles `Read(...)` de `deny`) lui est fermé : aucune session ne peut plus y
travailler, et le registre dressé par Claude Code, celui du matin compris, ne le voit plus.
C'est un archivage, pas un rangement ; `deplacer-chantier.sh` le refuse sans `--force`.

## À plusieurs assistants

Claude Code et Codex travaillent dans le même chantier : un dépôt, **un seul répertoire**,
à tour de rôle. Les règles sont dans `AGENTS.md`, que Codex lit et que `CLAUDE.md` importe ;
chacun signe ses commits de son nom (`Claude-Code`, `Codex`).

```
make qui        qui a été vu ici, les branches, qui a touché quoi en dernier
```

Au début d'une session, le hook de chaque assistant dit si le chantier est libre : un autre
vu depuis moins d'une heure, des fichiers modifiés non commités, un commit tout récent.
Dans ce cas l'assistant me prévient avant de toucher à quoi que ce soit. `make qui` dit
aussi quand la version la plus récente d'un fichier est sur une autre branche que celle de
l'arbre de travail.

Pour faire travailler deux assistants en même temps, ce qui reste l'exception :

```
lib/SHAREDDIR/SCRIPTS/nouveau-poste.sh Codex SUJET       depuis le chantier
lib/SHAREDDIR/SCRIPTS/nouveau-poste.sh --retirer POSTE   une fois la branche intégrée
```

Le poste est un second répertoire du même dépôt, rangé dans
`/Users/bournez/00-CHANTIERS-CARE/POSTES-TEMPORAIRES`, sur sa branche `Codex/SUJET`.

Dans un bloc `rechercheCARE`, chaque assistant signe ce qu'il écrit par `\signeCARE{Nom}`
et répond sous le texte de l'autre sans le réécrire.

## Dans Claude Code (le mode normal)

| Quoi | Comment |
|---|---|
| Début de session | automatique : un hook fournit `make sha` et la fin de NOTES.md à Claude Code. `/reprise` en plus pour un résumé et une proposition |
| Fin de session | `/passation` (ou `/passation remarque libre`) : entrée dans NOTES.md, commit, push. Quand tu arrêtes, ou avant de passer au chat ; pas après chaque petite tâche (Claude Code commite au fil de l'eau) |
| Compiler | `make` (pdflatex, bibtex, makeindex si besoin, pdflatex x2 ; erreurs du .log affichées) |
| L'anglais face à ton style | `=README-STYLE.md` dit quoi demander. `make style` : rapport de `style-anglais.py` sur le document principal, rien n'est modifié (`FICHIER=`, `PROFIL=solo`, `MOTS=`). Chantiers ouverts après le 16 octobre 2026, ou portés |
| Relire sur la tablette | mode d'emploi : `=README-RELECTURE.md`. `make relecture` : `<document>-relecture.pdf`, les mêmes pages, chacune allongée d'une bande grise avec les références citées sur la page et les tournures à revoir, surlignées dans le texte (jaune : tournure d'assistant ; bleu clair : faute ou calque ; pointillé gris : à vérifier) et numérotées dans la marge. `FICHIER=` pour un autre document, `TOURNURES=non` pour les références seules, `MOTS=` comme pour `make style`. Chantiers ouverts après le 19 octobre 2026, ou portés ; ailleurs, `lib/SHAREDDIR/SCRIPTS/relecture.sh DOC.tex` |
| Où en est-on | `make sha` : le sha est l'identifiant du commit courant (`a351890`), plus branche, non commité, non poussé. À citer dans tout échange pour être sûrs de parler de la même version |
| Depuis le téléphone | `claude remote-control --name NOM` dans le répertoire, puis app Claude, onglet Code, session au point vert |

- Les commits de Claude Code sont signés Claude-Code ; les tiens, depuis ton terminal,
  restent à ton nom. Si tu demandes à Claude Code de committer tes propres retouches,
  elles seront signées Claude-Code : commite-les toi-même si la distinction compte.
  Relecture : `git log --author=Claude-Code`.
- Un seul chantier par surface à la fois. Deux sessions Claude Code sur le même chantier :
  `git worktree`, ou `claude remote-control --spawn worktree`.

## Depuis le chat

Le chat ne voit qu'une photo (connaissances du Projet claude.ai synchronisées par le
connecteur GitHub, ou fichiers collés). Il annonce son commit de base ; tu lui donnes le
tien (`make sha`). S'ils diffèrent, Sync now ou colle le fichier à jour avant de discuter.

Ce qu'il écrit revient en patch `chantier-AAAAMMJJ-HHMM.patch` (auteur Claude-Code,
entrée de passation incluse). Dans le chantier : `make am` (dernier patch de ~/Downloads,
ou `make am PATCH=fichier`), ou dire à Claude Code « applique le dernier patch de
~/Downloads ». `make am` tente l'application directe puis, en second recours, `git am --3way`,
et dit quelle voie a réussi. En cas de conflit, git le dit et Claude Code le résout.

Pour un chantier actif dans Claude Code, préférer Remote Control au chat : même session,
même état, rien à synchroniser.

## Répertoire finalisé (tiers)

1. `Makefile.local` du chantier : `DEST = /chemin/du/finalise`.
2. Une fois par finalisé, **depuis le chantier** : `hooks/install.sh /chemin/du/finalise`
   (hook pre-push qui refuse toute trace de Claude, du chantier ou de CARE ; contournement volontaire :
   `git push --no-verify`). Si le finalisé est un sous-répertoire d'un dépôt partagé (un
   dossier par papier), le hook se pose tout seul sur le dépôt qui le contient.
3. `make publier` : compile, assemble ce qui part (le chantier moins `.publier-exclude`,
   plus, à plat, ce que la compilation a lu sous `lib/`, sauf `macros-care.tex`), refuse
   s'il y trouve une macro CARE ou les mots Claude, chantier, CARE, sinon copie dans DEST
   et fait un commit unique **à ton nom**, sans historique. Son message : `make publier
   MSG="intro relue, y_1 défini"`, ou la commande le demande (Entrée : « Mise à jour de
   ... ») ; un assistant doit en écrire un, la commande refuse sinon.
   Quand DEST est un sous-répertoire d'un dépôt partagé, le commit se fait dans le dépôt
   englobant et ne porte que sur DEST : tes modifications ailleurs restent intactes.
   `make publier MIRROR=1` supprime aussi dans DEST ce qui a disparu du chantier.
4. `make importer` : modifications des tiers vers le chantier, puis commit. Refuse si
   l'arbre du chantier n'est pas propre.
5. Jamais de `pull`, `merge`, `push` entre chantier et finalisé, ni de git tapé dans DEST.

## À retenir

- `lib/` (SHAREDDIR, logos) est en lecture seule et non versionné. Une correction de
  style se fait dans `/Users/bournez/public_raw/SHAREDDIR`, puis
  `do-public_raw-update.command` (qui devrait faire `git add -A`).
- Non versionnés, propres à la machine : `Makefile.local`, `figcommons-local.tex`,
  le PDF compilé, `.claude/settings.local.json`.
- `NOTES.md` : ajout seulement, une entrée par session. `passations/` pour les échanges
  gardés tels quels.
- Ce que Claude doit savoir sur ce chantier précisément : rubrique « rappels propres à ce
  chantier » de CLAUDE.md. Ce qui vaut pour tous les chantiers : CONVENTIONS-LATEX.md
  dans SHAREDDIR (importé automatiquement). Ce qui vaut pour toi partout :
  `~/.claude/CLAUDE.md` (lien vers CLAUDE-PERSO.md dans SHAREDDIR).

## Dépannage

| Symptôme | Remède |
|---|---|
| `lib/` absent, styles introuvables | `make deps` |
| Compilation étrange après un changement de style | `make distclean && make` |
| `make` : « % !TEX root absent » | `make texroot` pose la ligne en tête des fichiers inclus |
| Après un déplacement, Codex ne lance plus ses hooks | `.codex/hooks.json` du chantier porte encore un chemin absolu (chantier ouvert avant le 10 octobre 2026) : y recopier celui de `SQUELETTE/.codex/`, puis accepter les hooks dans Codex |
| TeXShop : compiler depuis un fichier inclus ramène la racine ou le PDF devant | `defaults write TeXShop BringPdfFrontOnTypeset NO`, puis quitter et relancer TeXShop |
| Le hook refuse un push du finalisé | auteur ou message avec « Claude », « chantier » ou « CARE » : `git commit --amend --reset-author` ; si c'est voulu, `--no-verify` |
| `make publier` refuse | une macro CARE ou l'un des trois mots dans ce qui partirait : corriger la source (ou le style, dans SHAREDDIR/STYLEDIR), puis relancer ; un « Claude Shannon » légitime dans le texte : `make publier CONTROLE=0`, en connaissance de cause |
| `make am` échoue (conflit) | l'arbre est laissé propre : demander à Claude Code d'appliquer le patch et de résoudre |
| `make am` : « sha1 information is lacking or useless » | patch venu du chat : les blobs d'origine manquent, donc `--3way` seul ne peut pas s'en servir. `make am` tente l'application directe d'abord et ne passe à `--3way` qu'ensuite, en disant quelle voie a réussi ; si les deux échouent, l'arbre reste propre, demander alors à Claude Code d'appliquer le patch |
| `git am` : « previous rebase directory still exists » | reliquat d'un `--3way` interrompu : `git am --abort`, puis `make am` (qui abandonne désormais de lui-même entre deux tentatives) |
| `gh` refuse | `gh auth login` (une fois ; code affiché dans le terminal, à saisir sur github.com) |
| `nouveau-chantier.sh` finit par « ATTENTION : la copie privée sur GitHub n'a pas été faite » | taper la ligne qu'il donne, depuis ton terminal ; si `gh` refuse, `gh auth login` d'abord |
| le hook avertit « ce chantier a perdu le lien avec sa copie » ; `make sha` dit « le lien avec la copie distante est perdu » | taper la commande `git remote add ... && git push -u ...` qu'il donne : elle renoue sans forcer. Pas de `gh repo create`, qui échoue, le nom étant pris |
| `git push` : aucun dépôt distant ; le hook avertit « aucune copie hors de ce disque » | `gh repo create CARE-CHANTIER-NOM --private --source=. --remote=origin --push`, que le hook donne avec le bon nom ; si Olivier n'en veut pas, `- Copie distante : aucune, voulu (AAAA-MM-JJ)` dans `CHANTIER.md` |
| `claude` demande un code par mail | connecter d'abord le navigateur à claude.ai, puis `claude auth login` |
| Claude Code laisse un fichier « A » non commité | c'est le tien (ajouté par toi) : `git commit` depuis ton terminal, à ton nom |
| Le chat parle d'une vieille version | comparer les commits (`make sha`), Sync now, ou passer par Remote Control |
