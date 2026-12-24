# Plan — ticket-argument-dockerignore
**Objective:** Faire marcher `claude /forge <ticket>` sans guillemets, et exclure `.forge` des images Docker.
**Date:** 2026-12-24
**Estimate:** ≈ 30 files · ≈ 24 min (13-51)
**Actual:** ≈ 17.0 min agent (incl. 3.4 min checks) · human 33.0 min (8 questions, 20.1 min) · delegates 0.0 min in parallel · total ≈ 50.0 min · partial (2 unmeasured tasks)

## Tasks

### T1 — Argument retrouvé au lancement
**Effort:** M
**Estimated time:** ≈ 5 min (3-12)
**Actual time:** ≈ 2.9 min agent (incl. 0.2 min checks) · human 0.0 min (0 questions) · 7 files · total ≈ 2.9 min
**Files:** `skills/forge/scripts/launch-argument.sh`, `tests/launch-argument.test.sh`, `skills/forge/SKILL.md`, `skills/forge/commands/help.md`, `README.md`, `README.fr.md`, `CHANGELOG.md`, `.forge/project.md`
**Description:** `claude` ne garde que son premier argument : `claude /forge PRJ-123` lance `/forge` seul. Script en lecture seule qui remonte au processus `claude` de la session (Windows, Linux, macOS) et rend en JSON les mots placés après `/forge`, jusqu'à la première option. `SKILL.md` traite ce mot comme `/forge <argument>`, sur toute branche, au premier message de la conversation seulement. Lecture en échec → comportement actuel, et les questions de reprise et d'objectif sur `master` acceptent aussi un ticket ou une branche.
[x] ( ) `claude /forge <ticket>` depuis `master`, skill installé · ( ) essai avec un vrai `claude` sous Linux et macOS
Note : ticket retrouvé en essai réel sous Windows ; sous Linux, remontée des processus testée avec un faux `claude`.

### T2 — `.forge` exclu par le `.dockerignore`
**Effort:** S
**Estimated time:** ≈ 6 min (3-12)
**Actual time:** ≈ 0.8 min agent (incl. 0.6 min checks) · human 0.0 min (0 questions) · 8 files · total ≈ 0.8 min
**Files:** `skills/forge/scripts/checks.sh`, `tests/checks.test.sh`, `skills/forge/scripts/engrave.sh`, `tests/engrave.test.sh`, `skills/forge/commands/engrave.md`, `README.md`, `README.fr.md`, `CHANGELOG.md`, `.forge/project.md`
**Description:** `checks.sh` ajoute en fin de `.dockerignore` le commentaire demandé puis `.forge`, seulement si le fichier existe à la racine du projet et n'exclut pas déjà `.forge` ; fins de ligne gardées ; indépendant de l'état du `.gitignore`. `engrave.sh` fait le même contrôle avant le commit et cite les fichiers réellement modifiés.
[x]
Note : `.dockerignore` ignoré par git ou portant déjà une règle sur `.forge` → laissé tel quel.

### T3 — `pull` insensible à une récupération git simultanée
**Effort:** S
**Estimated time:** ≈ 4 min (2-8)
**Actual time:** ≈ 2.6 min agent (incl. 0.3 min checks) · human 7.3 min (1 questions) · 8 files · total ≈ 9.9 min
**Files:** `skills/forge/scripts/engrave.sh`, `tests/engrave.test.sh`, `CHANGELOG.md`
**Description:** `git pull` passe par `FETCH_HEAD`, que tout autre programme peut réécrire au même moment. `run_pull` récupère puis fusionne le commit distant rendu par `ls-remote`, sans lire ni écrire `FETCH_HEAD`. Fusion jamais rebase, arrêt sur conflit et libellés du compte rendu inchangés.
[x]
Note : aucun second essai, la course sur `FETCH_HEAD` n'existe plus ; demande git 2.29 ou plus récent.

### T4 — Relance de `grave` sans rien à commiter
**Effort:** S
**Estimated time:** ≈ 4 min (2-8)
**Actual time:** —
**Files:** `skills/forge/scripts/engrave.sh`, `tests/engrave.test.sh`, `CHANGELOG.md`
**Description:** Synthèse réécrite aux seules fins de ligne près : git la dit modifiée, puis ne trouve rien à commiter. Après le `add`, rien de prêt → `commit` en `skipped`, `nothing to commit`, et la livraison continue.
[x]
Note : test vérifié rouge avec l'ancien script, vert avec le nouveau.

### T5 — Ticket retrouvé aussi pour `/forge-clickup`
**Effort:** S
**Estimated time:** ≈ 5 min (3-11)
**Actual time:** —
**Files:** `skills/forge/scripts/launch-argument.sh`, `tests/launch-argument.test.sh`, `skills/forge-clickup/SKILL.md`, `README.md`, `README.fr.md`, `CHANGELOG.md`, `.forge/project.md`
**Description:** Le script reçoit le nom de la commande à chercher, `/forge` par défaut. `forge-clickup`, lancé sans argument au premier message, l'appelle avant de demander l'objectif. Rien de retrouvé → question d'objectif comme avant.
[x] ( ) `claude /forge-clickup <ticket>`, skill installé
Note : ticket retrouvé en essai réel sous Windows.

## Risks
- Essai réel sous Windows seulement : lectures Linux et macOS testées sur des lignes de commande simulées.
- La ligne de commande n'est pas une interface officielle de Claude Code : si elle change, seul le repli joue.

## Deployment
- [ ] Relancer l'installeur pour mettre à jour le skill — after deploy · T1, T2, T3, T4, T5

## Summary
| Task | Effort | Files | Estimated | Actual | Status |
|---|---|---|---|---|---|
| T1 — Argument retrouvé au lancement | M | 8 | ≈ 5 min | ≈ 2.9 min agent (incl. 0.2 min checks) · human 0.0 min (0 questions) · 7 files · total ≈ 2.9 min | [x] |
| T2 — `.forge` exclu par le `.dockerignore` | S | 9 | ≈ 6 min | ≈ 0.8 min agent (incl. 0.6 min checks) · human 0.0 min (0 questions) · 8 files · total ≈ 0.8 min | [x] |
| T3 — `pull` insensible à une récupération git simultanée | S | 3 | ≈ 4 min | ≈ 2.6 min agent (incl. 0.3 min checks) · human 7.3 min (1 questions) · 8 files · total ≈ 9.9 min | [x] |
| T4 — Relance de `grave` sans rien à commiter | S | 3 | ≈ 4 min | — | [x] |
| T5 — Ticket retrouvé aussi pour `/forge-clickup` | S | 7 | ≈ 5 min | — | [x] |
| **Total** (3/5 measured) | **2S, 1M** | **20** | **≈ 15 min** | **≈ 6.3 min** | |
| **Unplanned** | | | | **≈ 10.7 min** | |
