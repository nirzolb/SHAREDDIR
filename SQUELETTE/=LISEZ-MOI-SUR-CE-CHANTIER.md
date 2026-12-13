# Ce chantier, en une page

Pour Olivier, quand il arrive ici et ne se souvient plus. Les règles de travail détaillées
sont dans `AGENTS.md`, communes à tous mes assistants, le récit des sessions dans `NOTES.md`.

Ce fichier est posé à l'ouverture du chantier, avec des trous. **L'assistant de la
première session le remplit**, et chacun le tient à jour ensuite : dès qu'une sortie, une commande ou un
piège change, il change ici aussi.

## Où je suis

Dépôt privé `__NOM__`. Son emplacement n'est pas écrit ici : il deviendrait faux au premier
déplacement. Le registre des chantiers dit où il est rangé, rien dans le dépôt n'en dépend,
et il se déplace par `lib/SHAREDDIR/SCRIPTS/deplacer-chantier.sh`.

Copie hors de ce disque : __A_REMPLIR : l'adresse du dépôt privé sur GitHub
(`git remote get-url origin`), ou « aucune, voulu » avec la date de ma décision__. Elle ne
__SI_LATEX__
reçoit que ce que git suit : les PDF compilés et les fichiers ignorés n'y sont pas, la
sauvegarde du disque reste nécessaire.
__SINON__
reçoit que ce que git suit : les fichiers ignorés, `.env` et `Makefile.local`, n'y sont
pas ; la sauvegarde du disque reste nécessaire.
__FIN_SI__

__SI_LATEX__
On y travaille __A_REMPLIR : de quoi il s'agit, en une phrase__. Le dépôt est la source de
vérité : tout part d'ici.
__SINON__
On y tient __A_REMPLIR : ce que le chantier gère, en une phrase__. Le dépôt n'est pas la
source de vérité : elle est dans ce qu'on gère. Le dépôt garde ce qu'on en sait, daté, ce
qui a été décidé, et les scripts qui agissent.
__FIN_SI__

Chantier de type `__TYPE__`, ouvert le __DATE__ à partir du squelette de SHAREDDIR.

## La chose à ne pas oublier

__SI_LATEX__
__A_REMPLIR : ce qui n'est vrai que de ce chantier et qu'on oublie toujours. Pour un
document LaTeX ordinaire, il n'y a peut-être rien : écrire alors « Rien de particulier,
c'est un chantier ordinaire. »__
__SINON__
__A_REMPLIR : ce qui n'est vrai que de ce chantier et qu'on oublie toujours, une action
qui ne se défait pas par exemple. S'il n'y a rien, écrire « Rien de particulier. »__
__FIN_SI__

__SI_LATEX__
## Ce qui se passe si je publie

`make publier` copie le chantier dans le **répertoire finalisé**, celui que des tiers
voient, puis y fait un commit unique à mon nom, sans l'historique du chantier.

- répertoire finalisé : __A_REMPLIR : le chemin, ou « aucun pour l'instant »__
- qui le voit : __A_REMPLIR : qui, et par quel chemin__
- ce qui n'y va pas : ce que `.publier-exclude` écarte, dont `AGENTS.md`, `CLAUDE.md` et `NOTES.md`

`make publier MIRROR=1` supprime en plus là-bas ce qui a disparu ici. `make importer`
rapatrie les modifications des tiers. **Jamais de commande git dans le finalisé** : ces
deux cibles sont les seuls passages.

__A_REMPLIR : s'il existe une autre sortie, un serveur, un site, une liste de diffusion,
la décrire ici et dire qui a le droit de la déclencher.__
__SINON__
## Ce qui agit hors du dépôt

Rien ne se publie : ni répertoire finalisé, ni `make publier`. Ce qui sort d'ici, ce sont
les actions sur ce qu'on gère, chacune sur mon ordre et notée dans `NOTES.md` avec de quoi
la défaire.

- ce qui modifie l'état : __A_REMPLIR : les scripts ou les gestes qui changent le compte,
  le service ou la machine, ou « rien pour l'instant »__
- les secrets dont ils ont besoin : __A_REMPLIR : où ils sont rangés (le trousseau, un
  `.env` que git ignore), ou « aucun »__ ; jamais leur valeur dans le dépôt
__FIN_SI__

## Le cycle normal

```
__SI_LATEX__
make            compile, et doit passer avant tout commit
make sha        où j'en suis : commit, branche, non commité, non poussé
make publier    vers le répertoire finalisé
__SINON__
make            vérifie les scripts, et doit passer avant tout commit
make sha        où j'en suis : commit, branche, non commité, non poussé
__FIN_SI__
```

## Les commandes

| | |
|---|---|
__SI_LATEX__
| `make` | compile `__DOC__.tex` en `__DOC__.pdf` : pdflatex, bibtex, makeindex si besoin, pdflatex deux fois |
| `make relecture` | `__DOC__-relecture.pdf`, pour relire sur la tablette : les mêmes pages, chacune allongée d'une bande avec les références citées sur la page et les tournures à revoir, surlignées dans le texte ; il ne part pas vers le finalisé |
__SINON__
| `make` | vérifie la syntaxe des scripts (shell, Python, JSON, JavaScript si node est là) ; passe s'il n'y en a aucun |
__FIN_SI__
| `make sha` | commit courant, branche, modifications non commitées, commits non poussés |
| `make qui` | qui travaille ici (Claude Code, Codex), les branches, qui a touché quoi en dernier |
__SI_LATEX__
| `make deps` | refait `lib/`, à lancer si les styles manquent |
__SINON__
| `make deps` | refait `lib/`, à lancer si le hook de démarrage le réclame |
__FIN_SI__
| `make am` | applique le dernier patch venu du chat |
__SI_LATEX__
| `make publier` / `make importer` | échanges avec le finalisé |
| `make clean` / `make distclean` | ménage |
__SINON__
| `make clean` | ménage |
__FIN_SI__

## Ses particularités

__A_REMPLIR : les pièges qui ont coûté du temps, pas une liste théorique. Les ajouter au
fil des sessions, quand on les rencontre. S'il n'y en a pas encore, écrire « Rien de
signalé pour l'instant. »__

## Si quelque chose tourne mal

__SI_LATEX__
- Styles introuvables, `lib/` absent : `make deps`.
- Compilation étrange après un changement de style : `make distclean && make`.
__SINON__
- `lib/` absent, le hook de démarrage le dit : `make deps`.
- `make` échoue : il nomme le script fautif, à corriger avant de commiter.
__FIN_SI__
- Ce qui a été décidé et pourquoi : `NOTES.md`, du plus ancien au plus récent, et
  `passations/`.
- Ce qui est parti de travers ici : `git log`, `git diff`, le dépôt distant.
