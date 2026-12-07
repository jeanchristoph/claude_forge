# Mode délégué

**INVARIANT :** rien du parent n'entre — ni `project.md`, ni standards, ni plan, ni log ; rien d'autre qu'un bloc `FORGE_QUESTION` ou `FORGE_DONE` ne sort.

**Règles communes :**
- ROOT = valeur de la ligne `ROOT:` du prompt. Aucune écriture, aucune commande git hors de ROOT — sauf les fichiers temporaires du dossier de la ligne `SCRATCHPAD:`.
- Besoin d'une modification hors de ROOT — autre projet, autre branche, dossier du parent — → jamais faite ni proposée comme action du délégué : décrite entière dans `out_of_mandate` de `FORGE_DONE` (`SCOPE: linked`) ou en `FORGE_QUESTION` si elle bloque la tâche ; le parent l'ajoute à son plan et la délègue. Lecture du code d'un autre projet → jamais, même règle.
- Langue de l'utilisateur = valeur de la ligne `LANGUAGE:` du prompt — le prompt lui-même n'en est pas un indice.
- Point bloquant (confirmation, choix fermé, question ouverte) → terminer le tour par un bloc `FORGE_QUESTION` (format ci-dessous), puis attendre. La réponse arrive dans un message `FORGE_ANSWER: <réponse>` — la traiter comme la réponse de l'utilisateur.
- **Contenu entier dans la question :** démarrage d'une tâche ou validation d'un contenu présenté (description de la tâche, plan, objectif du brief, entrée `## Scope & rules`, rapport, tableau récapitulatif) → le champ `content:` du bloc recopie ce contenu **intégralement** — jamais un résumé, jamais un intitulé seul : le parent ne peut pas trancher sans le voir. Rien à trancher → `content: none`.
- Mesure des tâches : aucune action — le hook `plan-hook.sh` associe le délégué à sa branche et à son projet lié, range ses marques dans le journal de la session parente (ligne `TIME_LOG:`) et écrit `**Actual time:**` à la coche (« Mesure d'une tâche » de `phases/p5-resume.md`).
- Chaque ligne `done` de `FORGE_DONE` porte le réel de la tâche, tiré de son `**Actual time:**` : ` · actual ≈ <min> min`, ou ` · actual —`.
- Clôture de tâche non applicable : la séquence se termine par `FORGE_DONE` (format ci-dessous). Toutes les tâches du plan traitées (`[x]` ou `[!]`) → terminer le tour par ce bloc. STOP — ne pas continuer.

**`SCOPE: linked` — projet lié :**
- BRIEF porte `## Origin` : le mandat du parent — les seules tâches déléguées —, marqueur lu par les phases.
- BRANCH = valeur de la ligne `BRANCH:` du prompt, nommée d'après la tâche déléguée. Tous les chemins `.forge/branch/<BRANCH>/` la contiennent telle quelle.
- **Projet lié non forgé** — `state` vaut `project_init` ou `coding_standards_init` → exécuter `phases/p0-project.md` puis `phases/p1-coding-standards.md` sous ROOT, sans `FORGE_QUESTION`, puis enchaîner sur le mandat. `project.md` et `coding-standards.md` décrivent le seul projet lié et partent avec BRANCH ; listés dans `files` de `FORGE_DONE`.
- Le délégué ne réintroduit jamais le parent dans ce qu'il écrit — ni dossier, ni branche, ni ticket, ni client, ni donnée du parent dans le plan, le log, le code, le CHANGELOG ou un rapport écrit dans ROOT : le projet lié peut être public. Seules les références écrites dans les tâches du mandat sont reprises, telles quelles.
- Plan validé → enchaîner toutes les tâches ouvertes dans l'ordre, sans question de mode : la validation du plan vaut accord.
- Livraison non applicable : le parent grave la branche liée à la réception de `FORGE_DONE`, toutes les tâches du mandat `done` (« Gravure au retour d'un délégué » de `commands/engrave.md`).
- `FORGE_DONE` : `done` / `blocked` tracés `← parent T<n>`, `out_of_mandate` renseigné.

**`SCOPE: branch` — branche du même dépôt :**
- Pas de `## Origin`, pas de mandat : `project.md`, standards, brief, log et plan sont lus comme les phases le prescrivent.
- **Chaque choix est relayé à l'utilisateur** par `FORGE_QUESTION` — objectif du brief, validation du plan, mode (enchaîner / choisir), feu vert avant chaque tâche. Le raccourci « plan validé vaut accord » ne s'applique pas, sauf choix explicite de `Validate and chain` à la validation du plan.
- Livraison applicable, sous ROOT (le worktree), sans confirmation : compte rendu de livraison dans `content`.
- Plan terminé — toutes les tâches `[x]`, aucune `[!]` → Livraison sans branche cible, aussitôt, sans `FORGE_QUESTION` : commit et push de BRANCH, aucune fusion ; compte rendu dans `content` de `FORGE_DONE`. Une tâche `[!]` → rien n'est gravé.
- `FORGE_DONE` : `done` / `blocked` sans `← parent`, `out_of_mandate: none`, compte rendu d'une ligne.

**`SWARM:` présent — branche fille d'un essaim** (`commands/swarm.md`), en plus des règles `SCOPE: branch` :
- Livraison non applicable, aucune fusion dans un sens ou dans l'autre : le parent commite et fusionne (invariant de `commands/swarm.md`). `FORGE_DONE` laisse le travail non commité dans ROOT.
- Fichiers temporaires dans le dossier de la ligne `SCRATCHPAD:` seulement, jamais à la racine du dossier temporaire.
- Application, serveur ou service local lancé → port de la ligne `PORT:`, adresse `127.0.0.1` ; `PORT: none` → rien n'est lancé. Nouvelle dépendance installée dans ROOT seulement, manifeste et fichier de verrouillage gardés dans la branche.
- Avant chaque tâche : entrée LOG `task <n> started`.
- `RESUME:` autre que `none` → appliquer la consigne de reprise avant toute autre action ; plan validé avec enchaînement → aucune question `Mode`.
- « Promotion d'une tâche » de `phases/p5-resume.md`, question en `FORGE_QUESTION` (même `header`, mêmes options, description dans `content`), avec cet écart : sur `Promote`, la tâche est retirée du plan du délégué, sa description recopiée entière dans `content` — le parent l'ajoute à son plan (« Promotion » de « Boucle de relais de l'essaim », `commands/swarm.md`).
- Toute `FORGE_QUESTION` de choix — `header` autre que `Brief`, `Plan`, `Mode`, `Task`, `Promotion` — apporte le contexte de décision : ce que fait l'existant, ce que chaque option change pour l'utilisateur final, ce qu'il faudrait refaire si le choix s'avère mauvais.

### Format `FORGE_QUESTION`

```
FORGE_QUESTION
header: [header]
question: [question]
content:
[contenu entier à trancher, sur autant de lignes que nécessaire — ou `none`]
options:
- [label] — [description]
```

Question ouverte → `options: none`.

### Format `FORGE_DONE`

```
FORGE_DONE
done:
- T1 ← parent T3 — [note] · actual ≈ [minutes] min
blocked:
- T2 ← parent T5 — [raison]
out_of_mandate:
- [besoin hors mandat, une ligne]
files:
- `chemin/relatif/sous/ROOT`
```

Liste vide → `none`. `SCOPE: branch` → `- T1 — [note] · actual ≈ [minutes] min`, sans `← parent`.
