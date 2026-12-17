# Plan — engrave-pull-before-merge
**Objective:** Récupérer les commits distants de chaque branche avant de la fusionner ou de la pousser pendant un `grave`.
**Date:** 2026-12-17
**Estimate:** ≈ 6 files · ≈ 9 min (6-20)
**Actual:** ≈ 2.6 min agent (incl. 3.5 min checks) · human 6.6 min (1 questions, 3.6 min) · delegates 0.0 min in parallel · total ≈ 9.2 min

## Tasks

### T1 — Action `pull` dans la séquence de livraison
**Effort:** S
**Estimated time:** ≈ 4 min (3-9)
**Actual time:** ≈ 1.7 min agent (incl. 0.8 min checks) · human 0.0 min (0 questions) · 2 files · total ≈ 1.7 min
**Files:** `skills/forge/scripts/engrave.sh`, `tests/engrave.test.sh`
**Description:**
- Séquence : `add`, `commit`, `pull`, `push` de la branche ; puis, pour chaque cible, `checkout`, `pull`, `merge`, `push` ; enfin `checkout` de retour.
- Branche livrée comprise : elle peut aussi être en retard ; son `pull` passe après le commit, sur un arbre propre.
- `git pull --no-rebase --no-edit <remote> <branche>`, quelle que soit la configuration git du poste : fast-forward sur un simple retard, commit de merge sur des historiques divergents. Jamais de rebase ni de `--force`.
- Branche absente du distant (premier push) → `pull` en `done`, détail `no remote branch`, la séquence continue.
- Conflit pendant le pull → arrêt, `failed` / `conflict` avec les fichiers concernés. Distant injoignable → `git error`.
- Tests : cible en retard, cible divergente, branche livrée en retard, branche absente du distant, conflit au pull, distant injoignable, aperçu sans écriture. Tests de push rejeté par un hook du dépôt distant.

[x] 58 tests verts ; `--ff` ajouté au pull pour neutraliser un `pull.ff=only` du poste

### T2 — Consigne de livraison et documentation
**Effort:** S
**Estimated time:** ≈ 5 min (3-11)
**Actual time:** ≈ 0.4 min agent (incl. 0.0 min checks) · human 0.0 min (0 questions) · 4 files · total ≈ 0.4 min
**Files:** `skills/forge/commands/engrave.md`, `README.md`, `README.fr.md`, `CHANGELOG.md`
**Description:** Décrire l'action `pull`, ses détails et ses échecs dans `engrave.md`, gabarit de compte rendu compris. Répercuter la séquence dans les deux README et ajouter une entrée `Fixed` sous `[Unreleased]`.

[x] documentation seule, aucun test ne la couvre

## Risks
- Le `pull` de la branche livrée peut ramener des commits d'un autre poste : ils partent alors aussi dans les cibles, sans nouveau passage des tests.
- `docs/demo.sh` et `docs/demo.gif` montrent encore l'ancienne séquence — hors périmètre, GIF à régénérer sous WSL.
- Le skill installé garde l'ancien comportement jusqu'à sa réinstallation.

## Deployment
None

## Summary
| Task | Effort | Files | Estimated | Actual | Status |
|---|---|---|---|---|---|
| T1 — Action `pull` dans la livraison | S | 2 | ≈ 4 min | ≈ 1.7 min agent (incl. 0.8 min checks) · human 0.0 min (0 questions) · 2 files · total ≈ 1.7 min | [x] |
| T2 — Consigne et documentation | S | 4 | ≈ 5 min | ≈ 0.4 min agent (incl. 0.0 min checks) · human 0.0 min (0 questions) · 4 files · total ≈ 0.4 min | [x] |
| **Total** (2/2 measured) | **2S** | **6** | **≈ 9 min** | **≈ 2.1 min** | |
| **Unplanned** | | | | **≈ 0.5 min** | |
