#!/usr/bin/env python3
"""État de la chaîne des publications d'Olivier : de BibDesk à la copie publique, au CV,
à la page web et au catalogue des papiers acceptés. Ne modifie rien de ce qu'il contrôle.

  etat-publis.py                 rapport à l'écran, et ECARTS.md, ECARTS.json écrits dans
                                 l'annuaire des chantiers, ~/00-CHANTIERS-CARE
  etat-publis.py --sans-ecrire   rapport à l'écran seulement
  etat-publis.py --sans-reseau   ne va pas chercher perso.bib sur la page web
  etat-publis.py --depuis 2025   sans effet depuis le 16 décembre 2026 (l'alerte sur le
                                 champ pdf est retirée), accepté pour les appels anciens
  etat-publis.py --idhal ID      compare aussi les papiers à HAL, et HAL à ORCID ; l'ORCID
                                 est celui que HAL rattache à l'idHal. L'identifiant n'est
                                 pas écrit ici : c'est la tâche du matin qui le donne

Un écart est une différence qui demande un geste : dans quel chantier, ou de la main
d'Olivier, chaque écart le dit. ECARTS.json garde le jour où chacun a été vu pour la
première fois ; la tâche du matin en fait un mail par écart, avec son âge. Rien de ce
rapport n'entre dans SHAREDDIR, qui est public.

Les contrôles :
- ECART BIB PUBLIQUE : la copie SHAREDDIR/BIBDESKDIR en retard sur BibDesk
  (copie-bib.sh --verifier), ou le zip public des .tex en retard sur le catalogue.
- ECART CV : les fichiers que le CV extrait de perso.bib ne sont plus ce qu'en tireraient
  aujourd'hui ses scripts, ~/bibliographie/SCRIPTS, relancés ici dans un dossier
  temporaire ; ou le CV n'a pas été recompilé depuis la dernière extraction.
- ECART PAGE WEB : le perso.bib en ligne diffère de celui de BibDesk, ou des entrées n'ont
  pas le champ topics dont les pages ont besoin.
- ECART PAPIER : un papier accepté sans son .tex au catalogue. Un papier sans champ pdf
  dans perso.bib n'est pas un manque (Olivier, 16 décembre 2026) : ce n'est plus signalé.
- ECART HAL : un papier accepté absent de HAL, ou un dépôt HAL absent d'ORCID.
- ECART COPIE DIFFUSABLE : la copie diffusable du catalogue, ~/archives=-OK-CARE/DIFFUSABLE,
  pas remise au niveau depuis plus de deux jours, ou en retard sur le catalogue quand celui-ci
  est lisible.
- ECART ACCES : le verrou des sources des papiers et exposés (installer-verrou.sh) n'est pas
  posé, ou son hook n'est plus celui de SHAREDDIR ; une clé incomplète ; et, sur les dernières
  24 heures, les refus et les alertes que le hook de garde a notés dans son journal.
- FAIT EN ATTENTE, DEMANDE EN ATTENTE : une note déposée dans une boîte de chantier,
  ~/00-CHANTIERS-CARE/=BOITES/<chantier>/, et pas encore rangée dans son sous-dossier
  traites/ ; FAIT EN ATTENTE pour la boîte du CV, qui reçoit les faits pour le CV, DEMANDE EN
  ATTENTE pour les autres. Un nom qui commence par « . » ou « = » n'est pas une note.
- TRAITÉ : une note rangée dans le traites/ d'une boîte depuis le contrôle précédent. Ce
  n'est pas un écart : le mail, qui recopie sa ligne « Traité le », ne vient qu'une fois.
  ECARTS.json garde les notes déjà annoncées.

Ce que seul Olivier peut dire, qu'un papier n'aura pas de .tex ou n'ira pas sur HAL, et
pourquoi, est écrit dans le chantier du CV, exceptions-publis.tsv : ces papiers ne sont
plus signalés.

Code de sortie : 0 sans écart, 1 avec écart, 2 sur une erreur d'usage.
"""
import datetime
import json
import os
import re
import shlex
import subprocess
import sys
import tempfile
import unicodedata
import zipfile

H = os.path.expanduser("~")
BIBDESK = os.path.join(H, "bibliographie", "BIBDESK-DIR=")
PERSO = os.path.join(BIBDESK, "perso.bib")
SCRIPTS_BIB = os.path.join(H, "bibliographie", "SCRIPTS")
EXTRAITS = os.path.join(H, "bibliographie", "BIBFILES-GENERATED-BY-SCRIPTS")
CV = os.path.join(H, "CURRICULUM-VITAE=")
CV_PDF = [os.path.join(CV, "CV-DEVELOPPE="), os.path.join(CV, "CV-COMMENTE=")]
EXCEPTIONS = os.path.join(CV, "exceptions-publis.tsv")
BOITE_CV = "CURRICULUM-VITAE="   # le nom de la boîte du CV, dans ANNUAIRE/=BOITES
API_HAL = "https://api.archives-ouvertes.fr"
API_ORCID = "https://pub.orcid.org/v3.0"
URL_WEB = "https://www.lix.polytechnique.fr/~bournez/uploads/Main/perso.bib"
ARCHIVES = os.path.join(H, "archives=-OK-CARE")
# La copie diffusable d'abord : quand les sources seront verrouillées, c'est la seule lisible.
CATALOGUES = [os.environ.get("DIFFUSABLE") or os.path.join(ARCHIVES, "DIFFUSABLE"),
              os.path.join(ARCHIVES, "Papers=", "=CAT-CP-FINAL-PDF-ETOILE-DANS-CE-DIRECTORY")]
TEX = "CAT-DE-TEX-PUBLIES-RENOMMES-AVEC-CLE-PERSO-POINT-BIB"
MATHPIX = "MATH-PIXS-DE-PDFS"
SHARED = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ZIP_PUBLIC = os.path.join(SHARED, "BIBDESKDIR", "LATEX-PUBLIS", TEX + ".zip")
ANNUAIRE = os.path.join(H, "00-CHANTIERS-CARE")
# Le verrou des sources ; GARDE_* et VERROU_* ne servent qu'aux essais, comme dans ses scripts.
REGLAGES = os.environ.get("VERROU_REGLAGES") or os.path.join(H, ".claude", "settings.json")
HOOK_GARDE = os.path.join(os.environ.get("VERROU_HOOKS") or os.path.join(H, ".claude", "hooks"),
                          "garde-sources.py")
CLES = os.environ.get("GARDE_CLES") or os.path.join(H, ".claude", "cles-sources.txt")
JOURNAL_GARDE = os.environ.get("GARDE_JOURNAL") or os.path.join(H, ".claude", "garde-sources.log")
_A = os.environ.get("GARDE_ARCHIVES") or "~/archives=-OK-CARE"
ARBRES_VERROU = [_A + "/Papers=", _A + "/Exposes="]
CODEX_REGLAGES = os.environ.get("VERROU_CODEX") or os.path.join(H, ".codex", "config.toml")
LIGNE_VERROU_CODEX = 'default_permissions = "verrou-sources"'
LIGNE_CLE_CODEX = 'default_permissions = "cle-sources"'

CHANTIER_CV = "le chantier du CV, ~/CURRICULUM-VITAE="
CHANTIER_WEB = "le chantier CARE-CHANTIER-PAGE-WEB"
CHANTIER_SHARED = "SHAREDDIR, ~/public_raw/SHAREDDIR"

ACCEPTES = {"article", "inproceedings", "conference", "incollection", "inbook", "book"}


def tilde(p):
    return "~" + p[len(H):] if p.startswith(H + "/") else p


# ---- lecture de BibTeX, juste assez pour comparer des entrées ----

def _valeur(t, i):
    """Lit une valeur de champ à partir de t[i] ; rend (valeur, position suivante)."""
    morceaux = []
    while i < len(t):
        while i < len(t) and t[i].isspace():
            i += 1
        if i >= len(t):
            break
        c = t[i]
        if c == "{":
            n, j = 1, i + 1
            while j < len(t) and n:
                n += {"{": 1, "}": -1}.get(t[j], 0)
                j += 1
            morceaux.append(t[i + 1:j - 1])
            i = j
        elif c == '"':
            n, j = 0, i + 1
            while j < len(t) and not (t[j] == '"' and n == 0):
                n += {"{": 1, "}": -1}.get(t[j], 0)
                j += 1
            morceaux.append(t[i + 1:j])
            i = j + 1
        else:
            m = re.match(r"[^,#\s}]+", t[i:])
            morceaux.append(m.group(0) if m else "")
            i += len(m.group(0)) if m else 1
        while i < len(t) and t[i].isspace():
            i += 1
        if i < len(t) and t[i] == "#":
            i += 1
            continue
        break
    return " ".join(" ".join(morceaux).split()), i


def entrees(texte):
    """{clé: (type, {champ: valeur})}, sans @comment, @string ni @preamble."""
    res, i = {}, 0
    for m in re.finditer(r"@\s*(\w+)\s*\{", texte):
        if m.start() < i:
            continue
        n, j = 1, m.end()
        while j < len(texte) and n:
            n += {"{": 1, "}": -1}.get(texte[j], 0)
            j += 1
        i = j
        typ = m.group(1).lower()
        if typ in ("comment", "string", "preamble"):
            continue
        corps = texte[m.end():j - 1]
        cle, _, reste = corps.partition(",")
        champs, k = {}, 0
        while k < len(reste):
            mm = re.compile(r"\s*,?\s*([\w.:+-]+)\s*=\s*").match(reste, k)
            if not mm:
                break
            v, k = _valeur(reste, mm.end())
            champs[mm.group(1).lower()] = v
        res[cle.strip()] = (typ, champs)
    return res


def lire(p):
    with open(p, encoding="utf-8", errors="replace") as f:
        return f.read()


def difference(a, b):
    """Ce qui distingue deux jeux d'entrées : clés en plus, en moins, modifiées."""
    ea, eb = entrees(a), entrees(b)
    plus = sorted(set(eb) - set(ea))
    moins = sorted(set(ea) - set(eb))
    modif = []
    for k in sorted(set(ea) & set(eb)):
        if ea[k] != eb[k]:
            ta, ca = ea[k]
            tb, cb = eb[k]
            ch = sorted(c for c in set(ca) | set(cb) if ca.get(c) != cb.get(c))
            modif.append("%s (%s)" % (k, ", ".join(ch) if ch else "type"))
    return plus, moins, modif


def resume(plus, moins, modif, quoi_plus, quoi_moins):
    out = []
    if plus:
        out.append("%s : %s" % (quoi_plus, ", ".join(plus)))
    if moins:
        out.append("%s : %s" % (quoi_moins, ", ".join(moins)))
    if modif:
        out.append("modifiées : %s" % ", ".join(modif))
    return out


# ---- les contrôles ----

def bib_publique(ecarts, verifs):
    r = subprocess.run(["bash", os.path.join(SHARED, "SCRIPTS", "copie-bib.sh"), "--verifier"],
                       capture_output=True, text=True)
    retard = [l.split(":", 1)[1].strip() for l in r.stdout.splitlines() if "en retard" in l]
    details = ["en retard sur BibDesk : %s" % f for f in retard]
    verifs.append(("copie publique des .bib", "en retard" if retard else "à jour"))
    cat = catalogue()
    if cat and os.path.isfile(ZIP_PUBLIC):
        with zipfile.ZipFile(ZIP_PUBLIC) as z:
            dans_zip = {os.path.basename(n) for n in z.namelist()
                        if n.endswith(".tex") and "__MACOSX" not in n}
        au_cat = {f for f in os.listdir(os.path.join(cat, TEX)) if f.endswith(".tex")}
        manque = sorted(au_cat - dans_zip)
        verifs.append(("zip public des .tex", "%d sur %d .tex du catalogue" % (len(au_cat) - len(manque), len(au_cat))))
        if manque:
            details.append("le zip public BIBDESKDIR/LATEX-PUBLIS n'a pas %d des %d .tex du catalogue : %s"
                           % (len(manque), len(au_cat), ", ".join(manque)))
    if details:
        ecarts.append({
            "type": "ECART BIB PUBLIQUE",
            "chantier": CHANTIER_SHARED,
            "demande": "Mettre la copie publique au niveau : SCRIPTS/copie-bib.sh pour les .bib, "
                       "le zip du catalogue pour les .tex, puis relire le diff et publier "
                       "(do-public_raw-update.command).",
            "details": details})


def extraction_cv(tmp):
    """Relance les extractions du CV, telles que ses scripts les écrivent, dans tmp.
    Rend {nom de fichier: chemin dans tmp}, ou None si c'est impossible."""
    tout = os.path.join(SCRIPTS_BIB, "biblio-perso-extract-all.command")
    if not os.path.isfile(tout):
        return None
    with open(tout, encoding="latin-1") as f:
        noms = [l.strip() for l in f if l.strip().endswith(".command") and not l.lstrip().startswith("#")]
    produits = {}
    for nom in noms:
        with open(os.path.join(SCRIPTS_BIB, nom), encoding="latin-1") as f:
            lignes = [l.strip() for l in f if l.strip().startswith("bibtool ")]
        for l in lignes:
            args = [os.path.expanduser(a) if a.startswith("~/") else a for a in shlex.split(l)]
            if "-o" not in args:
                continue
            o = args.index("-o") + 1
            if os.path.dirname(args[o]) != EXTRAITS:
                continue  # n'écrire nulle part ailleurs que dans tmp
            args = [os.path.join(tmp, a[len(EXTRAITS) + 1:]) if a.startswith(EXTRAITS + "/") else a
                    for a in args]
            r = subprocess.run(args, capture_output=True, text=True)
            if r.returncode == 0 and os.path.isfile(args[o]):
                produits[os.path.basename(args[o])] = args[o]
    return produits


def cv(ecarts, verifs):
    details = []
    with tempfile.TemporaryDirectory() as tmp:
        try:
            produits = extraction_cv(tmp)
        except FileNotFoundError:
            produits = None
        if not produits:
            verifs.append(("extractions du CV", "non vérifiées (bibtool ou ~/bibliographie/SCRIPTS manquent)"))
        else:
            for nom in sorted(produits):
                actuel = os.path.join(EXTRAITS, nom)
                neuf = lire(produits[nom])
                if not os.path.isfile(actuel):
                    details.append("%s : absent, alors que les scripts le produisent" % nom)
                elif lire(actuel) != neuf:
                    plus, moins, modif = difference(lire(actuel), neuf)
                    d = resume(plus, moins, modif, "entrées à ajouter", "entrées à retirer")
                    details.append("%s : %s" % (nom, "; ".join(d) if d else "mise en forme différente"))
            verifs.append(("extractions du CV", "%d fichiers en retard sur perso.bib" % len(details)
                           if details else "à jour (%d fichiers)" % len(produits)))
    extr = [os.path.join(EXTRAITS, f) for f in os.listdir(EXTRAITS) if f.endswith(".bib")] \
        if os.path.isdir(EXTRAITS) else []
    pdfs = [os.path.join(d, f) for d in CV_PDF if os.path.isdir(d) for f in os.listdir(d) if f.endswith(".pdf")]
    if extr and pdfs:
        t_extr = max(os.path.getmtime(p) for p in extr)
        t_pdf = max(os.path.getmtime(p) for p in pdfs)
        jour = lambda t: datetime.datetime.fromtimestamp(t).strftime("%d/%m/%Y %H:%M")
        verifs.append(("compilation du CV", "dernière le %s, extraction le %s" % (jour(t_pdf), jour(t_extr))))
        if t_pdf < t_extr:
            details.append("le CV n'a pas été recompilé depuis la dernière extraction (%s)" % jour(t_extr))
    if details:
        ecarts.append({
            "type": "ECART CV",
            "chantier": CHANTIER_CV,
            "demande": "« perso.bib a changé : relance les extractions "
                       "(~/bibliographie/SCRIPTS/biblio-perso-extract-all.command), recompte les "
                       "décomptes écrits à la main, puis prépare la recompilation. » La compilation "
                       "publie le CV sur le serveur du LIX : elle attend ton feu vert.",
            "details": details})


def page_web(ecarts, verifs, reseau):
    details = []
    perso = lire(PERSO)
    sans = sorted(k for k, (t, c) in entrees(perso).items() if not c.get("topics"))
    if sans:
        details.append("%d entrées de perso.bib sans champ topics, rangées par la page dans "
                       "« Not covered by previous categories » : %s" % (len(sans), ", ".join(sans)))
    if not reseau:
        verifs.append(("perso.bib en ligne", "non vérifié (--sans-reseau)"))
    else:
        r = subprocess.run(["curl", "-sS", "-f", "--max-time", "40", URL_WEB],
                           capture_output=True)
        if r.returncode != 0 or not r.stdout:
            verifs.append(("perso.bib en ligne", "non vérifié : %s"
                           % (r.stderr.decode(errors="replace").strip() or "réponse vide")))
        else:
            en_ligne = r.stdout.decode("utf-8", errors="replace")
            if r.stdout == open(PERSO, "rb").read():
                verifs.append(("perso.bib en ligne", "identique à BibDesk"))
            else:
                plus, moins, modif = difference(en_ligne, perso)
                d = resume(plus, moins, modif, "à ajouter en ligne", "en ligne seulement")
                verifs.append(("perso.bib en ligne", "diffère de BibDesk"))
                details.append("le perso.bib en ligne diffère de celui de BibDesk : %s"
                               % ("; ".join(d) if d else "mise en forme seulement"))
    if details:
        ecarts.append({
            "type": "ECART PAGE WEB",
            "chantier": CHANTIER_WEB,
            "demande": "Les topics manquants se complètent dans perso.bib, avec le chantier du CV. "
                       "La republication de perso.bib sur le wiki (uploads/Main/perso.bib) se "
                       "prépare dans le chantier de la page web, et c'est toi qui la lances.",
            "details": details})


def catalogue():
    for c in CATALOGUES:
        if os.path.isdir(os.path.join(c, TEX)):
            try:
                os.listdir(os.path.join(c, TEX))
                return c
            except OSError:
                pass
    return None


def exceptions(verifs, connues):
    """{clé: {contrôle}} d'après exceptions-publis.tsv : clé, contrôle, raison."""
    exc, inconnues = {}, []
    try:
        lignes = open(EXCEPTIONS, encoding="utf-8").read().splitlines()
    except OSError:
        verifs.append(("exceptions", "pas de fichier %s" % tilde(EXCEPTIONS)))
        return exc
    for l in lignes:
        if not l.strip() or l.lstrip().startswith("#"):
            continue
        champs = [c.strip() for c in l.split("\t")]
        if len(champs) >= 2:
            exc.setdefault(champs[0], set()).add(champs[1])
            if champs[0] not in connues:
                inconnues.append(champs[0])
    verifs.append(("exceptions", "%d entrées%s" % (len(exc), ", dont clés absentes de perso.bib : "
                                                  + ", ".join(inconnues) if inconnues else "")))
    return exc


def excepte(exc, k, controle):
    return bool(exc.get(k, set()) & {controle, "tout"})


def acceptes():
    """Les papiers acceptés de perso.bib : [(année ou 0, clé, champs)], du plus récent."""
    res = []
    for k, (t, c) in entrees(lire(PERSO)).items():
        lieu = (c.get("journal", "") + " " + c.get("booktitle", "")).lower()
        if t not in ACCEPTES or "submitted" in lieu or "SUBMITTED" in c.get("specialpubliliste", ""):
            continue
        an = re.match(r"\d{4}", c.get("year", ""))
        res.append((int(an.group(0)) if an else 0, k, c))
    res.sort(key=lambda x: (-x[0], x[1].lower()))
    return res


def papiers(ecarts, verifs, depuis, exc):
    cat = catalogue()
    tous = acceptes()
    if not cat:
        verifs.append(("catalogue des papiers acceptés", "illisible ou absent"))
        texs = mpx = None
    else:
        texs = os.listdir(os.path.join(cat, TEX))
        mpx = os.listdir(os.path.join(cat, MATHPIX)) if os.path.isdir(os.path.join(cat, MATHPIX)) else []
        verifs.append(("catalogue des papiers acceptés", tilde(cat)))
    sans_tex = []
    for an, k, c in tous:
        n = re.escape(re.sub(r"[:/]", "_", k))
        if texs is not None and not excepte(exc, k, "tex") \
                and not any(re.match(r"\d{4}-%s(-.*)?\.tex$" % n, f) for f in texs) \
                and not any(re.match(r"\d{4}-%s(-|$)" % n, f) for f in mpx):
            sans_tex.append(k)
    verifs.append(("papiers acceptés", "%d, dont %d sans .tex au catalogue" % (len(tous), len(sans_tex))))
    details = []
    if sans_tex:
        details.append("sans .tex Mathpix au catalogue : %s" % ", ".join(sans_tex))
    if details:
        ecarts.append({
            "type": "ECART PAPIER",
            "chantier": CHANTIER_CV,
            "demande": "Pour chaque papier : déposer le PDF accepté au catalogue, en tirer le .tex "
                       "Mathpix nommé ANNÉE-CLÉ. La copie diffusable du catalogue se remet au niveau d'elle-même "
                       "le lendemain matin.",
            "details": details})


def notes_de(d):
    """Les notes d'un dossier : « . » et « = » en tête sont des fichiers du système et des
    modes d'emploi, pas des notes."""
    try:
        return sorted(f for f in os.listdir(d) if f[:1] not in (".", "=") and os.path.isfile(os.path.join(d, f)))
    except OSError:
        return []


def titre_et_traite(p):
    """Le titre d'une note (sa ligne « # ») et ses lignes « Traité le »."""
    try:
        lignes = [l.strip() for l in open(p, encoding="utf-8")]
    except (OSError, UnicodeDecodeError):
        return "", []
    titre = next((l[2:].strip() for l in lignes if l.startswith("# ")), "")
    return titre, [l.lstrip("- ").strip() for l in lignes if l.lstrip("- ").startswith("Traité le")]


def boites(ecarts, verifs, deja):
    """Les notes en attente de chaque boîte, et les notes traitées depuis le contrôle
    précédent ; DEJA, les notes traitées déjà annoncées. Rend toutes les notes traitées."""
    racine = os.environ.get("CARE_BOITES") or os.path.join(ANNUAIRE, "=BOITES")  # CARE_BOITES : essais
    if not os.path.isdir(racine):
        verifs.append(("boîtes des chantiers", "pas encore ouvertes"))
        return set()
    try:
        registre = {os.path.basename(os.path.realpath(os.path.expanduser(c.get("chemin", "")))): c["chemin"]
                    for c in json.load(open(os.path.join(ANNUAIRE, "CHANTIERS.json")))["chantiers"]}
    except (OSError, ValueError, KeyError, TypeError):
        registre = {}
    noms = sorted(b for b in os.listdir(racine) if b[:1] not in (".", "=") and os.path.isdir(os.path.join(racine, b)))
    traitees, attente = set(), 0
    for b in noms:
        d = os.path.join(racine, b)
        qui = CHANTIER_CV if b == BOITE_CV else "le chantier %s%s" % (
            b, ", " + tilde(os.path.expanduser(registre[b])) if b in registre else "")
        notes = notes_de(d)
        attente += len(notes)
        if notes:
            ecarts.append({
                "type": "FAIT EN ATTENTE" if b == BOITE_CV else "DEMANDE EN ATTENTE pour %s" % b,
                "chantier": qui,
                "demande": ("« Traite la boîte du CV » : reporter chaque fait dans le CV ou dans "
                            "perso.bib, puis ranger la note dans traites/." if b == BOITE_CV else
                            "« Traite ta boîte » : faire ce que demande chaque note, ajouter à sa fin "
                            "une ligne « Traité le AAAA-MM-JJ : » avec ce qui a été fait, puis la ranger "
                            "dans traites/. Mode d'emploi : ~/00-CHANTIERS-CARE/=BOITES/=LISEZ-MOI.md."),
                "details": ["%s%s, déposée le %s" % (
                    f, " : " + titre_et_traite(os.path.join(d, f))[0] if titre_et_traite(os.path.join(d, f))[0] else "",
                    datetime.datetime.fromtimestamp(os.path.getmtime(os.path.join(d, f))).strftime("%d/%m/%Y"))
                    for f in notes]})
        neuves = []
        for f in notes_de(os.path.join(d, "traites")):
            cle = b + "/" + f
            traitees.add(cle)
            if cle not in deja:
                titre, faits = titre_et_traite(os.path.join(d, "traites", f))
                neuves.append("%s%s. %s" % (titre or f, " (%s)" % f if titre else "",
                                            " ".join(faits) or "Pas de ligne « Traité le » dans la note."))
        if neuves:
            ecarts.append({
                "type": "TRAITÉ dans la boîte de %s" % b,
                "info": True,
                "chantier": qui,
                "demande": "rien. Les notes rangées sont dans ~/00-CHANTIERS-CARE/=BOITES/%s/traites/." % b,
                "details": neuves})
    verifs.append(("boîtes des chantiers", "%d ouverte%s, %d note%s en attente" % (
        len(noms), "s" if len(noms) > 1 else "", attente, "s" if attente > 1 else "")))
    return traitees


def copie_diffusable(ecarts, verifs):
    copie, origine = CATALOGUES
    if not os.path.isdir(copie):
        verifs.append(("copie diffusable", "pas encore faite"))
        return
    details = []
    tampon = os.path.join(copie, ".derniere-copie")
    if not os.path.isfile(tampon):
        details.append("la copie %s n'a jamais été remise au niveau par copie-diffusable.sh" % tilde(copie))
        verifs.append(("copie diffusable", "sans date de mise à jour"))
    else:
        age = (datetime.datetime.now() - datetime.datetime.fromtimestamp(os.path.getmtime(tampon))).days
        verifs.append(("copie diffusable", "remise au niveau il y a %d jour%s" % (age, "s" if age > 1 else "")))
        if age > 2:
            details.append("la copie %s n'a pas été remise au niveau depuis %d jours : la tâche du Mac "
                           "qui la refait chaque matin tourne-t-elle ? Son journal : "
                           "~/Library/Logs/copie-diffusable.log" % (tilde(copie), age))
    try:
        os.listdir(origine)
        lisible = True
    except OSError:
        lisible = False  # sources fermées à cette session : seul le tampon renseigne
    if lisible:
        r = subprocess.run(["bash", os.path.join(SHARED, "SCRIPTS", "copie-diffusable.sh"), "--verifier"],
                           capture_output=True, text=True)
        if r.returncode == 1:
            details.append(r.stdout.strip().splitlines()[0])
    if details:
        ecarts.append({
            "type": "ECART COPIE DIFFUSABLE",
            "chantier": "toi, dans ton Terminal : la copie se fait hors de Claude",
            "demande": "Lancer ~/public_raw/SHAREDDIR/SCRIPTS/copie-diffusable.sh, et si la tâche du "
                       "matin ne tourne plus, la réinstaller par installer-taches-mac.sh.",
            "details": details})


def lire_ou_vide(p):
    try:
        return lire(p)
    except OSError:
        return ""


def acces(ecarts, verifs):
    details = []
    try:
        d = json.load(open(REGLAGES, encoding="utf-8"))
    except (OSError, ValueError):
        d = {}
    deny = ((d.get("sandbox") or {}).get("filesystem") or {}).get("denyRead") or []
    hooks = [x.get("command", "") for e in (d.get("hooks") or {}).get("PreToolUse", [])
             for x in e.get("hooks", [])]
    pose = all(a in deny for a in ARBRES_VERROU) and any("garde-sources.py" in h for h in hooks)
    verifs.append(("verrou des sources", "posé" if pose else "PAS POSÉ"))
    if not pose:
        details.append("le verrou n'est pas posé dans %s : les sessions lisent les sources des "
                       "papiers et exposés sans clé" % tilde(REGLAGES))
    elif lire_ou_vide(HOOK_GARDE) != lire_ou_vide(os.path.join(SHARED, "SCRIPTS", "garde-sources.py")):
        details.append("le hook qui tourne, %s, n'est plus celui de SHAREDDIR/SCRIPTS : une "
                       "correction attend d'être installée" % tilde(HOOK_GARDE))
    lignes_codex = [l.strip() for l in lire_ou_vide(CODEX_REGLAGES).splitlines()]
    codex_pose = (LIGNE_VERROU_CODEX in lignes_codex
                  and "[permissions.verrou-sources.filesystem]" in lignes_codex)
    if os.path.isfile(CODEX_REGLAGES):
        verifs.append(("verrou des sources pour Codex", "posé" if codex_pose else "PAS POSÉ"))
        if not codex_pose:
            details.append("le verrou de Codex n'est pas posé dans %s : Codex lit les sources "
                           "dans tous les chantiers" % tilde(CODEX_REGLAGES))

    def porte_cle_codex(ch):
        try:
            with open(os.path.join(ch, ".codex", "config.toml"), encoding="utf-8") as f:
                return any(l.strip() == LIGNE_CLE_CODEX for l in f)
        except PermissionError:
            return None
        except OSError:
            return False

    cles = [l.split("\t") for l in lire_ou_vide(CLES).splitlines() if l.strip() and not l.startswith("#")]
    caches = 0
    for c in cles:
        try:
            loc = json.load(open(os.path.join(c[0], ".claude", "settings.local.json"), encoding="utf-8"))
        except PermissionError:
            caches += 1  # rangé dans les sources : le verrou cache sa clé à ce contrôle
            continue
        except (OSError, ValueError):
            loc = {}
        allow = ((loc.get("sandbox") or {}).get("filesystem") or {}).get("allowRead") or []
        if not all(a in allow for a in ARBRES_VERROU):
            details.append("la clé de %s est incomplète : relancer donner-cle.sh %s"
                           % (os.path.basename(c[0]), tilde(c[0])))
        elif codex_pose and porte_cle_codex(c[0]) is False:
            details.append("%s n'a la clé que pour Claude : relancer donner-cle.sh %s pour Codex"
                           % (os.path.basename(c[0]), tilde(c[0])))
    # Une clé de Codex qu'Olivier n'a pas donnée : un assistant l'aurait écrite.
    try:
        chantiers = [x.get("chemin", "") for x in json.load(open(os.path.join(ANNUAIRE, "CHANTIERS.json")))["chantiers"]]
    except (OSError, ValueError, KeyError, TypeError):
        chantiers = []
    donnees = {os.path.realpath(os.path.expanduser(c[0])) for c in cles}
    for ch in chantiers:
        ch = os.path.realpath(os.path.expanduser(ch))
        if ch and ch not in donnees and porte_cle_codex(ch):
            details.append("ALERTE : %s porte une clé de Codex que tu n'as pas donnée, en tête de "
                           ".codex/config.toml ; pour la retirer : donner-cle.sh --retirer %s"
                           % (tilde(ch), tilde(ch)))
    pl = "s" if caches > 1 else ""
    verifs.append(("clés des sources", "%d chantier%s%s" % (
        len(cles), "s" if len(cles) > 1 else "",
        ", dont %d rangé%s dans les sources, invérifiable%s d'ici" % (caches, pl, pl) if caches else "")))
    seuil = (datetime.datetime.now() - datetime.timedelta(hours=24)).strftime("%Y-%m-%d %H:%M:%S")
    refus, alertes = {}, []
    for l in lire_ou_vide(JOURNAL_GARDE).splitlines():
        ch = l.split("\t")
        if len(ch) < 4 or ch[0] < seuil:
            continue
        if ch[1] == "REFUS":
            refus[ch[3]] = refus.get(ch[3], 0) + 1
        elif ch[1] in ("ALERTE", "ERREUR-HOOK"):
            alertes.append(ch)
    verifs.append(("journal du verrou, 24 h", "%d refus, %d alerte%s" % (
        sum(refus.values()), len(alertes), "s" if len(alertes) > 1 else "")))
    for proj, n in sorted(refus.items()):
        details.append("%d lecture%s des sources refusée%s dans %s, qui n'a pas la clé"
                       % (n, "s" if n > 1 else "", "s" if n > 1 else "", tilde(proj)))
    forgees = set()
    for ch in alertes[:10]:
        if ch[1] == "ERREUR-HOOK":
            details.append("le %s, le hook de garde a eu une erreur (il laisse alors passer) : %s"
                           % (ch[0], " ".join(ch[2:])[:200]))
        elif ch[2] == "cle-non-enregistree":
            proj = ch[4] if len(ch) > 4 else "?"
            if proj in forgees:
                continue
            forgees.add(proj)
            details.append("le %s, une clé que tu n'as pas donnée, dans %s ; ses commandes sont "
                           "bloquées. Pour la retirer : donner-cle.sh --retirer %s"
                           % (ch[0], tilde(proj), tilde(proj)))
        else:
            details.append("le %s, dans %s, une session a voulu toucher aux clés ou au verrou "
                           "(ou seulement les lire) : %s" % (ch[0], tilde(ch[4] if len(ch) > 4 else "?"),
                                                            " ".join(ch[5:])[:200]))
    if len(alertes) > 10:
        details.append("et %d autres alertes, dans %s" % (len(alertes) - 10, tilde(JOURNAL_GARDE)))
    if details:
        ecarts.append({
            "type": "ECART ACCES",
            "chantier": "toi, dans ton Terminal : les clés et le verrou ne se posent pas depuis une session",
            "demande": "Un refus : le chantier a voulu lire les sources sans clé ; s'il en a besoin, "
                       "~/public_raw/SHAREDDIR/SCRIPTS/donner-cle.sh CHEMIN-DU-CHANTIER, sinon rien. "
                       "Une alerte : regarder ce que faisait la session. Verrou absent ou hook pas à "
                       "jour : ~/public_raw/SHAREDDIR/SCRIPTS/installer-verrou.sh.",
            "details": details})


# Les macros de mise en forme s'effacent ; les autres gardent leur nom, comme HAL écrit
# « delta » pour $\delta$.
MISE_EN_FORME = {"emph", "em", "textit", "textbf", "textsc", "textrm", "texttt", "textsf",
                 "it", "bf", "sc", "rm", "tt", "sf", "mbox", "hbox", "text", "mathrm", "mathit",
                 "mathbf", "mathsf", "mathtt", "mathcal", "mathbb", "mathfrak", "boldsymbol",
                 "ensuremath", "url", "relax", "protect", "noindent", "xspace",
                 "c", "v", "u", "H", "d", "b", "t", "r", "k"}  # accents : \c{c} donne c


def titre(t):
    """Un titre réduit à ses lettres et chiffres, sans accents ni mise en forme LaTeX ;
    « & » vaut « and »."""
    t = re.sub(r"\\([a-zA-Z]+)", lambda m: " " if m.group(1) in MISE_EN_FORME else " %s " % m.group(1), t)
    t = re.sub(r"\\?&", " and ", t)
    t = unicodedata.normalize("NFKD", t)
    return "".join(c for c in t if c.isalnum() and ord(c) < 128).lower()


def meme_titre(a, b):
    return a == b or (min(len(a), len(b)) >= 40 and (a.startswith(b) or b.startswith(a)))


def json_web(url):
    r = subprocess.run(["curl", "-sS", "-f", "--max-time", "60", "-H", "Accept: application/json", url],
                       capture_output=True)
    if r.returncode != 0:
        raise OSError(r.stderr.decode(errors="replace").strip() or "erreur %d" % r.returncode)
    return json.loads(r.stdout)


def hal(ecarts, verifs, idhal, exc):
    q = "q=authIdHal_s:%s" % idhal
    try:
        docs = json_web("%s/search/?%s&fl=halId_s,doiId_s,arxivId_s,title_s&rows=2000&wt=json"
                        % (API_HAL, q))["response"]["docs"]
        ref = json_web("%s/ref/author/?q=idHal_s:%s&fl=orcidId_s,valid_s&wt=json"
                       % (API_HAL, idhal))["response"]["docs"]
    except (OSError, ValueError, KeyError) as e:
        verifs.append(("HAL", "non vérifié : %s" % e))
        return
    dois = {d["doiId_s"].lower() for d in docs if d.get("doiId_s")}
    arxivs = {d["arxivId_s"].lower() for d in docs if d.get("arxivId_s")}
    titres = [titre(t) for d in docs for t in d.get("title_s", [])]
    absents = []
    for an, k, c in acceptes():
        if excepte(exc, k, "hal"):
            continue
        doi = re.sub(r"^https?://(dx\.)?doi\.org/", "", c.get("doi", "")).lower()
        ax = re.sub(r"^arxiv:|v\d+$", "", c.get("eprint", "").lower())
        # Pour un chapitre (@inbook, @incollection), title est souvent celui du livre, et le
        # texte d'Olivier est dans chapter : les deux se comparent.
        ts = [t for t in (titre(c.get("title", "")), titre(c.get("chapter", ""))) if t]
        if (doi and doi in dois) or (ax and ax in arxivs) or any(meme_titre(t, u) for t in ts for u in titres):
            continue
        absents.append(k)
    verifs.append(("HAL", "%d dépôts rattachés à l'idHal ; %d papiers acceptés introuvables"
                   % (len(docs), len(absents))))
    details = []
    if absents:
        details.append("papiers acceptés introuvables sur HAL (ni DOI, ni arXiv, ni titre) : %s"
                       % ", ".join(absents))
    orcids = sorted({o.rsplit("/", 1)[-1] for d in ref for o in d.get("orcidId_s", [])})
    if len(orcids) != 1:
        verifs.append(("ORCID", "non vérifié : HAL rattache %d ORCID à l'idHal" % len(orcids)))
    else:
        try:
            groupes = json_web("%s/%s/works" % (API_ORCID, orcids[0])).get("group", [])
        except (OSError, ValueError) as e:
            verifs.append(("ORCID", "non vérifié : %s" % e))
            groupes = None
        if groupes is not None:
            dans = {e["external-id-value"].lower() for g in groupes
                    for e in (g.get("external-ids") or {}).get("external-id", [])
                    if e.get("external-id-type") == "hal"}
            manquent = sorted(d["halId_s"] for d in docs if d["halId_s"].lower() not in dans)
            verifs.append(("ORCID", "%d travaux ; %d dépôts HAL absents" % (len(groupes), len(manquent))))
            if manquent:
                details.append("dépôts HAL absents d'ORCID : %s" % ", ".join(manquent))
    if details:
        ecarts.append({
            "type": "ECART HAL",
            "chantier": CHANTIER_CV,
            "demande": "Déposer sur HAL les papiers absents, ou les rattacher à l'idHal s'ils y "
                       "sont sous un autre nom, et transférer vers ORCID les dépôts qui n'y sont pas. "
                       "Ces gestes demandent ta connexion : une séance avec toi, comme le 29 novembre. "
                       "Un papier qui n'ira pas sur HAL s'inscrit dans exceptions-publis.tsv.",
            "details": details})


# ---- rapport ----

def main(argv):
    ecrire, reseau, idhal = True, True, None
    depuis = datetime.date.today().year - 1
    i = 0
    while i < len(argv):
        a = argv[i]
        if a == "--sans-ecrire":
            ecrire = False
        elif a == "--sans-reseau":
            reseau = False
        elif a == "--depuis" and i + 1 < len(argv) and argv[i + 1].isdigit():
            depuis = int(argv[i + 1]); i += 1
        elif a == "--idhal" and i + 1 < len(argv) and re.match(r"^[\w.-]+$", argv[i + 1]):
            idhal = argv[i + 1]; i += 1
        else:
            print(__doc__.split("\n\n")[1])
            return 2
        i += 1
    if not os.path.isfile(PERSO):
        print("etat-publis.py : %s absent, rien à contrôler sur cette machine." % tilde(PERSO))
        return 0
    ecarts, verifs = [], []
    bib_publique(ecarts, verifs)
    cv(ecarts, verifs)
    page_web(ecarts, verifs, reseau)
    exc = exceptions(verifs, set(entrees(lire(PERSO))))
    papiers(ecarts, verifs, depuis, exc)
    if idhal and reseau:
        hal(ecarts, verifs, idhal, exc)
    elif idhal:
        verifs.append(("HAL et ORCID", "non vérifiés (--sans-reseau)"))
    copie_diffusable(ecarts, verifs)
    acces(ecarts, verifs)

    aujourdhui = datetime.date.today()
    js = os.path.join(ANNUAIRE, "ECARTS.json")
    avant, deja = {}, set()
    try:
        prec = json.load(open(js))
        avant = {e["type"]: e.get("depuis") for e in prec["ecarts"]}
        deja = set(prec.get("traites_annonces") or [])
    except (OSError, ValueError, KeyError, TypeError):
        pass
    traitees = boites(ecarts, verifs, deja)
    for e in ecarts:
        if e.get("info"):
            # Une nouvelle, pas un écart : un seul mail, sans âge.
            e["depuis"], e["jours"], e["sujet"] = aujourdhui.isoformat(), 0, e["type"]
            e["corps"] = "\n".join(
                ["Chantier : %s." % e["chantier"], "", "Ce qui a été fait :"]
                + ["- %s" % d for d in e["details"]]
                + ["", "Ce mail dit seulement ce qui a été fait, et ne vient qu'une fois. "
                   "Quoi demander : %s" % e["demande"],
                   "Rapport complet : ~/00-CHANTIERS-CARE/ECARTS.md, écrit par "
                   "SHAREDDIR/SCRIPTS/etat-publis.py."])
            continue
        e["depuis"] = avant.get(e["type"]) or aujourdhui.isoformat()
        e["jours"] = (aujourdhui - datetime.date.fromisoformat(e["depuis"])).days
        # Le mail que la tâche du matin envoie tel quel : un par écart, chaque jour qu'il dure.
        n = e["jours"]
        e["sujet"] = "%s (%s)" % (e["type"], "vu aujourd'hui" if n == 0 else
                                  "depuis %d jour%s" % (n, "s" if n > 1 else ""))
        vu = datetime.date.fromisoformat(e["depuis"]).strftime("%d/%m/%Y")
        e["corps"] = "\n".join(
            ["À qui s'adresser : %s." % e["chantier"], "",
             "Quoi demander : %s" % e["demande"], "", "Le détail :"]
            + ["- %s" % d for d in e["details"]]
            + ["", "Écart vu pour la première fois le %s. Ce mail revient chaque matin tant "
               "qu'il dure." % vu,
               "Rapport complet : ~/00-CHANTIERS-CARE/ECARTS.md, écrit par "
               "SHAREDDIR/SCRIPTS/etat-publis.py."])

    l = ["# Écarts de la chaîne des publications", "",
         "Contrôle du %s, par SHAREDDIR/SCRIPTS/etat-publis.py. Ne pas éditer : régénéré." %
         datetime.datetime.now().strftime("%d/%m/%Y à %H:%M"), "", "## Vérifications", ""]
    l += ["- %s : %s" % v for v in verifs]
    l += ["", "## Écarts", ""]
    if not ecarts:
        l.append("Aucun.")
    for e in ecarts:
        age = "une seule fois" if e.get("info") else "vu aujourd'hui" if e["jours"] == 0 else \
            "depuis %d jour%s" % (e["jours"], "s" if e["jours"] > 1 else "")
        l += ["### %s (%s)" % (e["type"], age), "",
              "- À qui s'adresser : %s." % e["chantier"],
              "- Quoi demander : %s" % e["demande"]]
        l += ["- %s" % d for d in e["details"]]
        l.append("")
    texte = "\n".join(l).rstrip() + "\n"
    print(texte, end="")
    if ecrire and os.path.isdir(ANNUAIRE):
        with open(os.path.join(ANNUAIRE, "ECARTS.md"), "w", encoding="utf-8") as f:
            f.write(texte)
        with open(js, "w", encoding="utf-8") as f:
            json.dump({"genere": datetime.datetime.now().isoformat(timespec="minutes"),
                       "verifications": [{"quoi": a, "etat": b} for a, b in verifs],
                       "ecarts": ecarts,
                       "traites_annonces": sorted(traitees)}, f, ensure_ascii=False, indent=1)
            f.write("\n")
    return 1 if any(not e.get("info") for e in ecarts) else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
