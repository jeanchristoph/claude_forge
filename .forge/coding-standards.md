# Claude_forge

Conventions de formulation pour les fichiers d'instructions du skill (`skill/SKILL.md`, `skill/phases/*.md`). Norme continue, jamais un audit ponctuel.

## Formulation des instructions

- Infinitif impératif uniquement : Lire, Écrire, Générer, Vérifier, Afficher, Poser, Croiser, Décomposer. Jamais de futur, de conditionnel de politesse, ni de sujet autre que Claude sous-entendu.
- Zéro remplissage : pas de justification, pas de reformulation, pas de phrase de transition. Une instruction = une action.
- Étapes séquentielles → liste numérotée sous un en-tête `## Actions — dans l'ordre` / `## Étapes — dans l'ordre`. Jamais de prose narrative pour décrire une séquence.
- Conditions/critères de déclenchement → liste à puces, jamais numérotée (une puce = un critère indépendant, pas une étape).
- Logique conditionnelle → `Si <condition> → <conséquence>`. La flèche `→` remplace systématiquement « donc », « alors », « dans ce cas ».
- Décision binaire → les deux issues toujours explicites, jamais une seule sous-entendue : `Sur confirmation → ...` / `Sur refus → ...`, ou `Silencieuse (automatique)` / `Substantielle (confirmation obligatoire)`.
- Clause de garde en tête de fichier/section, sous `## Garde` : condition de sortie précoce vérifiée avant toute autre action, court-circuite le reste si remplie.
- Label structurant en tête de paragraphe, gras + deux-points, un seul par paragraphe : `**Condition :**`, `**Déclencheur :**`, `**Réaction — dans l'ordre :**`, `**INVARIANT :**`.
- Titre de section au format `Nom — qualificatif` (tiret cadratin) quand une précision d'ordre ou de nature est nécessaire : « Actions — dans l'ordre », « Réaction — dans l'ordre ». Si l'ordre d'exécution entre sections compte, le dire en majuscules dans le titre : « exécuter EN PREMIER ».
- Règle absolue/invariant → énoncée une seule fois dans tout le skill, en gras ; jamais reformulée ni dupliquée ailleurs (renvoyer vers elle, ne pas la réécrire).
- Fin de séquence toujours explicite : `STOP — ne pas continuer` (halte dure) ou renvoi littéral « Revenir à la section « Détection d'état » de `SKILL.md` pour enchaîner sur l'état suivant. » (halte molle). Jamais de fin implicite.
- Réplique que Claude doit prononcer à l'exécution → citée verbatim en anglais, en blockquote `>` ou entre guillemets, formulée en question fermée si une confirmation est attendue. Une réplique = une ligne. Exception : une question à choix (`AskUserQuestion`) est rendue dans la langue de l'utilisateur — ses libellés anglais dans le skill sont des références internes, jamais l'affichage.
- Placeholder à substituer par une valeur d'exécution (branche, chemin réel) → chevrons `<BRANCH>`. Placeholder à remplir dans un gabarit de sortie → crochets `[Titre]`, `[1 phrase]`. Ne jamais mélanger les deux conventions dans le même fichier.
- Libellé de structure d'un fichier produit (titre de section, nom de champ, en-tête de colonne) → toujours en anglais, figé littéralement dans l'instruction : `## Objective`, `## Scope & rules`, `## Tasks`, `**Effort:**`. Seul le contenu rédigé suit la langue de l'utilisateur. Un libellé traduit rend instable toute relecture programmatique (migration, hook, `grep`) d'un projet à l'autre. Exception unique : le rapport de clôture ClickUp (`AAAAMMJJ-clickup-report.txt`), rédigé intégralement dans la langue de l'utilisateur, labels compris — destiné à un lecteur humain, jamais relu programmatiquement.
- Chemin, identifiant, variable → toujours en inline code, jamais en texte nu.
- Piège connu ou contrainte à ne pas violer → préfixe `⚠️` seul en tête de ligne, jamais noyé dans un paragraphe.
- Terme du domaine du skill (Brief, Plan, État, Scope & rules, Hors périmètre, Historisation) → toujours le même mot une fois introduit, jamais de synonyme.

## Nommage des fichiers

- Nom de fichier et de dossier → kebab-case, minuscules : `p0-project.md`, `forge-precompact.sh`, `install-windows.bat`, `explanation-<sujet-slug>.md`. Jamais d'underscore : le kebab-case est la convention des commandes shell (`apt-get`, `docker-compose`), l'underscore reste réservé aux identifiants de code (modules, variables) où le tiret serait un opérateur.
- Lanceur destiné à un terminal → suffixe de plateforme explicite : `-windows` / `-unix`. `unix` couvre Linux, macOS et WSL — jamais `linux`, qui exclut les deux derniers.
- Fichier produit par le skill dans un projet cible → nom en anglais, au même titre que les libellés de structure : `brief.md`, `log.md`, `plan.md`, `explanation-*.md`.

## Fins de ligne

- Fins de ligne figées par `.gitattributes`, jamais laissées à `core.autocrlf` : `*.sh` en `eol=lf`, `*.bat` et `*.ps1` en `eol=crlf`.
- ⚠️ Un `.sh` livré en CRLF porte un shebang invalide et devient inexécutable sous Unix et WSL après un clone Windows.

## Règles et mesures universelles

- Règle, mesure ou calcul → énoncé pour l'unité générique, la tâche, et appliqué tel quel à chacune de ses formes : tâche ordinaire de la session principale, tâche d'une branche fille d'essaim, tâche d'un projet lié. Une variante propre à une forme n'existe que si sa raison est écrite à côté (`BUSINESS_RULE:` ou `⚠️`) — jamais par défaut, jamais en silence.
- Valeur comparée à une autre (prévu / réel, estimé / mesuré) → comptée de la même façon des deux côtés : même unité, même granularité. Jamais une somme par tâche face à un comptage unique par branche.
- Agrégat de plusieurs unités (tâche-branche d'essaim, tâche déléguée à un projet lié) → jamais compté comme une unité de plus dans un calcul fondé sur les unités : ses unités y entrent une par une.
- Une tâche : estimation = vérifications + fichiers × minutes par fichier ; réel = travail entre son départ et sa coche, vérifications comprises. La confection du plan n'y entre jamais.
- Une tâche qui en regroupe d'autres (tâche-branche, tâche liée) : estimation et réel = somme de ses tâches, vérifications comprises, rien d'autre.
- Lancement, fusion et confection du plan : ni estimés, ni mesurés à part.

## Tests

- Pendant une tâche → seuls les tests qui couvrent les fichiers modifiés : test du même nom, puis tests des fichiers qui les appellent. Test rouge → corriger avant de cocher la tâche.
- Fichier modifié sans test qui le couvre → le signaler dans la note de la tâche.
- Suite complète → une fois à chaque `grave`, avant la livraison, ou à la demande ; jamais pendant une tâche. Test rouge → livraison arrêtée, à corriger d'abord. Dispense : seulement si l'utilisateur la demande, pour ce `grave` seul. Commande dans `## Tools & access` de `.forge/project.md`.
- Fichier de test → source `tests/test-runner.sh`, un `run_test` par cas, `report_results` en dernière ligne. Les cas tournent en parallèle : chacun n'écrit que dans son bac à sable.

## Contrôles de démarrage

- `scripts/checks.sh` appelé par une instruction du skill → toujours détaché, jamais attendu ni lu : `bash <SKILL_DIR>/scripts/checks.sh --root <ROOT> </dev/null >/dev/null 2>&1 &`, rien affiché, rien dans LOG — démarrage, écriture du brief et tout nouvel appel.
- ⚠️ Seule exception : `engrave.sh`, qui l'appelle de l'intérieur et attend son résultat avant tout commit — la livraison ne commite jamais sans la règle `.gitignore` en place.
