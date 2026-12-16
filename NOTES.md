# Cahier de SHAREDDIR

Une entrée par session, ajout seulement, la plus récente en bas. Le hook de démarrage en
montre les deux dernières ; `/passation` en écrit une nouvelle.

Répartition avec CLAUDE.md : **ici le récit**, ce qui a été fait tel jour et pourquoi ;
**là-bas les règles**. Ce dépôt étant public, les deux le sont.

## 2026-09-25 23h30

**Fait.** SHAREDDIR devient un chantier à son tour, après le CV et la page web. Ajoutés :
`.claude/` avec le hook de démarrage, `/reprise` et `/passation`, un `NOTES.md`, un
`Makefile` à deux cibles, `sha` et `am`, un `CLAUDE.md` propre au dépôt, un `.gitignore`
qu'il n'avait pas, et `passations/`.

Le dépôt avait 48 commits mais aucune de ces pièces, alors qu'il porte le squelette dont
sortent les autres chantiers.

**Décidé.** La signature est `Claude (CARE)`, comme dans les deux autres dépôts ; l'ancien
`Claude-Code` de deux commits n'est pas repris. Le `CLAUDE.md` insiste sur les deux
particularités du lieu : il est public, et le squelette qu'il contient est recopié dans les
chantiers, non lié, donc une correction ne s'y propage pas d'elle-même.

Commitée aussi, à la demande d'Olivier et sous son nom, sa modification de
`CLAUDE-PERSO.md` du 21 septembre, restée en attente : la liste des macros liées vers
STYLEDIR.

Base : greffe en cours, voir le commit qui suit

## 2026-09-25 23h55 (passation)

**Fait.** Le mode d'emploi de chantier devient une pièce du squelette.
`SQUELETTE/=LISEZ-MOI-SUR-CE-CHANTIER.md` est un gabarit à six trous,
`SCRIPTS/nouveau-chantier.sh` y substitue le nom, le type et la date comme il le fait déjà
pour `CLAUDE.md` et `NOTES.md`, le `CLAUDE.md` du squelette charge Claude de le remplir à
la première session puis de le tenir à jour, et sa `passation.md` vérifie qu'il ne reste
pas de trou en silence.

Éprouvé sur un chantier jetable créé dans un répertoire temporaire : le fichier arrive avec
ses trois substitutions faites et ses six questions en attente.

Les huit dépôts existants ont reçu le leur, écrit un par un : celui d'INF412 a été relu et
validé par Olivier avant les autres.

**Décidé.** Ce fichier s'adresse à Olivier, non à Claude. `CLAUDE.md` garde les règles de
travail, `NOTES.md` le récit ; celui-ci répond à « qu'est-ce que je tape, et qu'est-ce que
je risque ». Ses particularités sont celles qui ont coûté du temps, pas une liste
théorique.

**À faire.** Rien d'ouvert ici. La règle du squelette recopié et non lié vaut toujours :
cette pièce-ci n'arrivera pas d'elle-même dans un chantier ouvert avant aujourd'hui, mais
tous l'ont déjà reçue à la main.

Base : 3fe0df0

## 2026-09-27 19h08 (code, depuis CARE-CHANTIER-STACS2027-PRECISION)

**Fait.** Le finalisé se compile seul et ne parle plus du chantier. `SQUELETTE/Makefile` :
`pdflatex -recorder` ; `make publier` recopie à plat dans DEST ce que la compilation a lu
sous `lib/` (classe, logos, macros, biblio, style bibtex, d'après `.fls` et `.blg`), en
retirant des copies les lignes de commentaire qui parlent de Claude, du chantier ou de
CARE, signale ce qui subsiste dans DEST, et commite sous un message neutre (« Mise à jour
de <dossier> ») ; `make importer` recompile d'abord et laisse ces copies dans DEST.
`SQUELETTE/.publier-exclude` : le `=LISEZ-MOI` (page pour Olivier, qui partait chez les
tiers) et `main-*.pdf`. `SQUELETTE/hooks/pre-push-finalise` refuse aussi « chantier » et
« CARE » (mot entier). Éprouvé dans un répertoire jetable : le finalisé de STACS 2027 se
compile sans `lib/` ni TEXMFHOME, en trois versions.

**Décidé.** Olivier, 27 septembre : rien de ce qui part vers un dépôt partagé avec un
tiers ne doit parler du chantier, de Claude ni de CARE. Le mécanisme est générique (liste
déduite du recorder), pas une liste à tenir par chantier.

**À faire.** Porter ces trois fichiers aux autres chantiers ouverts (INF412, PAGE-WEB,
WORKFLOW-OMNIFOCUS-MAIL-DT-DIR, COURS-POUR-MOI, CV) : seul STACS2027-PRECISION les a reçus.
`\IMPORTANTCARE` dans `STYLEDIR/macros.tex` reste la seule trace de CARE qui parte (nom de
macro et titre par défaut « Important (CARE) ») : à renommer si Olivier le veut.

Base : f237bb4

## 2026-09-27 19h30 (code, depuis CARE-CHANTIER-STACS2027-PRECISION, suite)

**Fait.** `\IMPORTANTCARE` et sa boîte quittent `STYLEDIR/macros.tex` pour
`STYLEDIR/macros-care.tex`, que macros.tex charge s'il est là (lien ajouté dans
~/lib/LaTeX/Perso pour les documents hors chantier). `make publier` assemble l'arbre à
publier dans un répertoire temporaire, sans les fichiers de lib/ dont le nom contient
« care » ni la ligne qui les charge, puis REFUSE sans rien copier s'il y trouve une macro ou
un environnement CARE ou l'un des trois mots, en listant les lignes ; `CONTROLE=0` passe
outre en connaissance de cause. Règle écrite dans SQUELETTE/CLAUDE.md, README-CHANTIERS.md,
CONVENTIONS-LATEX.md et CLAUDE-PERSO.md. Portée à STACS2027-PRECISION et au cours « pour
moi » (Makefile, .publier-exclude, hook, CLAUDE.md) et, sur mesure, à INF412 (crible avant
copie, message « Cours N : mise à jour », hook réinstallé dans kelen).

**Décidé.** Olivier, 27 septembre : la règle vaut pour tout projet dont le publié est un
git. Pas de réécriture des sources à la publication ni d'import en fusion : les sources
publiées ne contiennent simplement pas de macro CARE, et publier refuse sinon.

**À faire.** INF412 : les sources déjà dans kelen portent \IMPORTANTCARE (avec un
\providecommand de repli) et le sigle dans deux .sty ; tant qu'elles ne sont pas nettoyées,
`make publier COURS=N` refuse et il faut CONTROLE=0. Renommer la macro côté INF412 est une
session à part. rechercheCARE reste dans macros-moins-propres.tex, à déplacer dans
macros-care.tex si un document qui le charge doit un jour être publié. PAGE-WEB
(`make pousser` vers le site, pas un git) et le CV n'ont pas de publier : la règle n'y est
pas outillée.

Base : 2451801

## 2026-09-27, plus tard le même soir (code, depuis CARE-CHANTIER-STACS2027-PRECISION)

**Fait.** `STYLEDIR/macros-care.tex` définit aussi `\ARETENIR`, la même boîte sous un nom
neutre, titre par défaut « À retenir » : c'est le nom que prend `\IMPORTANTCARE` dans INF412
(décision d'Olivier), dont les fragments portent un `\providecommand` de repli pour kelen.
Le renommage lui-même est dans le chantier INF412.

Base : 84f1afe

## 2026-09-27, encore plus tard (code, depuis CARE-CHANTIER-STACS2027-PRECISION)

**Fait.** `make publier` n'indexe plus dans DEST que les fichiers qu'il a copiés, plus les
suppressions du miroir : ce qu'une compilation sur place y produit (main.axp, main.idx, que
le .gitignore du dépôt partagé n'écarte pas) n'entre plus dans le commit. Constaté ce soir
après une compilation d'Olivier dans le répertoire publié ; éprouvé sur un dépôt jetable
(artefacts présents, reliquat suivi supprimé par MIRROR=1, republication sans changement).
Reporté à STACS2027-PRECISION et au cours « pour moi ».

Base : 16e7f0c

## 2026-10-05 13h20 (code, SHAREDDIR)

**Fait.** Session étalée sur plusieurs jours, tout est déjà poussé.
`rechercheCARE` dans `STYLEDIR/macros-moins-propres.tex` (bandeau « RECHERCHE (CARE) »,
bleu et jaune, retiré en diffusion finale) : l'équivalent de `recherche`, qui reste à
Olivier ; règle écrite dans `CONVENTIONS-LATEX.md` et `CLAUDE-PERSO.md` (6d7531c).
Page de garde : l'heure n'apparaît qu'en brouillon, pas sous `SAFEMODE` ; `\unskip` des
deux côtés, sinon le corps de `\ifnotmodeDIFFUSIONFINALE` laisse une espace devant la
virgule (dcdbe14). Hors dépôt, sur le Mac : les `.bib` principaux et `myfplain.bst` liés
dans `~/Library/texmf/bibtex`, pour que TeXShop les trouve sans `BIBINPUTS` ; et les cinq
`macros*.tex` de `~/lib/LaTeX/Perso`, qui étaient des copies, remplacés par des liens vers
`STYLEDIR` (anciennes copies dans `~/lib/LaTeX/Perso-copies-avant-liens-20260921`).

**Décidé.** `recherche`, `\IMPORTANT`, `\SURLIGNE`, `\SURSURLIGNE` sont à Olivier ; mes
équivalents sont `rechercheCARE` et `\IMPORTANTCARE`, y compris dans les brouillons du
chat. L'heure de compilation sert à distinguer deux tirages du même jour, elle n'a rien à
faire sur un document publié.

**À faire.** `SQUELETTE/Makefile` a changé le 21 septembre (`make am` tente l'application
directe, puis `--3way`, et laisse l'arbre propre en cas d'échec) : les chantiers ouverts en
ont une copie, la correction ne leur est pas parvenue. À leur porter : INF412,
STACS2027-PRECISION, PAGE-WEB, WORKFLOW-OMNIFOCUS-MAIL-DT-DIR, le cours « pour moi ».
Rien d'autre que je sache : ni `SCRIPTS/`, ni le reste du squelette.

**Questions pour Olivier.** Aucune. `.codex/` et `AGENTS.md`, apparus à la racine, sont à
Codex : Olivier les laisse non suivis, ne pas les committer ni les ignorer.

Base : c887fcc

## 2026-10-05 15h42 (code, SHAREDDIR)

**Fait.** Deux chantiers d'outillage, menés avec Olivier, tout est poussé.
Le registre des chantiers : `SCRIPTS/etat-chantiers.sh` écrit `CHANTIERS.md` et
`CHANTIERS.json` hors de ce dépôt, à partir de git (ouverture, dernière activité et son
auteur, ce qui n'est ni commité ni poussé, branches, postes, finalisé) et de la fiche
`CHANTIER.md` de chaque chantier (parent, résumé, journal ouvert, clos, rouvert). La fiche
est dans le squelette, `nouveau-chantier.sh` y écrit le parent (`--parent`,
`--sans-parent`), et les treize dépôts en ont une. Ne comptent comme activité ni les
commits de fiche, ni ceux portés d'une autre session. La base Notion « Chantiers » en est
la vitrine, recopiée par `/registre`.
Le travail à plusieurs assistants : `qui.sh` (qui a été vu, branches, qui a touché quoi,
avertissement au démarrage), `debut-session.sh`, `nouveau-poste.sh` ; dans le squelette,
les règles passent dans `AGENTS.md`, que `CLAUDE.md` importe, `.codex/` est suivi et Codex
y signe Codex, les hooks des deux assistants sont des relais, `make qui` s'ajoute.
`\signeCARE` signe un bloc `rechercheCARE`. `CLAUDE-PERSO.md` s'adresse aux deux
assistants, et `~/.codex/AGENTS.md` est devenu un lien vers lui.
Deux corrections : `rechercheCARE` est défini dans `macros-care.tex` (dans
`macros-moins-propres.tex`, son bandeau faisait refuser `make publier` à tout document qui
le charge, modèle nu compris) ; `make publier` et le hook pre-push refusent aussi le mot
Codex.
Portages, sur l'ordre d'Olivier, chantiers au repos, une entrée « depuis SHAREDDIR » dans
chaque cahier : la fiche dans les treize dépôts ; le Makefile (`make qui`, mot Codex,
`make am` là où il manquait, soit `essai` et WORKFLOW-OMNIFOCUS-MAIL-DT-DIR) dans neuf ; les
règles communes dans les huit chantiers issus du squelette, `make` vérifié dans chacun, ce
qu'ils avaient de propre repris mot pour mot. Essai d'Olivier avec Codex dans le chantier
pilote : message de démarrage reçu, avertissement vu, commits signés Codex. Le second
répertoire que Codex y occupait est retiré.
Hors dépôt : la signature de Codex corrigée dans ses réglages non suivis, ici compris ; les
fichiers remplacés sont copiés dans `~/00-CHANTIERS-CARE/COPIES-AVANT-AGENTS-COMMUN-20261005`.
`CLAUDE.md` : la liste des chantiers, qui n'en nommait que cinq, renvoie au registre.

**Décidé (Olivier).** Un chantier, un dépôt, un seul répertoire, à tour de rôle ; le
simultané seulement sur son ordre, dans un poste temporaire. `main` s'intègre par lui, ou
sur son ordre. Une seule source de règles par chantier, `AGENTS.md`. `recherche` reste à
lui, `rechercheCARE` est à tous les assistants. Le registre est engendré, Notion n'en est
que la vitrine. SHAREDDIR, le CV et `essai` y figurent. Un seul fichier personnel pour les
deux assistants.

**À faire.** Règles communes non portées : INF412, PAGE-WEB, WORKFLOW-OMNIFOCUS-MAIL-DT-DIR
et le CV, chacun dans une session à lui, et SHAREDDIR lui-même. Pour que les hooks déjà
installés dans les finalisés refusent Codex : relancer `hooks/install.sh` ; un chantier a
gardé un hook plus ancien, non touché. Les sessions ouvertes avant le portage ont encore
l'ancien `CLAUDE.md` en mémoire. Trois chantiers ont leur version à jour hors de `main`.

**Questions pour Olivier.** Le crochet que Codex écrit après `\begin{rechercheCARE}`
s'imprime tel quel : en faire un vrai titre ? À quel rythme recopier le registre dans
Notion : à la demande, à chaque passation, ou chaque matin ? `.codex/` et `AGENTS.md`, à la
racine d'ici, sont encore la copie de Codex, non suivie : convertir SHAREDDIR comme les
chantiers ?

Base : 27fc83d

## 2026-10-05 17h08 (code, SHAREDDIR)

**Fait.** Suite de la session close à 15h42, tout est poussé.
Les portages qui restaient : SHAREDDIR passe aux règles communes (`AGENTS.md` que
`CLAUDE.md` importe, `.codex/` suivi, hooks relais) ; INF412, PAGE-WEB,
WORKFLOW-OMNIFOCUS-MAIL-DT-DIR et le CV aussi, à leur façon, leur texte gardé mot pour mot
sous le nom d'`AGENTS.md`, un bloc « Qui travaille ici » ajouté, leur hook de démarrage
conservé ; `hooks/install.sh` relancé pour les trois répertoires finalisés, dont le hook
installé est maintenant celui du chantier et refuse le mot Codex.
Le crochet de `rechercheCARE` devient un titre, en gras au début du bloc. Le registre se
recopie chaque matin dans Notion, par une tâche planifiée de l'application Claude.
`/registre` donne le texte entier de la description de la base : le connecteur ne permet
pas de la relire, et les premières recopies avaient retrouvé le début du texte en fouillant
d'anciennes conversations.
`SCRIPTS/make_bundle_from_github.sh` est refait. `latex_bundle.zip` emporte les dix styles
(cinq manquaient, dont `macros-accents.tex`, que `macros.tex` exige, et `macros-care.tex`),
les cinq modèles, un README et un exemple ; il se compile à l'essai sans les styles
personnels. Le script travaille dans un répertoire temporaire et redonne le même zip tant
que `STYLEDIR` et `LATEX-EXEMPLES` n'ont pas changé. Ses restes de juillet sont retirés :
`SCRIPTS/READY-TO-COMPILE/`, `SCRIPTS/tmp_repo` (un clone du dépôt, entré dans git comme
dépôt imbriqué) et une copie de `macros-markdown.tex`.
Tour des treize dépôts à 16h40 : rien de modifié sans être commité, tout poussé, règles,
réglages et hooks des deux assistants en place, les dix styles trouvés par TeX dans
`STYLEDIR`.
Hors dépôt : textes donnés à Olivier pour ses préférences de Claude chat et pour les
instructions personnalisées de ChatGPT (adresse de la bibliographie avec `@@`,
`macros-care.tex`, `rechercheCARE` signé `\signeCARE{ChatGPT}`).

**Décidé (Olivier).** Le crochet de `rechercheCARE` est un titre. Le registre se recopie
chaque matin. SHAREDDIR suit les mêmes règles que les chantiers. Les restes du script du zip
sortent du dépôt.

**À faire.** Rien à porter aux chantiers : le squelette n'a pas changé depuis 15h42, et le
script du zip n'est appelé par aucun d'eux. La tâche du matin n'a pas encore tourné avec la
consigne corrigée, et n'a jamais eu à écrire une ligne : l'application demandera sans doute
une autorisation ce jour-là. Les conversations ouvertes dans un chantier avant sa conversion
gardent les anciennes règles : en ouvrir de nouvelles. Codex ne fait encore confiance qu'à
deux chantiers ; ailleurs il le demandera à la première ouverture, et rien ne dit que les
réglages du chantier s'appliquent avant. L'application ChatGPT liste encore le second
répertoire, retiré, d'un chantier. Dans les quatre dépôts particuliers, le texte repris mot
pour mot parle encore à Claude seul : à récrire un jour pour les deux assistants. Trois
chantiers ont toujours leur version à jour hors de `main`.

**Questions pour Olivier.** Écrire dans `AGENTS.md` qu'un changement de style oblige à
refaire le zip ? Le zip doit-il emporter aussi la bibliographie et les logos, que
`expose-minimal.tex` va chercher sur le Mac ?

Base : df532dd

## 2026-10-09 19h40 (code)
**Fait.** Règle nouvelle d'Olivier : tout fichier inclus commence par
`% !TEX root = <document principal>.tex`, pour compiler depuis TeXShop. Écrite dans
CONVENTIONS-LATEX.md. `SCRIPTS/tex-root.py` suit les `\input` et `\include` et pose la
ligne (`--verifier` pour seulement lister). Le Makefile du squelette vérifie à chaque `make`
et offre `make texroot` ; `nouveau-chantier.sh` pose les lignes à l'ouverture (essayé sur un
cours jetable : entete-cours.tex et fin-cours.tex les reçoivent). Portage, Makefile et
lignes, commité et poussé dans Raisonner-Sur-ODEs, COURS-POUR-MOI-PETITES-CLASSES et
STACS2027-PRECISION ; fait dans Odes-et-statistiques, à commiter à sa passation.
Hors dépôt : TeXShop réglé chez Olivier par `defaults write TeXShop BringPdfFrontOnTypeset NO`
(noté au dépannage de README-CHANTIERS.md), sans quoi le PDF passe devant le fichier inclus.

**Décidé (Olivier).** La règle, le script, la cible, et le portage aux chantiers libres.

**À faire.** Porter quand ils seront au repos : Information-Et-Precision (branche
claude/entropie-trajet, deux fichiers non commités), Abstraire-Une-Dynamique (sur la branche
Codex/representations-et-limites), ANR-2026 (un fichier non commité, aucun fichier inclus
à compléter), STOC2027 (branche Codex). Les quatre dépôts particuliers ne sont pas touchés.

**Questions pour Olivier.** Aucune.

Base : 325219a

## 2026-10-09 20h15 (code)
**Fait.** `make publier MSG="..."` : le commit du finalisé prend ce message. Sans MSG, la
commande le demande dans un terminal (Entrée garde « Mise à jour de ... ») et refuse
ailleurs ; le message passe le contrôle des traces avant toute copie. Essayé sur un
chantier jetable (refus, mot interdit, apostrophe, terminal par `expect`). Règle dans
CLAUDE-PERSO.md, SQUELETTE/AGENTS.md et README-CHANTIERS.md. Porté dans STACS2027-PRECISION
et Odes-et-statistiques.
**Décidé (Olivier).** Message très court, jamais le même, à la manière du `git log` du
finalisé ; demander à Olivier si on ne voit pas.
**À faire.** ANR-2026 a un finalisé : porter quand il sera au repos. INF412, dépôt
particulier, a aussi un finalisé : à voir avec Olivier. Les autres chantiers n'en ont pas.
**Questions pour Olivier.** Aucune.

Base : 9863ec2

## 2026-10-10 19h45 (code)
**Fait.** Un chantier ne dépend plus de son emplacement. `SQUELETTE/.codex/hooks.json` ne
porte plus son chemin absolu : la commande calcule la racine du dépôt au lancement, et
`nouveau-chantier.sh` n'a plus ce trou à remplir. `nouveau-chantier.sh --dir` range un
chantier hors de l'annuaire `~/00-CHANTIERS-CARE` et y pose un lien, que le registre suit
(`--sans-lien` et `--no-git` n'en posent pas). Nouveau `SCRIPTS/deplacer-chantier.sh` :
refuse si une session est ouverte, si le chantier a des postes ou si la destination est
prise ; déplace, tient le lien de l'annuaire, renomme `~/.claude/projects/<chemin>` ; `-n`
montre sans faire. Textes : README-CHANTIERS.md (« Ranger un chantier ailleurs », une ligne
au dépannage), AGENTS.md, en-tête d'etat-chantiers.sh, =LISEZ-MOI du squelette. Essayé sur
des chantiers jetables (ouverture, déplacements dans les deux sens, registre) ; le refus
pour session ouverte, à blanc sur un chantier réel.
Hors dépôt : Olivier a déplacé ANR-2026 hors de l'annuaire à la main, lien posé, mémoire de
Claude Code renommée ; mémoire renommée aussi pour Odes-et-statistiques, déplacé plus tôt.
Portage du hooks.json dans Odes-et-statistiques (c9b39ed, poussé), où les hooks de Codex ne
tournaient plus.

**Décidé (Olivier).** `~/00-CHANTIERS-CARE` est l'annuaire : un chantier rangé ailleurs y a
un lien. Un chantier se déplace par `deplacer-chantier.sh`, lancé par Olivier.

**À faire.** La nouvelle commande du hook n'a pas été vue tourner dans Codex : le vérifier
dans Odes-et-statistiques avant de la porter ailleurs. Puis porter hooks.json : ANR-2026
d'abord, dont le chemin absolu est faux depuis le déplacement et ne tient que par le lien
(il faut d'abord que son nouveau répertoire soit ajouté à `.claude/settings.local.json`
d'ici) ; ensuite, au repos, Raisonner-Sur-ODEs, COURS-POUR-MOI-PETITES-CLASSES,
STACS2027-PRECISION, Abstraire-Une-Dynamique (branche Codex), Information-Et-Precision
(branche claude), STOC2027 (branche Codex), où le chemin est juste et rien ne presse tant
qu'ils ne bougent pas. Les quatre dépôts particuliers et SHAREDDIR ont aussi un chemin
absolu, juste. À Olivier : la ligne « Chantiers » de CLAUDE-PERSO.md, proposée en session,
que je n'ai pas le droit d'écrire. Restent les portages des deux entrées précédentes.

**Questions pour Olivier.** Le =LISEZ-MOI des chantiers ouverts donne leur chemin
d'ouverture : le corriger au fil des portages, comme fait dans Odes-et-statistiques ?

Base : efca26e

## 2026-10-10 20h15 (code)
**Fait.** Suite de la session précédente, après trois déplacements faits à la main par
Olivier (ANR-2026, Odes-et-statistiques une seconde fois, STACS2027-PRECISION).
`deplacer-chantier.sh --apres CHANTIER` rattrape un déplacement déjà fait : il retrouve
l'ancien répertoire de `~/.claude/projects` par le nom du chantier, le renomme ou le verse
dans le nouveau sans rien écraser, retire un lien de l'annuaire qui ne mène plus nulle part
et en pose un si le registre n'atteint plus le chantier. Le script refuse aussi, sans
`--force`, une destination que `~/.claude/settings.json` interdit de lire à Claude Code. Le
=LISEZ-MOI du squelette ne donne plus l'emplacement du chantier. Essayé sur des chantiers
jetables, et à blanc sur ANR-2026 et Odes-et-statistiques.

**Décidé (Olivier).** Le =LISEZ-MOI des chantiers ouverts se corrige au fil des portages
(règle dans AGENTS.md). Olivier range ses chantiers dans des répertoires de projet et pose
dans l'annuaire un lien vers le répertoire du projet : le registre le suit.

**À faire.** À Olivier, dans son terminal, sessions fermées : `deplacer-chantier.sh --apres`
sur Odes-et-statistiques et sur ANR-2026. STACS2027-PRECISION est rangé sous un répertoire
interdit de lecture à Claude Code : ni session, ni portage, ni registre dressé par Claude
Code tant qu'il y est ; son hooks.json de Codex porte l'ancien chemin. Odes-et-statistiques :
=LISEZ-MOI à corriger (chemin faux), hors de portée d'écriture d'ici. Le reste de l'entrée
précédente tient.

**Questions pour Olivier.** Aucune.

Base : 6b7a1a5

## 2026-10-16 15h41 (chat)
**Fait.** `STYLE-ANGLAIS.md`, la fiche de style pour l'anglais d'Olivier : la cible (sa voix,
fautes corrigées, phrases de plus de 40 mots coupées), trois façons de travailler (correction
minimale par défaut, reprise sur demande, rédaction), ce qui fait sa voix, chiffres à l'appui,
ce qu'il ne faut pas écrire, ses fautes récurrentes, des gabarits, deux exemples, une
vérification en six étapes. Elle vient d'une analyse de ses articles depuis 1996, gardée hors
de ce dépôt, et a été relue contre les données par un second lecteur.
`SCRIPTS/style-anglais.py`, bibliothèque standard seule : compare un .tex (avec ses `\input`),
un .md ou un .txt à la plage habituelle de ses textes, ou de ses textes écrits seul avec
`--profil solo` ; liste les tournures d'assistant, les fautes et calques connus, les phrases
de plus de 40 mots ; `--mots FICHIER` ajoute une liste personnelle, gardée hors du dépôt.
Éprouvé sur onze de ses textes contre l'outil de l'analyse (écarts sous 10 % sur les mesures
principales), sous Python 3.8 à 3.13, moins d'une seconde par article. Sur 28 paragraphes
anciens, leurs versions polies par un assistant sortent de la plage sur 7 mesures, leurs
corrections minimales sur 4.
Renvois depuis CONVENTIONS-ARTICLES.md (§3) et CONVENTIONS-LATEX.md (Écriture) ; une ligne
dans les tables d'AGENTS.md et du =LISEZ-MOI.

**Décidé (Olivier).** La cible est sa voix, fautes corrigées et phrases de plus de 40 mots
coupées : il l'a préférée sur trois tests de réécriture. Par défaut, correction minimale ;
jamais de polissage.

**À faire.** Rien à porter : la fiche, le script et les conventions qui y renvoient sont
atteints par `lib/SHAREDDIR`.

**Questions pour Olivier.** Importer la fiche d'office dans le CLAUDE.md des chantiers
d'article (`@lib/SHAREDDIR/STYLE-ANGLAIS.md`), plutôt qu'un renvoi à suivre ? Une cible
`make style` dans le squelette, qui lance le script sur le document principal ?

Base : 5754df8

## 2026-10-16 15h53 (code) : fin de la session du 10 octobre, après 20h15
**Fait.** Le `hooks.json` de Codex sans chemin absolu est vu tourner dans Codex
(Odes-et-statistiques) : la reprise arrive au premier message, et Codex est noté présent.
L'accord des hooks ne se donne que dans la ligne de commande de Codex (« Hooks need
review », puis « Trust all and continue ») ; dans l'application, `/hooks` est lu comme un
message. Il est lié au chemin et au contenu du fichier : un portage ou un déplacement le
redemande, et sans lui les hooks sont ignorés sans avertissement.
Portés, avec le =LISEZ-MOI sans chemin, et poussés : Odes-et-statistiques (c9b39ed,
dc8f3ff), ANR-2026 (7466e7d, par `make am`), Raisonner-Sur-ODEs (c9d881f),
COURS-POUR-MOI-PETITES-CLASSES (ce108ca). Accords donnés par Olivier dans Codex pour les
quatre. Les répertoires de projet de ces chantiers sont ajoutés aux droits d'écriture de
`.claude/settings.local.json`, non suivi.
`Papers=` est sorti de `~/archives=` : une règle `deny` de Claude Code n'admet pas
d'exception. STACS2027-PRECISION redevient lisible, son lien de l'annuaire est refait, le
registre compte treize dépôts.
`deplacer-chantier.sh --apres` lancé par Olivier sur les sept chantiers déplacés à la main.
Restent sous un ancien nom, pour ANR-2026 et Odes-et-statistiques, des morceaux de
conversation présents des deux côtés, sans effet. Le script dit désormais où la mémoire est
rangée (7dd7b78). L'application de bureau a repris une ancienne conversation depuis le
nouvel emplacement.

**Décidé (Olivier).** `~/archives=` reste interdit en entier, sous-répertoires à venir
compris : ce que Claude Code doit lire en sort. L'accord des hooks de Codex reste à Olivier,
pas à l'assistant qui les a écrits.

**À faire.** Porter le hooks.json dans STACS2027-PRECISION (son répertoire n'est pas dans
les droits d'écriture), Information-Et-Precision et Abstraire-Une-Dynamique (branches de
travail, fichiers non commités), puis l'accord dans Codex pour chacun. À Olivier : la ligne
« Chantiers » de CLAUDE-PERSO.md. Les deux questions de l'entrée du 16 octobre (chat).
Dans `~/.codex/config.toml`, des lignes aux anciens chemins, sans effet.

**Questions pour Olivier.** Aucune de plus.

Base : 0538f5a

## 2026-10-16 16h00 (code)
**Fait.** Entrée de rattrapage pour la fin du 10 octobre (7e1f870). Réponses aux deux
questions de l'entrée du 16 octobre (chat) : `nouveau-chantier.sh article` importe d'office
`STYLE-ANGLAIS.md` dans le CLAUDE.md du chantier et la nomme dans son AGENTS.md, pour Codex
(2310139) ; le Makefile du squelette a `make style`, le rapport de `style-anglais.py` sur le
document principal, avec `FICHIER=`, `PROFIL=solo` et `MOTS=`, hors de `make` par défaut
(cbcd769). Essayé sur un article et un cours jetables : le cours n'importe rien de plus.
`=README-STYLE.md`, à la racine : pour Olivier, quoi demander dans un chantier (correction
minimale, reprise, rédaction) et comment vérifier (75e9b2b).

**Décidé (Olivier).** La fiche est importée d'office dans les articles, pas en version courte.
`make style` est une commodité, pas une vérification de `make`.

**À faire.** Portages, sur ordre, chantier au repos : `make style` (Makefile) dans ANR-2026,
STOC2027 et STACS2027-PRECISION, les chantiers qui écrivent en anglais ; l'import de la fiche
(CLAUDE.md) dans STOC2027 et STACS2027-PRECISION, les deux articles ouverts. Le reste de
l'entrée de 15h53 tient (hooks.json de Codex dans trois chantiers, CLAUDE-PERSO.md).

**Questions pour Olivier.** Aucune.

Base : 75e9b2b

## 2026-10-17 20h03 (code)
**Fait.** Le chat signalait des clés absentes de la bibliographie : il lit la copie de
`BIBDESKDIR` sur GitHub, où `perso.bib` datait du 18 juillet, sans les entrées de l'automne
(`FSTTCS2026`, `NeurIps2026`, `RP2026`). Les trois autres `.bib` publiés étaient à jour.
`SCRIPTS/copie-bib.sh` recopie depuis BibDesk (`~/bibliographie/BIBDESK-DIR=`) les seuls
`.bib` déjà publiés ; `--verifier` dit ce qui est en retard. Essayé : sans référence, il ne
fait rien ; un fichier de plus dans la référence n'entre pas. `do-public_raw-update.command`
le lance avant son commit ; `BIBDESKDIR/do-public_raw-update.command`, qui faisait encore
`git add *`, lance désormais celui de la racine. `SCRIPTS/hook-pre-push.sh` refuse un push
tant que la copie est en retard ; relié par Olivier dans `.git/hooks/pre-push` sur ce Mac.
`perso.bib` recopié et commité au nom d'Olivier (670db55), poussé : GitHub sert les
nouvelles clés. Règle pour les assistants dans AGENTS.md (Publier).

**Décidé (Olivier).** La copie publique de la bibliographie suit BibDesk à chaque
publication, et un push ne part pas sans elle. Les titres de l'automne peuvent être publics.

**À faire.** Sur une autre machine, relier le hook une fois (ligne dans AGENTS.md).
`hastad2001some` manque à toutes les bibliographies : à ajouter dans BibDesk si Olivier la
veut dans la référence. Rien à porter aux chantiers : les deux scripts ne servent qu'ici.
Le reste des entrées du 16 octobre tient.

**Questions pour Olivier.** Aucune.

Base : f55c85a

## 2026-10-19 10h59 (code)
**Fait.** Rien de changé dans le dépôt depuis 891756c. Deux constats. `rp26-extra.bib`, que
citait le chat, est dans le chantier EXPOSE-RP2026 ; ses clés `BCW26neurips` et
`BCCW26fsttcs` viennent des `.bib` des dépôts Overleaf communs avec les coauteurs, et
`perso.bib`, maintenant publié, a les mêmes articles sous `NeurIps2026` et `FSTTCS2026`.
Hors dépôt : la complétion de zsh insérait d'elle-même un choix depuis que `compinit`
tourne vraiment (correction du 1er septembre), à cause d'`auto_menu` et des complétions
`_correct _approximate` écrites autrefois par compinstall ; Olivier a mis dans `~/.zshrc`
`unsetopt auto_menu` et un `completer` sans ces deux-là, vérifié dans un zsh neuf.

**Décidé (Olivier).** La complétion de zsh liste les possibilités et ne choisit plus.

**À faire.** EXPOSE-RP2026 : garder les clés des coauteurs dans `rp26-extra.bib`, ou passer
à celles de `perso.bib` (il ne resterait que `hastad2001some`). Le reste des entrées du 16
et du 17 octobre tient.

**Questions pour Olivier.** Aucune.

Base : 891756c

## 2026-10-19 16h50 (code)
**Fait.** La version de relecture sur tablette de CARE-CHANTIER-SURVEY-2026 devient commune
à tous les chantiers, avec en plus les tournures surlignées (54e3350, aca3082, 5f2bbdd).
`STYLEDIR/relecture/` (relecture.tex et .bst) : sous chaque page, une bande avec les
références citées et les tournures à revoir. Dans la page, fond jaune pour une tournure
d'assistant, bleu clair pour une faute ou un calque, pointillé gris pour un indice faible,
avec un numéro dans la marge. `SCRIPTS/relecture.sh` fait les passages ;
`SCRIPTS/relecture-tournures.py` cherche, d'après `pdftotext -bbox`, ce que connaît
`style-anglais.py`. Rien dans la bibliographie, ni dans une page surtout en français.
`SQUELETTE/Makefile` : `make relecture` (`FICHIER=`, `TOURNURES=non`, `MOTS=`). Essayé sur
des copies : corps, supplément et « mécanismes » de CARE-CHANTIER-SURVEY-2026, exposé
beamer de CARE-CHANTIER-EXPOSE-RP2026, article du modèle générique, cours. Même
pagination, aucun mot déplacé de plus de 0,01 point. Corrigé en chemin : étiquettes beamer
et alpha, titres de section pris pour des questions, chemins hors make. Mode d'emploi pour
Olivier : `=README-RELECTURE.md`. Hors dépôt : une ligne `make relecture` ajoutée à
`~/00-CHANTIERS-CARE/=README-OLIVIER`.

**Décidé (Olivier).** Une seule commande, `make relecture`, pour les références et les
tournures. Les couleurs sont doublées d'un trait et d'une raison écrite dans la bande.

**À faire.** Porter `make relecture` (aca3082) aux chantiers LaTeX ouverts, sur ordre
d'Olivier, un à la fois et au repos : SURVEY-2026, EXPOSE-RP2026, STOC2027, ANR-2026,
Odes-et-statistiques, STACS2027-PRECISION, COURS-POUR-MOI-PETITES-CLASSES-SCHEMAS-DISCRETS-ET-CONTINUS,
Raisonner-Sur-ODEs, Information-Et-Precision, Abstraire-Une-Dynamique (noms du registre).
Pas INF412, PAGE-WEB, WORKFLOW-OMNIFOCUS ni le CV. SURVEY-2026 a déjà sa propre cible
`relecture` dans `Makefile.chantier` : le portage la remplace par des appels au script
commun. En attendant, `lib/SHAREDDIR/SCRIPTS/relecture.sh DOC.tex` marche partout.
Proposé, sans réponse : les cadres de liens de hyperref, rouges et verts, en bleu dans la
relecture.

**Questions pour Olivier.** Aucune.

Base : 5f2bbdd

## 2026-11-24 10h49 (code)
**Fait.** Un chantier s'ouvre maintenant depuis un répertoire de projet, depuis le terminal,
Claude Code ou Codex (6c81153). `nouveau-chantier.sh --projet DIR` range côte à côte le
chantier `CARE-CHANTIER-NOM` et son finalisé `NOM` (créé, `DEST` en chemin absolu dans
`Makefile.local`), avec le lien dans l'annuaire. Le préfixe `CARE-CHANTIER-` s'ajoute s'il
manque. Le script refuse un chantier rangé dans son finalisé. Un lien refusé dans l'annuaire
(session enfermée dans le projet) ou un échec de `gh` ne l'arrêtent plus : il dit quoi
taper. Essayé sur une copie jetable : avant, `make publier MIRROR=1` effaçait les sources
d'un chantier rangé dans son finalisé et `make importer` le recopiait en lui-même ;
`SQUELETTE/Makefile` les fait refuser. `README-CHANTIERS.md` et la table d'`AGENTS.md` à
jour. Olivier a ouvert `CARE-CHANTIER-ENS-LYON-PASCALINE` dans
`~/2026-EXPOSE-ENS-LYON-PASCALINE`, côte à côte : comparé au squelette, il est conforme
(seul lui manque le garde-fou du Makefile, venu après, inutile ici), poussé, au registre
(régénéré, sans recopie dans Notion).
Commit b9725c2 à son nom, comme convenu : le paragraphe qu'il a collé dans
`CLAUDE-PERSO.md`, qui dit aux deux assistants comment ouvrir un chantier partout.

**Décidé (Olivier).** Le chantier et son finalisé se rangent côte à côte dans le projet,
jamais l'un dans l'autre.

**À faire.** Portage : aucun chantier ouvert n'est rangé dans son finalisé (vérifié), le
garde-fou du Makefile n'a donc à aller nulle part ; il pourra suivre le portage de
`make relecture`. Le script vit dans `SCRIPTS/` : rien à porter. Pour l'exposé, avant le
premier `make publier` : `mkdir ~/2026-EXPOSE-ENS-LYON-PASCALINE/ENS-LYON-PASCALINE`, et
remplir `=LISEZ-MOI-SUR-CE-CHANTIER.md` et `CHANTIER.md` à la première session du chantier.
Le reste des entrées du 19 octobre tient.

**Questions pour Olivier.** Aucune.

Base : b9725c2

## 2026-11-24 11h27 (code)
**Fait.** Rien de changé dans le dépôt depuis abdf0b2. Olivier a créé le finalisé
`~/2026-EXPOSE-ENS-LYON-PASCALINE/ENS-LYON-PASCALINE`, à côté du chantier : le mkdir de
l'entrée précédente est fait, l'exposé est prêt pour `make publier`.

**Décidé (Olivier).** Rien de nouveau.

**À faire.** Remplir `=LISEZ-MOI-SUR-CE-CHANTIER.md` et `CHANTIER.md` de
`CARE-CHANTIER-ENS-LYON-PASCALINE` à sa première session. Le reste de l'entrée de 10h49
tient.

**Questions pour Olivier.** Aucune.

Base : abdf0b2

## 2026-12-13 00h15 (code)
**Fait.** Rien de changé dans le dépôt depuis 895aac3. La session n'a porté que sur une
question hors dépôt (connexion d'une tablette au Wi-Fi), sans fichier touché ni suite ici.

**Décidé (Olivier).** Rien de nouveau.

**À faire.** Les entrées du 24 novembre tiennent.

**Questions pour Olivier.** Aucune.

Base : 895aac3

## 2026-12-13 04h56 (code)
**Fait.** Appliqué une consigne venue d'un chantier, puis son rectificatif : qu'aucun
chantier ne reste sans copie hors de ce disque. Huit commits, de 4a727f8 à 103f9f9.
- `nouveau-chantier.sh` : la copie privée sur GitHub devient le défaut, `--sans-github`
  pour s'en passer, `--github` accepté sans effet. Un échec de `gh` finit en bloc
  « ATTENTION », en fin de sortie, avec la commande à taper. La copie créée est vérifiée
  aussitôt (déclarée, suivie par la branche) ; lancé par un assistant, le script lui fait
  demander à Olivier un `make sha` dans son propre terminal.
- `debut-session.sh` : sans dépôt distant, un avertissement fort à chaque session, que seule
  la ligne `- Copie distante : aucune, voulu (date)` de `CHANTIER.md` fait taire. Un dépôt
  envoyé puis privé de sa déclaration de dépôt distant (références `refs/remotes/` restées)
  est dit « lien perdu », avec la commande qui renoue. Message doux pour une branche sans
  suivi.
- `make sha` (`Makefile`, `SQUELETTE/Makefile`) : les trois cas distingués.
- SQUELETTE : `AGENTS.md`, `/reprise`, `/passation` (la question posée une fois, la réponse
  écrite ; le lien perdu sans question), ligne à trou « Copie hors de ce disque » dans
  `=LISEZ-MOI-SUR-CE-CHANTIER.md`, mécanisme expliqué dans `CHANTIER.md`.
- `etat-chantiers.sh` : en tête du registre, les chantiers sans copie, ceux au lien perdu,
  ceux sans copie par décision. JSON inchangé dans sa forme.
- Documentation alignée : `README-CHANTIERS.md`, `=LISEZ-MOI-SUR-CE-CHANTIER.md`,
  `CONVENTIONS-ARTICLES.md`, `CONVENTIONS-LATEX.md` (la voie du chat passe `--sans-github`,
  le bac à sable n'ayant pas de quoi créer la copie), `AGENTS.md`.
- Essais avec un faux `gh` et des dépôts d'essai, contrôle du lien perdu compris (renouer
  marche ; si la copie a avancé ailleurs, git refuse et elle reste intacte). Aucun dépôt
  créé sur GitHub, rien d'écrit dans l'annuaire. Non essayés : une ouverture depuis un vrai
  terminal (le bac à sable refuse les pseudo-terminaux), le lien perdu sans journal de la
  référence. La cause du lien perdu (un bac à sable qui défait `.git/config` ?) n'est pas
  vérifiée.
- Le registre du 13 décembre, lu d'ici, ne compte plus aucun chantier sans copie : les
  rattrapages d'Olivier sont faits.

**Décidé (Olivier).** La copie privée sur GitHub est le défaut de tout chantier neuf. Un
chantier sans copie le dit à chaque session, jusqu'à ce qu'Olivier décide ; sa décision
contraire s'écrit dans la fiche du chantier. Le rattrapage des chantiers existants est son
geste.

**À faire.**
- Sur l'ordre d'Olivier, chantier au repos : porter aux chantiers ouverts la correction du
  squelette (`AGENTS.md` : « Copie hors de ce disque » et « Fin » ; `.claude/commands/`
  `reprise.md` et `passation.md` ; la cible `sha` du `Makefile` ; la ligne « Copie hors de
  ce disque » de `=LISEZ-MOI-SUR-CE-CHANTIER.md`). Cela vaut pour tous les chantiers ouverts
  que donne le registre, hors les quatre dépôts aux règles particulières. Le hook de début
  de session et le registre les atteignent déjà par `lib/SHAREDDIR` : rien à porter pour eux.
- Ancienne incohérence, non corrigée : la voie du chat (`CONVENTIONS-LATEX.md`,
  `README-CHANTIERS.md`) écrit `cd <nom>` et `gh repo create <nom>`, alors que le script
  ajoute le préfixe `CARE-CHANTIER-` ; de même `cd .../00-CHANTIERS-CARE/NOM` dans
  `=LISEZ-MOI-SUR-CE-CHANTIER.md`.

**Questions pour Olivier.**
- `CLAUDE-PERSO.md`, ligne 58, que cette session ne peut pas écrire : remplacer
  « , avec `--github` si je le demande. » par « . Le script crée de lui-même la copie privée
  sur GitHub ; n'ajouter `--sans-github` que si je le demande. Si la fin de sa sortie me
  demande quelque chose (gh a échoué, une vérification à faire dans mon terminal), me le
  recopier. » ?
- Porter le squelette aux chantiers ouverts maintenant, ou au fil de leurs sessions ?
- Corriger l'incohérence du préfixe dans la voie du chat ?

Base : 103f9f9

## 2026-12-13 10h18 (code)
**Fait.** Corrigé, sur l'ordre d'Olivier, l'incohérence du préfixe dans la voie du chat
(35f1299) : l'archive `CARE-CHANTIER-<nom>.tar.gz`, prise depuis le parent, le `cd` et
`gh repo create` portent le nom préfixé, comme le répertoire et le dépôt que crée le script.
Même correction pour le chemin d'un chantier dans `README-CHANTIERS.md` et
`=LISEZ-MOI-SUR-CE-CHANTIER.md`. En passant : le document principal est `<nom>.tex`, et les
rappels propres au chantier se complètent dans `AGENTS.md`. Non essayé depuis le chat.

**Décidé (Olivier).** Rien de plus.

**À faire.** Le portage du squelette aux chantiers ouverts, comme dans l'entrée de 04h56.

**Questions pour Olivier.**
- `CLAUDE-PERSO.md`, ligne 58 : la phrase de l'entrée de 04h56, à remplacer de sa main ;
  ligne 23, `<nom>` pourrait devenir `CARE-CHANTIER-<nom>`.
- `=LISEZ-MOI-SUR-CE-CHANTIER.md` garde une liste « Chantiers ouverts à ce jour » périmée,
  alors que c'est le registre qui la donne : la retirer ?

Base : 35f1299

## 2026-12-13 11h18 (code)
**Fait.**
- `=LISEZ-MOI-SUR-CE-CHANTIER.md` (c52e6f5) : la liste « Chantiers ouverts à ce jour »,
  périmée, renvoie au registre ; le tableau de ce qui se propage sépare `SCRIPTS/`, atteint
  par le lien `lib/SHAREDDIR`, du squelette, recopié.
- `CLAUDE-PERSO.md` (067fbb1, au nom d'Olivier, modifié de sa main) : la copie privée sur
  GitHub par défaut à l'ouverture d'un chantier, `--sans-github` sur demande seulement, la
  fin de la sortie du script à lui recopier ; le chemin d'un chantier porte le préfixe.
- Olivier a mis à la Corbeille `~/Downloads/CHANTIERS-pour-SHAREDDIR`, le paquet du
  2 septembre dont SHAREDDIR est sorti : une vieille copie de `CLAUDE-PERSO.md` y avait été
  ouverte à la place de la bonne. Ses 17 fichiers sont tous dans l'historique git d'ici.

**Décidé (Olivier).** La liste des chantiers n'est tenue que par le registre.

**À faire.** Le portage du squelette aux chantiers ouverts, sur l'ordre d'Olivier, comme dans
l'entrée de 04h56.

**Questions pour Olivier.** Porter le squelette aux chantiers ouverts maintenant, ou au fil
de leurs sessions ?

Base : 067fbb1

## 2026-12-13 12h26 (code)
**Fait.**
- Le type de chantier `gestion` (9ad7458), pour une affaire de la machine ou de la vie
  courante, sans LaTeX ni finalisé : `NOM.md` (modèle `LATEX-EXEMPLES/gestion-minimal.md`),
  `releves/` pour les relevés datés, `scripts/` pour le code, et `make` = `make check`, qui
  vérifie la syntaxe des scripts (shell, Python, JSON, JavaScript si node est là). Le
  squelette reste unique : ce qui diffère est dans des blocs `__SI_LATEX__` / `__SINON__` /
  `__FIN_SI__`, que le script résout. `--dest` est refusé pour ce type, `--projet` ne crée
  pas de finalisé.
- Essayé dans un répertoire temporaire. Les quatre types LaTeX, `article --classe generic`
  et `expose --projet` sortent identiques, octet pour octet, à ceux d'avant ; un chantier
  `doc` complet compile. Un chantier `gestion` passe `make`, `make sha`, `make qui`,
  `make clean`, le hook de démarrage et le registre ; un bloc mal formé arrête le script.
- La documentation (24e2821) : `README-CHANTIERS.md`, `=LISEZ-MOI-SUR-CE-CHANTIER.md`, et
  dans `AGENTS.md` la règle « Les types de chantier ».
- Ouvert dans l'annuaire, à la demande d'Olivier, un premier chantier de ce type ; le
  registre le donne. `gh` a échoué dans le bac à sable de la session (certificat TLS) : la
  copie privée se crée depuis son terminal, par la commande que le script a affichée.

**Décidé (Olivier).** Un type `gestion` plutôt que `doc` pour ces chantiers, sous la forme
proposée : document principal en Markdown, relevés datés, scripts, ni LaTeX ni finalisé.

**À faire.** Rien à porter pour ce type : les chantiers ouverts sont LaTeX, et leur
squelette sort inchangé. WORKFLOW-OMNIFOCUS-MAIL-DT-DIR, fait à la main dans le même
esprit, garde ses règles. Toujours en attente : le portage de l'entrée de 04h56.

**Questions pour Olivier.**
- `CLAUDE-PERSO.md`, règle « Ouvrir un chantier », à reprendre de ta main. La phrase des
  types deviendrait : « TYPE : expose, article (avec `--classe lipics`, `lncs`, `acm` ou
  `generic`), cours, doc, ou gestion pour tenir une affaire de ma machine ou de ma vie
  courante (notes, relevés datés et scripts, sans LaTeX ni finalisé). Si ce que je dis
  n'est aucun des cinq (une note, un rapport, une lettre), proposer le plus proche, doc à
  défaut, et me le faire confirmer ; de même pour le nom, tiré du répertoire s'il manque.
  Un chantier de gestion se range dans l'annuaire, sans `--projet`, sauf si je dis où. »

Base : 24e2821

## 2026-12-13 13h31 (code)
**Fait.**
- Poussé, sur l'accord d'Olivier, les trois commits du type `gestion` (9ad7458, 24e2821,
  5d4107c).
- Le premier chantier de ce type a sa copie privée sur GitHub, créée par Olivier depuis son
  terminal ; `make sha` y répond « Commits non poussés : 0 ».
- `CLAUDE-PERSO.md` (90e169b, au nom d'Olivier, modifié de sa main) : le type `gestion`
  dans la règle « Ouvrir un chantier », et un chantier de gestion se range dans l'annuaire,
  sans `--projet`, sauf indication. La question de l'entrée de 12h26 est réglée.

**Décidé (Olivier).** 90e169b n'est pas poussé : une autre session Claude Code travaille
ici, avec deux commits non poussés (d3dc438 et c0a51c1, `SCRIPTS/etat-publis.py`). Le push
des trois revient à sa passation, après relecture de son diff.

**À faire.** Pousser 90e169b avec les deux commits d'`etat-publis.py`, à la passation de
l'autre session. Rien à porter aux chantiers ouverts pour le type `gestion` (entrée de
12h26). Toujours en attente : le portage de l'entrée de 04h56.

**Questions pour Olivier.** Aucune.

Base : 90e169b

## 2026-12-13 16h19 (code)
**Fait.**
- Contrôle de la chaîne des publications, `SCRIPTS/etat-publis.py` (d3dc438, c0a51c1,
  af72d94) : HAL, ORCID, exceptions, boîte du CV, un mail par écart.
- Copie diffusable du catalogue des papiers acceptés (a9dc0c7), dans
  `~/archives=-OK-CARE/DIFFUSABLE`. Deux tâches du Mac, posées par Olivier
  (`installer-taches-mac.sh`) : le registre des chantiers à 7h20, la copie à 7h30. La tâche
  planifiée qui recopie le registre dans Notion ne relance plus `etat-chantiers.sh`.
- Verrou des sources des papiers et exposés (2cef35a, 1782e2a, 91d82b6) : fermées à Claude
  Code (bac à sable et hook global `garde-sources.py`) et à Codex (profil de permissions de
  `~/.codex/config.toml`), sauf aux chantiers qui ont la clé (`donner-cle.sh`). Posé par
  Olivier ; essai préalable de Codex concluant ; vérifié par Olivier dans l'application
  ChatGPT : refus dans un chantier sans clé, lecture dans un chantier à clé. Le mail du
  matin (ECART ACCES) suit le verrou, les clés et le journal des refus.
- Six clés données, pour Claude Code et pour Codex (`donner-cle.sh --liste`) ; dans chacun
  de ces chantiers, un commit « Clé des sources pour Codex » au nom d'Olivier, non poussé.
  `nouveau-chantier.sh --cle` donne la clé à l'ouverture.
- Incident, 15h29 : un essai de `installer-verrou.sh`, lancé depuis ce dépôt dans le bac à
  sable de la session, a vidé SHAREDDIR (mktemp en échec : le dossier d'essai est devenu le
  dépôt, effacé en sortie). Restauré par Olivier depuis l'instantané Time Machine local de
  14h43. Le commit suivant, caa3bb4, refait en 1782e2a (hook identique à celui installé) ;
  le travail sur Codex rejoué depuis le journal de la session. Défaut corrigé, règle dans
  `AGENTS.md` et dans `CLAUDE-PERSO.md`.
- Au nom d'Olivier : la copie de `perso.bib` (f51c100) et `CLAUDE-PERSO.md`, modifié de sa
  main (615e0df) : le verrou des sources, et les essais qui effacent.

**Décidé (Olivier).** Une clé de plus que prévu, pour un exposé. Codex travaillera aussi
dans des chantiers à clé : d'où les clés de Codex. La tâche Notion change comme ci-dessus.

**À faire.**
- Rien à porter aux chantiers ouverts : les scripts modifiés leur arrivent par le lien
  `lib/SHAREDDIR`, et le SQUELETTE n'a pas changé.
- Les commits de clé des six chantiers partent avec leur passation.
- Codex ne lit la clé que dans un chantier de confiance : à accepter à la première
  ouverture dans Codex, pour les cinq chantiers à clé qui ne le sont pas encore.
- Toujours en attente : le portage de l'entrée de 04h56.

**Questions pour Olivier.**
- Chaque papier accepté doit-il avoir un champ `pdf` ?
- Décisions en attente : VEILLE et les fichiers orphelins du dépôt ; la table des domaines
  et le chantier PILOTAGE ; les quatre éléments HAL en attente dans le chantier du CV ; le
  rattrapage du CV (`./scripthdrweb`, sur ton accord) et la republication de `perso.bib`
  sur le wiki.

Base : 615e0df

## 2026-12-16 11h25 (code)
**Fait.**
- Boîte de SHAREDDIR traitée : deux notes du chantier du CV, rangées dans `traites/` avec
  leur ligne « Traité le ».
- `SCRIPTS/etat-publis.py` (3234fd4) : plus d'alerte sur le champ `pdf` de `perso.bib`
  (`--depuis` et l'exception `pdf` acceptés sans effet) ; comparaison des titres avec HAL
  corrigée (macros gardant leur nom sauf mise en forme et accents, `&` vaut `and`, champ
  `chapter` des chapitres). Liste HAL de 14 à 10, les quatre faux absents sortis, aucun
  entré. Ligne d'`AGENTS.md` alignée.
- Push refusé par le hook pre-push (copie de la bibliographie en retard) : `copie-bib.sh`,
  puis `perso.bib` commité au nom d'Olivier (fd8d758, MZB+94 corrigé dans BibDesk), poussé.

**Décidé (Olivier).** Pas de champ `pdf` systématique dans `perso.bib`. Pas de portage
systématique du squelette : un chantier en retard n'est pas un manque (règle dans
`AGENTS.md`). Le portage de l'entrée du 13 décembre à 04h56 est abandonné.

**À faire.**
- Rien à porter : seul `SCRIPTS/` a changé, atteint par le lien `lib/SHAREDDIR`.
- Hors de ce dépôt : les commits de clé des six chantiers à clé, à leur passation ; la
  confiance de Codex dans cinq d'entre eux.
- Chantier du CV : sept papiers acceptés vraiment absents de HAL, trois sous un autre titre
  ou sans Olivier, sept dépôts HAL absents d'ORCID.

**Questions pour Olivier.** VEILLE et les fichiers orphelins du dépôt ; la table des
domaines et le chantier PILOTAGE ; le rattrapage du CV (`./scripthdrweb`) et la
republication de `perso.bib` sur le wiki.

Base : fd8d758

## 2026-12-16 12h00 (code)
**Fait.** `SCRIPTS/notes-traitees.sh`, appelé par `qui.sh --arrivee` : au début d'une
session, un chantier apprend que ses notes déposées ailleurs ont été traitées (une fois,
avec la ligne « Traité le »), et lesquelles attendent encore. Il passe par `qui.sh`, et non
par `debut-session.sh`, parce que le CV et PAGE-WEB appellent `qui.sh` mais pas
`debut-session.sh`. Essayé dans un dossier jetable : une note traitée dite une fois, une
note en attente à chaque fois, celles des autres ignorées, depuis un poste aussi. Mode
d'emploi des boîtes (`=BOITES/=LISEZ-MOI.md`, hors dépôt) et `AGENTS.md` à jour.

**Décidé (Olivier).** Ce signal au démarrage, en plus du mail TRAITÉ du matin.

**À faire.** Rien à porter. CARE-ET-PROGRAMMATION n'appelle pas `qui.sh` : il ne
verra pas ses notes traitées.

**Questions pour Olivier.** Le zip public des `.tex` (ECART BIB PUBLIQUE, 9 manquants) :
qui le refait ?

Base : 208fbe7

## 2026-12-16 12h30 (code)
**Fait.**
- Zip public des `.tex` Mathpix (`BIBDESKDIR/LATEX-PUBLIS`) : fait à la main par Olivier
  le 20 mai 2026 (Finder), jamais refait. Refait depuis la copie diffusable, sans clé :
  101 puis 110 (7ed2620), puis 112 (bfad979) après la copie diffusable relancée par Olivier.
  Commits au nom d'Olivier. Comment le refaire : `AGENTS.md`, ligne `BIBDESKDIR/` (31a0591).
- Note déposée dans la boîte du CV (Mathpix des papiers de 2026, EuroCG26 mal nommé),
  traitée le jour même par le chantier du CV : NeurIps2026 et CoursEJCIFM20226 au
  catalogue, EuroCG26 renommé, RP2026 et CCCManon2026 en exception. Le signal de
  `notes-traitees.sh` l'a annoncé ici au démarrage : il marche.

**Décidé (Olivier).** Le zip se refait à la main, quand le contrôle du matin le dit en
retard.

**À faire.** Rien à porter. 18 papiers acceptés sans Mathpix, tous de 2024 ou avant : au
chantier du CV (mail ECART PAPIER).

**Questions pour Olivier.** VEILLE et les fichiers orphelins du dépôt ; la table des
domaines et le chantier PILOTAGE ; le rattrapage du CV (`./scripthdrweb`) et la
republication de `perso.bib` sur le wiki.

Base : bfad979
