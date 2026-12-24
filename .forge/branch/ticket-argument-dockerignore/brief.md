## Objective

1. Lancé depuis `master` par `claude /forge <ticket>`, forge ignore le numéro de ticket et demande quelle branche reprendre. Le ticket doit pouvoir être ouvert sans détour depuis ce lancement.
2. Quand forge met à jour le `.gitignore` d'un projet, il met aussi à jour son `.dockerignore` avec une ligne commentée qui exclut `.forge` de l'image.

## Scope & rules
