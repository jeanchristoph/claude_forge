# Plan — ticket-argument-dockerignore
**Objective:** Faire marcher `claude /forge <ticket>` sans guillemets, et exclure `.forge` des images Docker.
**Date:** 2026-12-24
**Estimate:** ≈ 17 files · ≈ 11 min (6-24)
**Actual:** ≈ 6.3 min agent (incl. 0.8 min checks) · human 17.2 min (3 questions, 12.6 min) · delegates 0.0 min in parallel · total ≈ 23.5 min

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

## Risks
- Essai réel sous Windows seulement : lectures Linux et macOS testées sur des lignes de commande simulées.
- La ligne de commande n'est pas une interface officielle de Claude Code : si elle change, seul le repli joue.

## Deployment
- [ ] Relancer l'installeur pour mettre à jour le skill — after deploy · T1, T2

## Summary
| Task | Effort | Files | Estimated | Actual | Status |
|---|---|---|---|---|---|
| T1 — Argument retrouvé au lancement | M | 8 | ≈ 5 min | ≈ 2.9 min agent (incl. 0.2 min checks) · human 0.0 min (0 questions) · 7 files · total ≈ 2.9 min | [x] |
| T2 — `.forge` exclu par le `.dockerignore` | S | 9 | ≈ 6 min | ≈ 0.8 min agent (incl. 0.6 min checks) · human 0.0 min (0 questions) · 8 files · total ≈ 0.8 min | [x] |
| **Total** (2/2 measured) | **1S, 1M** | **17** | **≈ 11 min** | **≈ 3.7 min** | |
| **Unplanned** | | | | **≈ 2.6 min** | |
