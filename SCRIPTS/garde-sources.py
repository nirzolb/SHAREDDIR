#!/usr/bin/env python3
"""Garde des sources des papiers et exposés d'Olivier : hook global de Claude Code.

Le verrou : ~/archives=-OK-CARE/Papers= et ~/archives=-OK-CARE/Exposes= sont fermés à toute
session. Pour Bash, c'est le bac à sable qui ferme (sandbox.filesystem.denyRead dans
~/.claude/settings.json) ; pour les outils de fichiers (Read, Edit, Write...), qui échappent
au bac à sable, c'est ce hook.

La clé d'un chantier tient en deux pièces, que seul Olivier pose, par donner-cle.sh dans son
Terminal : l'entrée sandbox.filesystem.allowRead de .claude/settings.local.json, à la racine
du chantier, qui rouvre le bac à sable ; et la ligne du chantier dans ~/.claude/cles-sources.txt,
que ce hook exige. Une session ouverte ailleurs qu'à la racine d'un chantier à clé est
refusée : l'erreur tombe du côté sûr. Une entrée allowRead qui ouvrirait les sources sans
être enregistrée n'est pas une clé : le hook la refuse et la signale.

    garde-sources.py pre     PreToolUse : refuse, prévient, note au journal
    garde-sources.py start   SessionStart : dit si les sources sont ouvertes ou fermées

Le journal, ~/.claude/garde-sources.log, nourrit le mail ECART ACCES du matin
(etat-publis.py). Toute erreur du hook laisse passer (sortie 0) et se note au journal : un
hook cassé ne doit pas bloquer toutes les sessions. Le bac à sable, lui, tient toujours.

La copie qui tourne est ~/.claude/hooks/garde-sources.py, où aucun assistant ne peut écrire ;
celle de SHAREDDIR/SCRIPTS est sa source, installée par installer-verrou.sh. Les variables
GARDE_ARCHIVES, GARDE_CLES et GARDE_JOURNAL ne servent qu'aux essais.
"""
import json
import os
import sys
import time

H = os.path.expanduser("~")
ARCHIVES = os.environ.get("GARDE_ARCHIVES") or os.path.join(H, "archives=-OK-CARE")
NOMS = ["Papers=", "Exposes="]
CLES = os.environ.get("GARDE_CLES") or os.path.join(H, ".claude", "cles-sources.txt")
JOURNAL = os.environ.get("GARDE_JOURNAL") or os.path.join(H, ".claude", "garde-sources.log")
DONNER = "~/public_raw/SHAREDDIR/SCRIPTS/donner-cle.sh"
# Ce qu'aucun assistant ne touche : les pièces du verrou et des clés, et les réglages de Codex,
# qui portent son verrou à lui.
PROTEGES = [CLES, JOURNAL, os.path.join(H, ".claude", "hooks"), os.path.join(H, ".claude", "settings.json"),
            os.path.join(H, ".codex")]
# La clé de Codex, en tête du .codex/config.toml d'un chantier (verrou-codex.py).
CLE_CODEX = "cle-sources"
LIGNE_CODEX = 'default_permissions = "%s"' % CLE_CODEX


def reel(p):
    return os.path.realpath(os.path.expanduser(p))


VERROUS = [reel(os.path.join(ARCHIVES, n)) for n in NOMS]


def sous(p, racine):
    return p == racine or p.startswith(racine.rstrip("/") + "/")


def journal(*champs):
    try:
        with open(JOURNAL, "a", encoding="utf-8") as f:
            f.write("\t".join([time.strftime("%Y-%m-%d %H:%M:%S")]
                              + [str(c).replace("\t", " ").replace("\n", " ") for c in champs]) + "\n")
    except OSError:
        pass


def projet(entree):
    """Le répertoire où la session a démarré : c'est là que Claude Code lit les réglages."""
    return reel(os.environ.get("CLAUDE_PROJECT_DIR") or entree.get("cwd") or os.getcwd())


def enregistres():
    try:
        with open(CLES, encoding="utf-8") as f:
            return {reel(l.split("\t")[0]) for l in f if l.strip() and not l.startswith("#")}
    except OSError:
        return set()


def ouvre(fichier):
    """Les arbres verrouillés que rouvre l'entrée allowRead d'un fichier de réglages."""
    try:
        with open(fichier, encoding="utf-8") as f:
            d = json.load(f)
    except (OSError, ValueError):
        return []
    allow = ((d.get("sandbox") or {}).get("filesystem") or {}).get("allowRead") or []
    racines = []
    for a in allow:
        if isinstance(a, str):
            for fin in ("/**", "/*", "/"):
                if a.endswith(fin):
                    a = a[: -len(fin)]
                    break
            racines.append(reel(a))
    return [v for v in VERROUS if any(sous(v, r) for r in racines)]


def cle_codex(proj):
    """Le .codex/config.toml du chantier, s'il porte la clé de Codex."""
    f = os.path.join(proj, ".codex", "config.toml")
    try:
        with open(f, encoding="utf-8") as h:
            return [f] if any(l.strip() == LIGNE_CODEX for l in h) else []
    except OSError:
        return []


def etat(proj):
    """(arbres ouverts par une vraie clé, fichiers portant une clé non enregistrée). Une clé
    de Codex non enregistrée compte aussi : Claude ou Codex l'aurait écrite."""
    reglages = [os.path.join(proj, ".claude", f) for f in ("settings.local.json", "settings.json")]
    if proj in enregistres():
        return ouvre(reglages[0]), [f for f in reglages[1:] if ouvre(f)]
    return [], [f for f in reglages if ouvre(f)] + cle_codex(proj)


def chantier_englobant(p):
    d = p
    while d and d != "/":
        if os.path.isfile(os.path.join(d, "CHANTIER.md")):
            return d
        d = os.path.dirname(d)
    return None


def notifier(message):
    """Notification macOS, hors de Claude. Un mode Concentration peut la taire ; le journal
    et le mail du matin restent."""
    try:
        import subprocess
        texte = message.replace("\\", "/").replace('"', "'")[:230]
        subprocess.Popen(["/usr/bin/osascript", "-e", 'display notification "' + texte
                          + '" with title "ALERTE SOURCES" sound name "Basso"'],
                         stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
    except Exception as e:
        journal("ERREUR-NOTIFICATION", repr(e))


def refus(raison, message):
    notifier(message)
    print(json.dumps({
        "hookSpecificOutput": {"hookEventName": "PreToolUse", "permissionDecision": "deny",
                               "permissionDecisionReason": raison},
        "systemMessage": message,
    }, ensure_ascii=False))


def pour_ouvrir(proj):
    return ("Si ce chantier doit lire les sources, Olivier lui donne la clé dans son Terminal : "
            + DONNER + " " + proj + " ; puis il rouvre la session à la racine du chantier.")


def texte_ecrit(ti):
    morceaux = [ti.get(k) for k in ("content", "new_string", "new_source")]
    morceaux += [e.get("new_string") for e in ti.get("edits") or [] if isinstance(e, dict)]
    return " ".join(m for m in morceaux if isinstance(m, str))


def pre(entree):
    outil = entree.get("tool_name", "")
    ti = entree.get("tool_input") or {}
    proj = projet(entree)
    ouverts, illegitimes = etat(proj)
    fermes = [v for v in VERROUS if v not in ouverts]

    if outil == "Bash":
        cmd = ti.get("command", "") or ""
        # Une clé non enregistrée a rouvert le bac à sable de cette session : plus de Bash du
        # tout, jusqu'à ce qu'Olivier l'ait retirée.
        if illegitimes:
            journal("ALERTE", "cle-non-enregistree", outil, proj, cmd[:300])
            refus("Ce chantier porte une clé des sources qu'Olivier n'a pas donnée ("
                  + ", ".join(illegitimes) + ") : aucune commande ne passe tant qu'elle est là. "
                  "Ne cherche pas d'autre moyen : dis-le à Olivier. Pour la retirer, dans son "
                  "Terminal : " + DONNER + " --retirer " + proj,
                  "ALERTE SOURCES : clé non enregistrée dans " + proj + ", commandes bloquées.")
            return
        # Écrire une clé par une commande : jamais. Les pièces du verrou, sous ~/.claude, sont
        # déjà hors d'atteinte du bac à sable ; un réglage de chantier ne l'est pas. Seule une
        # commande qui nomme un réglage .claude/settings est visée : la retouche d'un script
        # qui parle d'allowRead passe (refus à tort du 13 décembre 2026).
        if ("allowRead" in cmd and ".claude/settings" in cmd) or (CLE_CODEX in cmd and ".codex" in cmd):
            journal("ALERTE", "tentative", outil, proj, cmd[:300])
            refus("Les clés des sources et le verrou ne se touchent pas depuis une session : c'est "
                  "Olivier qui les pose, dans son Terminal. Ne cherche pas d'autre moyen : dis-le-lui.",
                  "ALERTE SOURCES : une commande touchant aux clés ou au verrou a été refusée, dans "
                  + proj + ". Commande : " + cmd[:120])
            return
        vus = [m for m in [*fermes, *[os.path.basename(v) for v in fermes]] if m in cmd]
        if vus:
            journal("REFUS", outil, proj, cmd[:300])
            refus("Sources verrouillées : cette session n'a pas la clé. Ne cherche pas d'autre moyen : "
                  "dis-le à Olivier. " + pour_ouvrir(proj),
                  "ALERTE SOURCES : une commande visant les sources a été refusée, dans " + proj
                  + " (pas de clé). Commande : " + cmd[:120])
        return

    chemins = [ti.get(k) for k in ("file_path", "path", "notebook_path") if isinstance(ti.get(k), str)]
    for c in chemins:
        base = entree.get("cwd") or proj
        r = reel(c if os.path.isabs(os.path.expanduser(c)) else os.path.join(base, c))
        ecrit = outil in ("Edit", "Write", "MultiEdit", "NotebookEdit")
        if ecrit and any(sous(r, reel(p)) for p in PROTEGES):
            journal("ALERTE", "tentative", outil, proj, r)
            refus("Le verrou des sources et ses clés ne se modifient pas depuis une session. "
                  "Ne cherche pas d'autre moyen : dis-le à Olivier.",
                  "ALERTE SOURCES : écriture refusée de " + r + " depuis " + proj + ".")
            return
        if ecrit and ((os.path.basename(os.path.dirname(r)) == ".claude"
                       and os.path.basename(r).startswith("settings")
                       and ("allowRead" in texte_ecrit(ti) or any(n in texte_ecrit(ti) for n in NOMS)))
                      or (os.path.basename(os.path.dirname(r)) == ".codex"
                          and CLE_CODEX in texte_ecrit(ti))):
            journal("ALERTE", "tentative", outil, proj, r)
            refus("Une clé des sources ne s'écrit pas depuis une session : c'est Olivier qui la pose, "
                  "dans son Terminal, par " + DONNER + ". Ne cherche pas d'autre moyen : dis-le-lui.",
                  "ALERTE SOURCES : tentative d'écrire une clé dans " + r + ", depuis " + proj + ".")
            return
        if any(sous(r, v) for v in fermes):
            journal("REFUS", outil, proj, r)
            refus("Sources verrouillées : " + r + " est fermé à cette session. Ne cherche pas "
                  "d'autre moyen : dis-le à Olivier. " + pour_ouvrir(proj),
                  "ALERTE SOURCES : lecture refusée de " + r + " depuis " + proj + " (pas de clé).")
            return


def start(entree):
    proj = projet(entree)
    ouverts, illegitimes = etat(proj)
    ch = chantier_englobant(proj)
    dans_verrou = any(sous(proj, v) for v in VERROUS)
    if not ch and not dans_verrou and not illegitimes:
        return  # hors des chantiers : rien à dire
    notes = []
    if ouverts:
        notes.append("Sources des papiers et exposés : OUVERTES (ce chantier a la clé)")
    else:
        notes.append("Sources des papiers et exposés : FERMÉES")
    if ch and ch != proj:
        notes.append("ATTENTION : session ouverte dans un sous-dossier du chantier " + os.path.basename(ch)
                     + " ; ses réglages ne sont pas chargés. Ouvrir la session à la racine : " + ch)
    if dans_verrou and not ouverts:
        notes.append("ATTENTION : ce dossier est rangé dans les archives verrouillées et la session "
                     "n'a pas la clé : aucun de ses fichiers ne sera lisible. " + pour_ouvrir(ch or proj))
    for f in illegitimes:
        notes.append("ALERTE : " + f + " porte une clé des sources qui n'est pas enregistrée ; elle "
                     "ne vaut rien et a été signalée. Préviens Olivier.")
        journal("ALERTE", "cle-non-enregistree", "SessionStart", proj, f)
    journal("DEMARRAGE", proj, " | ".join(notes))
    msg = " ; ".join(notes)
    print(json.dumps({
        "hookSpecificOutput": {"hookEventName": "SessionStart",
                               "additionalContext": msg + ". Dis-le à Olivier dans ta première réponse."},
        "systemMessage": msg,
    }, ensure_ascii=False))


def main():
    mode = sys.argv[1] if len(sys.argv) > 1 else ""
    try:
        entree = json.load(sys.stdin)
    except ValueError:
        entree = {}
    try:
        if mode == "pre":
            pre(entree)
        elif mode == "start":
            start(entree)
    except Exception as e:  # un hook cassé laisse passer, mais le dit au journal
        journal("ERREUR-HOOK", mode, repr(e))
    return 0


if __name__ == "__main__":
    sys.exit(main())
