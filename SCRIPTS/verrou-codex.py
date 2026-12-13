#!/usr/bin/env python3
"""Le verrou des sources des papiers et exposés, côté Codex, qui ne lit pas ~/.claude.

  verrou-codex.py global poser|retirer SOURCE CIBLE   les deux profils de permissions dans le
                                                      config.toml de Codex lu en SOURCE, écrit en CIBLE
  verrou-codex.py projet donner|retirer FICHIER       la clé dans le .codex/config.toml d'un chantier

Le verrou est le profil verrou-sources, choisi pour tous par default_permissions dans
~/.codex/config.toml : le profil ordinaire de Codex (:workspace), moins Papers= et Exposes=.
La clé est le profil cle-sources, le même sans cette fermeture, que choisit le
.codex/config.toml d'un chantier. Dans les deux, le .codex du chantier est en lecture seule :
sans cela, Codex pourrait écrire la clé de son chantier et se la donner. Forme vérifiée le
13 décembre 2026, Codex 0.177.1, par un essai dans un CODEX_HOME jetable.

Le Python du système (3.9) n'a pas de lecteur TOML : on ne touche qu'à des lignes et à des
tables repérées par leur nom, et le reste du fichier passe tel quel. Appelé par
installer-verrou.sh et donner-cle.sh, que lance Olivier.
"""
import os
import re
import sys

V, C = "verrou-sources", "cle-sources"
LIGNE_V = 'default_permissions = "%s"' % V
LIGNE_C = 'default_permissions = "%s"' % C
MARQUE = "# verrou des sources des papiers et exposés (SHAREDDIR/SCRIPTS/installer-verrou.sh)"
MARQUE_C = "# clé des sources des papiers et exposés (SHAREDDIR/SCRIPTS/donner-cle.sh)"


def lire(p):
    try:
        with open(p, encoding="utf-8") as f:
            return f.read().split("\n")
    except FileNotFoundError:
        return []


def ecrire(p, lignes):
    while lignes and not lignes[0].strip():
        lignes.pop(0)
    while lignes and not lignes[-1].strip():
        lignes.pop()
    os.makedirs(os.path.dirname(p) or ".", exist_ok=True)
    tmp = p + ".tmp-verrou"
    with open(tmp, "w", encoding="utf-8") as f:
        f.write("\n".join(lignes) + ("\n" if lignes else ""))
    os.replace(tmp, p)


def nos_tables(s):
    return any(s.startswith("[permissions.%s]" % n) or s.startswith("[permissions.%s." % n) for n in (V, C))


def sans_nous(lignes):
    """Le fichier sans ce qu'une pose précédente y a mis, ni lignes vides au bord : une
    seconde pose donne le même fichier que la première."""
    out, dans = [], False
    for l in lignes:
        s = l.strip()
        if s.startswith("["):
            dans = nos_tables(s)
        if dans or s in (MARQUE, MARQUE_C, LIGNE_V, LIGNE_C):
            continue
        out.append(l)
    while out and not out[0].strip():
        out.pop(0)
    while out and not out[-1].strip():
        out.pop()
    return out


def proteger(nom):
    return ["", '[permissions.%s.filesystem.":project_roots"]' % nom, '"." = "write"', '".codex" = "read"']


def global_(action, source, cible):
    out = sans_nous(lire(source))
    if action == "poser":
        autre = [l.strip() for l in out if re.match(r"^\s*default_permissions\s*=", l)]
        if autre:
            sys.exit("Codex : ses réglages choisissent déjà un profil (%s) ; rien n'est changé." % autre[0])
        a = os.path.join(os.path.expanduser("~"), "archives=-OK-CARE")
        out = ([MARQUE, LIGNE_V, ""] + out
               + ["", "", MARQUE, "[permissions.%s]" % V, 'extends = ":workspace"', "",
                  "[permissions.%s.filesystem]" % V,
                  '"%s/Papers=" = "none"' % a, '"%s/Exposes=" = "none"' % a] + proteger(V)
               + ["", "[permissions.%s]" % C, 'extends = ":workspace"'] + proteger(C))
    ecrire(cible, out)


def projet(action, fichier):
    out = sans_nous(lire(fichier))
    if action == "donner":
        autre = [l.strip() for l in out if re.match(r"^\s*default_permissions\s*=", l)]
        if autre:
            sys.exit("Codex : %s choisit déjà un profil (%s) ; clé Codex non posée." % (fichier, autre[0]))
        out = [MARQUE_C, LIGNE_C, ""] + out
    ecrire(fichier, out)


if __name__ == "__main__":
    a = sys.argv[1:]
    if len(a) == 4 and a[0] == "global" and a[1] in ("poser", "retirer"):
        global_(a[1], a[2], a[3])
    elif len(a) == 3 and a[0] == "projet" and a[1] in ("donner", "retirer"):
        projet(a[1], a[2])
    else:
        print(__doc__.split("\n\n")[1])
        sys.exit(2)
