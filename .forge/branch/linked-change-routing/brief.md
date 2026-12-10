## Origin
**Tasks:** T16

### Delegated tasks

#### T16 — Délégation : solution hors projet et lecture d'un projet lié
**Effort:** XS
**Files:** `skills/forge/phases/p5-resume.md`, `skills/forge/commands/delegated-mode.md`, `CHANGELOG.md`
**Description:**
1. `skills/forge/phases/p5-resume.md`, sous le ⚠️ de « Délégation — projet lié », ajouter tel quel :
   ```markdown
   ⚠️ Solution en discussion qui exige de modifier un dossier hors de ROOT — proposée par l'utilisateur ou par le modèle, sans chemin cité — → même route : « Demande hors périmètre », puis cette délégation. Jamais d'option « je modifie `<projet>` », « je rédige le correctif » ni « je le fais ici » dans une `AskUserQuestion` : la seule option d'exécution est la délégation.
   ⚠️ Lecture du code d'un projet lié demandée par l'utilisateur (« regarde le code de X ») ou nécessaire à une décision → sous-agent en lecture seule, qui rend sa conclusion ; jamais de lecture par le parent (invariant de `commands/delegation.md`).
   ```
2. `skills/forge/commands/delegated-mode.md`, « Règles communes », sous la règle ROOT, ajouter tel quel :
   ```markdown
   - Besoin d'une modification hors de ROOT — autre projet, autre branche, dossier du parent — → jamais faite ni proposée comme action du délégué : décrite entière dans `out_of_mandate` de `FORGE_DONE` (`SCOPE: linked`) ou en `FORGE_QUESTION` si elle bloque la tâche ; le parent l'ajoute à son plan et la délègue. Lecture du code d'un autre projet → jamais, même règle.
   ```
3. `CHANGELOG.md`, `[Unreleased]`, `### Fixed`, ajouter tel quel :
   ```markdown
   - A change outside the project that comes up in the discussion, without a path given, now also goes through delegation: no question offers to edit the other project from the parent session, and the code of a linked project is only read by a read-only subagent. A delegate that needs a change outside its own folder reports it instead of making it.
   ```
4. Lancer les tests du dépôt qui contrôlent le skill, s'il y en a.

## Objective
Faire passer par la délégation toute modification hors du projet courant, même quand elle naît d'une discussion sans chemin cité, et réserver la lecture du code d'un projet lié à un sous-agent en lecture seule.

## Scope & rules
- Texte des trois ajouts validé par l'utilisateur : recopié tel quel, sans reformulation.
- Aucune autre règle du skill n'est modifiée.
- À chaque grave du parent, le worktree de chaque projet lié du plan est retiré — `run` en sortie `0` fusion faite ou non, rien à graver ou écarté —, dès que son working tree est propre et que la branche est poussée (`origin/<branche>` égale à la branche locale, après `fetch`). La branche est gardée.
- Worktree gardé seulement si : dossier principal du projet lié, modifications non commitées, branche non poussée, erreur git — raison dans le JSON (`main working tree`, `uncommitted changes`, `not pushed`, `git error`), affichée sous le tableau de livraison avec la commande de retrait.
- `git worktree remove` sans `--force`, jamais de suppression de branche. Appel du script après chaque gravure réussie d'un projet lié obligatoire dans `engrave.md`. La Clôture garde son appel actuel.
- Un délégué qui revient avec toutes ses tâches `done` est gravé automatiquement (commit + push de sa branche, sans fusion ni question), worktree lié gardé jusqu'au grave du parent ; un retour avec une tâche `blocked` n'est pas gravé.
- Branche liée gravée au retour : le grave du parent ne la fusionne jamais ; il vérifie seulement qu'elle est gravée (working tree propre, branche poussée) et retire son worktree.
- Tâche terminée = code écrit et tests verts quand elle en a. Un contrôle restant est une case `( )` à côté du `[x]`, passée à `(v)` une fois confirmé ; listé à la reprise, à la clôture et au grave ; il ne mesure rien.
