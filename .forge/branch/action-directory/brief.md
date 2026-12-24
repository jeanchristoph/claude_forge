## Objective
Rendre fiables les règles de la forge en les faisant passer de la prose à un contrat d'actions vérifié par du code. Un annuaire en données, unique source de vérité : pour chaque terme métier, l'action, ses préconditions, ses interdits et son script. Un point d'entrée unique `forge.sh <action>` vérifie ces préconditions et renvoie, à chaque appel, les actions permises et interdites. Des hooks construits sur ce même annuaire servent de barrières : écriture hors de ROOT bloquée, outils Bash compris, et rappel des invariants à chaque tour. L'adaptateur MCP reste hors de cette branche, à envisager une fois ces couches éprouvées.

## Scope & rules
