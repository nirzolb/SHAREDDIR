# Conventions LaTeX (Olivier Bournez)

Tronc commun lu par le chat (via son URL raw) et par Claude Code (importé par le
CLAUDE.md de chaque chantier). Source de vérité : ce fichier, dans SHAREDDIR
(https://github.com/nirzolb/SHAREDDIR, public ; copie locale /Users/bournez/public_raw/SHAREDDIR).

## Fichiers de style et modèles
- Styles dans `STYLEDIR/` : macros.tex, macros-moins-propres.tex, macros-accents.tex,
  macros-markdown.tex, macros-intitules.tex, olivier.sty, expose.sty, expose-new.sty,
  beamerthemeVillers.sty. macros.tex inpute macros-accents.tex, et macros-markdown.tex
  s'il existe (son absence est tolérée). olivier.sty en option [expose] requiert expose.sty
  ET expose-new.sty.
- Modèles dans `LATEX-EXEMPLES/` : tex-minimal.tex (document simple), expose-minimal.tex
  (exposé beamer, thème Villers), cours-minimal.tex (cours, avec entete-cours.tex et
  fin-cours.tex à côté), article-{lipics,lncs,acm,generic}-minimal.tex (articles :
  cible, apxproof, plan, voir CONVENTIONS-ARTICLES.md dans le même dépôt).
- Classes absentes de TeX Live (LIPIcs) dans `STYLEDIR/CLASSES/`, voir son README.
- Tout fichier .tex généré commence par `\input{macros}` puis `\input{macros-moins-propres}`.
- En chantier, tout est accessible par `lib/SHAREDDIR/` (TEXINPUTS et BIBINPUTS réglés par
  le Makefile). Hors chantier (brouillon dans le chat), récupérer les fichiers par
  https://raw.githubusercontent.com/nirzolb/SHAREDDIR/main/STYLEDIR/<fichier> et
  .../LATEX-EXEMPLES/<modèle>.
- Si un fichier de style requis manque au dépôt : créer un stub vide clairement commenté
  et le signaler.

## Compilation
- pdflatex, bibtex, makeindex (pour un cours, si un .idx existe), puis pdflatex deux fois.
  En chantier : `make`.
- Nom du document : en chantier, le fichier principal s'appelle comme le chantier sans le
  préfixe CARE-CHANTIER- (`Raisonner-Sur-ODEs.tex`, d'où `Raisonner-Sur-ODEs.pdf`), jamais
  `main.tex` ; c'est le défaut de `nouveau-chantier.sh` (`--doc` pour un autre nom), et
  `MAIN` dans le Makefile du chantier.
- Tout fichier inclus par `\input` ou `\include` commence par la ligne
  `% !TEX root = <document principal>.tex` (chemin relatif au fichier inclus :
  `../Raisonner-Sur-ODEs.tex` depuis un sous-dossier). TeXShop compile alors le document
  principal depuis le fichier inclus. En chantier, `make` signale les lignes absentes ou
  fausses et `make texroot` les pose (`lib/SHAREDDIR/SCRIPTS/tex-root.py`). [9 octobre 2026]
- Paquets Ubuntu : texlive-fonts-extra, texlive-lang-french, texlive-plain-generic,
  texlive-bibtex-extra, lmodern (plus texlive-latex-extra, texlive-science,
  texlive-pictures pour les exposés).
- Cours : mode travail par défaut (ne définir ni \SAFEMODE ni \DIFFUSIONFINALE) ; version
  de diffusion uniquement sur demande explicite.

## Bibliographie et clés de citation
- Les modèles font `\bibliography{\BIBFILES}`, avec \BIBFILES = @@reference-biblio par
  défaut. Rendre `BIBDESKDIR/@@reference-biblio.bib` accessible (copie locale ou BIBINPUTS ;
  en chantier le Makefile s'en charge), ou faire `\renewcommand\BIBFILES`.
- Toute clé `\cite{xxx}` est vérifiée dans @@reference-biblio.bib
  (https://raw.githubusercontent.com/nirzolb/SHAREDDIR/main/BIBDESKDIR/@@reference-biblio.bib) :
  si la clé y est, l'utiliser exactement, sans supposition ni normalisation. D'autres
  références sont bienvenues si pertinentes ; entre plusieurs versions, préférer celle
  avec doi.

## Logos
- `\FIGCOMMONS` pointe par défaut sur /Users/bournez/lib/LaTeX/Perso/FIG-COMMONS
  (logo_CNRS, logo_LIX, logo_IPP, logo_X_new). Sur une autre machine : logos factices et
  `\providecommand\FIGCOMMONS{...}` avant `\input{macros}` (en chantier, `make deps` le fait
  via figcommons-local.tex), ou `\renewcommand\FIGCOMMONS` après.

## Macros et mise en évidence
- Ne jamais utiliser \IMPORTANT, \SURLIGNE et \SURSURLIGNE, environnement recherche (annotations personnelles
  d'Olivier), mais les préserver là où elles sont.
- Pour une piste à creuser ou une question ouverte, l'équivalent de recherche est
  l'environnement `rechercheCARE` (bandeau « RECHERCHE (CARE) », défini dans
  macros-care.tex, retiré en diffusion finale ; un titre en option, `\begin{rechercheCARE}[titre]`,
  s'affiche en gras au début du bloc). Tous les assistants s'en servent,
  Claude comme Codex : chacun signe ce qu'il y écrit par `\signeCARE{Claude}` ou
  `\signeCARE{Codex}` (date en option : `\signeCARE[5 octobre 2026]{Codex}`), défini
  au même endroit. Pour répondre à ce qu'un autre a écrit, écrire dessous dans le même
  bloc et signer à son tour ; ne jamais réécrire en silence le texte d'un autre. [5 octobre 2026]
- Points importants et « à retenir » : `\IMPORTANTCARE[titre optionnel]{texte}` (bandeau
  bleu, défini dans macros-care.tex, chargé par macros.tex et jamais publié), titres du
  type « Important (CARE) », « À retenir (CARE) », « Point clé (CARE) ». En ligne : \emph
  ou \textbf ; \SOUSLIGNE pour le secondaire.
- Rien de ce qui part vers un finalisé ne parle du chantier, de Claude, de Codex ni de CARE
  (Olivier, 27 septembre 2026 ; Codex ajouté le 5 octobre) : `make publier` refuse tant qu'une source publiée contient
  \IMPORTANTCARE, rechercheCARE, \signeCARE ou l'un des quatre mots. Les retirer avant de
  publier.

## Couleurs (daltonisme protanope)
- Jamais rouge/vert/orange/marron seuls, dans les couleurs LaTeX comme dans les figures et
  graphiques. Privilégier bleu contre jaune contre gris, et doubler la couleur d'un indice
  non coloré (bordure, étiquette, forme, hachures).

## Écriture
- Pas de tirets cadratins ; éviter ce qui trahit un texte de LLM (formules creuses,
  listes à puces systématiques, résumés finaux inutiles). Français par défaut.
- En anglais : STYLE-ANGLAIS.md, dans ce dépôt
  (https://raw.githubusercontent.com/nirzolb/SHAREDDIR/main/STYLE-ANGLAIS.md), la voix
  d'Olivier, ses fautes à corriger et ce qu'un assistant ne doit pas écrire ;
  `SCRIPTS/style-anglais.py` vérifie un texte. [16 octobre 2026]

## Ouvrir un chantier depuis le chat
Quand Olivier dit « on ouvre un chantier » à partir d'un brouillon :
1. Lui poser d'abord, en un seul message, trois questions : le nom du chantier (lettres,
   chiffres, tirets, points ; le script y ajoute le préfixe `CARE-CHANTIER-`, et le tout
   nomme le répertoire et le dépôt GitHub), le type si le brouillon ne le rend pas évident
   (cours, expose, doc), et le chemin du répertoire finalisé s'il en existe déjà un (sinon
   « aucun »).
2. `git clone --depth 1 https://github.com/nirzolb/SHAREDDIR` dans le bac à sable, puis
   `SHAREDDIR/SCRIPTS/nouveau-chantier.sh <type> <nom> --dir <répertoire> --sans-github` :
   le bac à sable n'a pas de quoi créer la copie GitHub, Olivier la crée à l'étape 5.
3. Remplacer le document principal, `<nom>.tex` (le nom sans le préfixe), et ses fichiers
   annexes par le brouillon ; compléter `AGENTS.md` (rubrique « LaTeX, rappels propres à ce
   chantier ») et la première entrée de NOTES.md.
4. Vérifier que `make` passe, puis `make distclean`. Réécrire Makefile.local avec la seule
   ligne `DEST = <chemin>` si un finalisé a été donné, sinon le supprimer. Commit (auteur
   Claude-Code), puis livrer l'archive `CARE-CHANTIER-<nom>.tar.gz`, prise depuis le parent
   pour qu'elle contienne le répertoire :
   `tar czf CARE-CHANTIER-<nom>.tar.gz -C <répertoire> CARE-CHANTIER-<nom>`.
5. Dans le message de livraison, rappeler les commandes à taper, dans l'ordre :
   `cd /Users/bournez/00-CHANTIERS-CARE && tar xzf ~/Downloads/CARE-CHANTIER-<nom>.tar.gz && cd CARE-CHANTIER-<nom>`
   `gh repo create CARE-CHANTIER-<nom> --private --source=. --remote=origin --push` (la copie privée ;
   oubliée, le hook de début de session la rappelle)
   `hooks/install.sh <finalisé>` (seulement si un finalisé existe)
   `make && claude`
   et le rituel : au démarrage, Claude Code reçoit automatiquement l'état du dépôt et la fin
   de NOTES.md (`/reprise` en plus pour un résumé et une proposition) ; `/passation` en fin
   de session ou avant de passer au chat ; `make sha` pour dire où on en est ;
   `make publier` pour pousser vers le finalisé.
