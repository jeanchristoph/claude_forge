# Plan — linked-change-routing
**Objective:** Faire passer par la délégation toute modification hors du projet courant, même quand elle naît d'une discussion sans chemin cité, et réserver la lecture du code d'un projet lié à un sous-agent en lecture seule.
**Date:** 2026-12-07
**Estimate:** ≈ 19 files · ≈ 25 min (13-53)
**Actual:** ≈ 30.7 min agent (incl. 18.3 min checks) · human 109.4 min (4 questions, 14.5 min) · delegates 1.8 min in parallel · total ≈ 140.1 min · partial (log started after the branch)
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

### T4 — Case de contrôle `( )` / `(v)` à côté de la case de la tâche
**Effort:** M
**Estimated time:** ≈ 6 min (3-12)
**Actual time:** ≈ 18.9 min agent (incl. 8.4 min checks) · human 105.1 min (3 questions) · 7 files · total ≈ 124.0 min
**Files:** `skills/forge/phases/p5-resume.md`, `skills/forge/phases/p4-plan.md`, `skills/forge/scripts/status.sh`, `tests/status.test.sh`, `skills/forge/commands/closure.md`, `skills/forge/commands/engrave.md`, `CHANGELOG.md`
**Description:**
1. `p4-plan.md`, format d'une tâche : après `[x]`, une ou plusieurs cases `( ) <contrôle>` séparées par ` · ` ; `(v)` = contrôle fait. Ex. : `[x] ( ) contrôle à l'écran · (v) installation`.
2. `p5-resume.md`, ligne « Tâche terminée » : exemple de note remplacé par `[x] ( ) contrôle à l'écran` ; tâche cochée `[x]` dans le même tour ; `( )` → `(v)` quand l'utilisateur confirme, sans mesure.
3. `status.sh` : champ JSON `pending_checks` (`{task, check}` restés en `( )`) ; tests : `( )` listé, `(v)` absent, `[x] ( )` reste une tâche faite.
4. Reprise (étape 6) : ligne `Contrôles restants : T<n> — <contrôle>, …` sous le tableau, seulement s'il y en a ; citée à l'étape 7.
5. `closure.md` étape 1 et `engrave.md` gabarit du compte rendu : même ligne lue dans `pending_checks`, recopiée dans la question `Closure`.
6. `CHANGELOG.md` `[Unreleased]` : entrée complétée.
7. Lancer `bash tests/run-all.sh`.
[x] ( ) relancer `/forge` à la reprise pour voir la ligne « Contrôles restants » · suite verte, 4 tests status.sh ajoutés

### T5 — « Tests verts » seulement pour une tâche qui a des tests
**Effort:** XS
**Estimated time:** ≈ 4 min (2-9)
**Actual time:** ≈ 2.1 min agent (incl. 1.9 min checks) · human 0.0 min (0 questions) · 2 files · total ≈ 2.1 min
**Files:** `skills/forge/phases/p5-resume.md`, `CHANGELOG.md`
**Depends on:** T4
**Description:**
1. `p5-resume.md` : « code écrit et tests verts » → « code écrit et tests verts quand la tâche en a », reste inchangé.
2. `CHANGELOG.md` : « whose tests pass » → « whose tests, if any, pass ».
3. Lancer `bash tests/run-all.sh`.
[x] suite verte

## Deployment
None

## Summary
| Task | Effort | Files | Estimated | Actual | Status |
|---|---|---|---|---|---|
| T1 — Délégation hors projet | XS | 3 | ≈ 5 min | ≈ 3.5 min agent (incl. 0.0 min checks) · human 0.0 min (0 questions) · 3 files · total ≈ 3.5 min | [x] |
| T2 — Retrait du worktree lié après toute gravure réussie | S | 4 | ≈ 5 min | ≈ 3.7 min agent (incl. 2.6 min checks) · human 0.0 min (0 questions) · 4 files · total ≈ 3.7 min | [x] |
| T3 — Gravure automatique au retour d'un délégué dont le plan est terminé | S | 3 | ≈ 5 min | ≈ 6.6 min agent (incl. 5.4 min checks) · human 0.0 min (0 questions) · 4 files · total ≈ 6.6 min | [x] |
| T4 — Case de contrôle `( )` / `(v)` à côté de la case de la tâche | M | 7 | ≈ 6 min | ≈ 18.9 min agent (incl. 8.4 min checks) · human 105.1 min (3 questions) · 7 files · total ≈ 124.0 min | [x] |
| T5 — « Tests verts » seulement pour une tâche qui a des tests | XS | 2 | ≈ 4 min | ≈ 2.1 min agent (incl. 1.9 min checks) · human 0.0 min (0 questions) · 2 files · total ≈ 2.1 min | [x] |
| **Total** (5/5 measured) | **2XS, 2S, 1M** | **19** | **≈ 25 min** | **≈ 34.8 min** | |
| **Unplanned** | | | | **≈ 0.0 min** | |
