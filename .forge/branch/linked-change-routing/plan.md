# Plan — linked-change-routing
**Objective:** Faire passer par la délégation toute modification hors du projet courant, même quand elle naît d'une discussion sans chemin cité, et réserver la lecture du code d'un projet lié à un sous-agent en lecture seule.
**Date:** 2026-12-07
**Estimate:** ≈ 10 files · ≈ 15 min (8-32)
**Actual:** ≈ 21.6 min agent (incl. 14.4 min checks) · human 89.7 min (1 questions, 0.4 min) · delegates 1.8 min in parallel · total ≈ 111.3 min · partial (log started after the branch)
**Origin:** T16

## Tasks

### T1 — Délégation : solution hors projet et lecture d'un projet lié ← parent T16
**Effort:** XS
**Estimated time:** ≈ 5 min (3-11)
**Actual time:** ≈ 3.5 min agent (incl. 0.0 min checks) · human 0.0 min (0 questions) · 3 files · total ≈ 3.5 min
**Files:** `skills/forge/phases/p5-resume.md`, `skills/forge/commands/delegated-mode.md`, `CHANGELOG.md`
**Description:**
1. `skills/forge/phases/p5-resume.md` : sous le ⚠️ de « Délégation — projet lié », ajouter tel quel les deux ⚠️ du mandat (solution en discussion hors de ROOT → « Demande hors périmètre » puis délégation, jamais d'option d'exécution locale ; lecture du code d'un projet lié → sous-agent en lecture seule).
2. `skills/forge/commands/delegated-mode.md` : « Règles communes », sous la règle ROOT, ajouter tel quel la règle « Besoin d'une modification hors de ROOT … Lecture du code d'un autre projet → jamais, même règle. »
3. `CHANGELOG.md` : `[Unreleased]` → `### Fixed`, ajouter tel quel l'entrée anglaise du mandat.
4. Lancer `bash tests/run-all.sh`.
[x]

### T2 — Retrait du worktree lié après toute gravure réussie
**Effort:** S
**Estimated time:** ≈ 5 min (3-11)
**Actual time:** ≈ 3.7 min agent (incl. 2.6 min checks) · human 0.0 min (0 questions) · 4 files · total ≈ 3.7 min
**Files:** `skills/forge/commands/engrave.md`, `skills/forge/scripts/linked-worktree-cleanup.sh`, `tests/linked-worktree-cleanup.test.sh`, `CHANGELOG.md`
**Description:**
1. `linked-worktree-cleanup.sh` : retiré si working tree propre et branche poussée (`origin/<branche>` égale à la locale après `fetch`), fusion faite ou non ; raison `not pushed` à la place de `not merged` ; sans `--force`, branche gardée ; `--merged-into` accepté sans effet pour les appels existants.
2. `engrave.md` : appel obligatoire du script après chaque `run` lié en sortie `0`, raison et commande de retrait sous le tableau ; section « Retrait du worktree lié » mise à jour.
3. Tests : branche poussée non fusionnée retirée ; non poussée, distant en retard, modifications, dossier principal → gardé.
4. `CHANGELOG.md` `[Unreleased]` `### Fixed`.
5. Clôture (`commands/closure.md`) inchangée ; lancer `bash tests/run-all.sh`.
[x] `--merged-into` retiré (seul appelant : engrave.md), suite verte


### T3 — Gravure automatique au retour d'un délégué dont le plan est terminé
**Effort:** S
**Estimated time:** ≈ 5 min (2-10)
**Actual time:** ≈ 6.6 min agent (incl. 5.4 min checks) · human 0.0 min (0 questions) · 4 files · total ≈ 6.6 min
**Files:** `skills/forge/commands/delegation.md`, `skills/forge/commands/engrave.md`, `CHANGELOG.md`
**Description:**
1. `delegation.md`, retour `FORGE_DONE` projet lié : toutes les tâches `done`, aucune `blocked` → livraison relayée de ce seul projet lié, sans question : commit + push de `<LINKED_BRANCH>`, sans fusion, puis « Retrait du worktree lié ».
2. `delegation.md`, retour `SCOPE: branch` : même règle pour `<X>`, commit + push dans `<WORKTREE>`, retrait automatique à la place du rappel `git worktree remove`.
3. `engrave.md` : section « Gravure au retour d'un délégué » — autorisation portée par la règle, pas de questions `Linked`, gabarit de compte rendu repris, branche parente non commitée, unités `child` d'essaim inchangées.
4. `CHANGELOG.md` `[Unreleased]` `### Changed` ; lancer `bash tests/run-all.sh`.
[x] `SCOPE: branch` gravé par le délégué lui-même (`delegated-mode.md` touché), suite verte

## Deployment
None

## Summary
| Task | Effort | Files | Estimated | Actual | Status |
|---|---|---|---|---|---|
| T1 — Délégation hors projet | XS | 3 | ≈ 5 min | ≈ 3.5 min agent (incl. 0.0 min checks) · human 0.0 min (0 questions) · 3 files · total ≈ 3.5 min | [x] |
| T2 — Retrait du worktree lié après toute gravure réussie | S | 4 | ≈ 5 min | ≈ 3.7 min agent (incl. 2.6 min checks) · human 0.0 min (0 questions) · 4 files · total ≈ 3.7 min | [x] |
| T3 — Gravure automatique au retour d'un délégué dont le plan est terminé | S | 3 | ≈ 5 min | ≈ 6.6 min agent (incl. 5.4 min checks) · human 0.0 min (0 questions) · 4 files · total ≈ 6.6 min | [x] |
| **Total** (3/3 measured) | **1XS, 2S** | **10** | **≈ 15 min** | **≈ 13.8 min** | |
| **Unplanned** | | | | **≈ 9.6 min** | |
