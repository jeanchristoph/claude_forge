# Brief

## Structure du brief

`brief.md` contient deux sections, dans cet ordre : `## Objective` (le but de la tâche) puis `## Scope & rules` (règles immuables, contraintes techniques, périmètre et hors périmètre valables pour toute la durée de la branche — vide à la création). Les décisions ponctuelles vont dans LOG, jamais dans `brief.md`.

⚠️ `## Objective` et `## Scope & rules` sont des libellés fixes, écrits tels quels quelle que soit la langue de l'utilisateur — seul le contenu des sections suit sa langue.

En mode délégué `SCOPE: linked`, `## Origin` précède ces deux sections : écrit par le parent (section « Délégation — projet lié » de `commands/delegation.md`), jamais par cette phase. En mode délégué `SCOPE: branch`, le brief est rédigé ici comme pour toute branche.

## Garde — mode délégué

En mode délégué (section « Mode délégué » de `SKILL.md`), les questions de l'étape 2 → `FORGE_QUESTION` : la question d'objectif avec `options: none` et `content: none` ; la validation avec `header` `Objective`, options `Validate` / `Cancel`, l'objectif reformulé entier dans `content`.

⚠️ Ne jamais utiliser `mkdir` sur les chemins `.forge/` — Write tool crée les dossiers parents automatiquement.

## Actions — dans l'ordre

1. Pré-remplir `## Objective` si l'intention est exprimée dans l'argument, le trigger ou la conversation.
2. Si `## Objective` ne peut pas être pré-remplie :
   - Poser la question : "What's the goal of this task?" Réponse → « Question au lieu d'un objectif » de `SKILL.md`.
   - Reformuler en 2-3 phrases claires, puis poser le choix avec `AskUserQuestion` — `header` : `Objective`, options `Validate` / `Cancel` — motif « Validation d'un contenu » de `SKILL.md` : le changement demandé arrive en texte libre, reformuler, reposer la question.
   - Questions sur les points flous → attendre réponse ; relancer si flou persiste.
   - Écrire `## Objective` uniquement après validation explicite.
3. Écrire `.forge/branch/<BRANCH>/brief.md` — `## Objective` remplie, `## Scope & rules` vide — et `.forge/branch/<BRANCH>/log.md` vide, s'il est absent. Créer le dossier vide BRANCH_INPUT `.forge/branch/<BRANCH>/input/`, s'il est absent.
4. Hors mode délégué, exécuter `bash <SKILL_DIR>/scripts/checks.sh --root <ROOT> </dev/null >/dev/null 2>&1 &`, détaché comme au démarrage, jamais attendu ni lu, rien affiché, rien dans LOG.
   ⚠️ Le lancement du démarrage tourne avant la création d'une branche depuis `main` / `master`, où `checks.sh` ne fait rien : seul ce second passage exclut BRANCH_INPUT de git dès son apparition.

## Analyse

Lire `.forge/coding-standards.md`.

Croiser `@.forge/project.md` avec l'objectif. Points flous → clarifier avant de continuer. Si tout clair → continuer directement à l'État 4 : lire et exécuter `phases/p4-plan.md`.