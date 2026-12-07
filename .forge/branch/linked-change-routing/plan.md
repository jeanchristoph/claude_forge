# Plan — linked-change-routing
**Objective:** Faire passer par la délégation toute modification hors du projet courant, même quand elle naît d'une discussion sans chemin cité, et réserver la lecture du code d'un projet lié à un sous-agent en lecture seule.
**Date:** 2026-12-07
**Estimate:** ≈ 3 files · ≈ 5 min (3-11)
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

## Deployment
None

## Summary
| Task | Effort | Files | Estimated | Actual | Status |
|---|---|---|---|---|---|
| T1 — Délégation hors projet | XS | 3 | ≈ 5 min | ≈ 3.5 min agent (incl. 0.0 min checks) · human 0.0 min (0 questions) · 3 files · total ≈ 3.5 min | [x] |
| **Total** (1/1 measured) | **1XS** | **3** | **≈ 5 min** | **≈ 3.5 min** | |
