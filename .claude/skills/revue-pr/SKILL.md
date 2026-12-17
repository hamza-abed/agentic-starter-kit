---
name: revue-pr
description: Grille de revue d'une pull request. À utiliser pour relire une PR avant merge et rédiger des remarques classées.
---
# Revue de PR

Lire d'abord l'issue liée et ses critères d'acceptation, puis le diff complet.

## Grille
- **Correction** : le code fait-il ce que l'issue demande, y compris les cas limites ?
- **Sécurité** : entrées validées, pas de secret en dur, pas d'injection (SQL, shell, HTML), droits vérifiés.
- **Architecture** : cohérent avec le CLAUDE.md ; pas de couplage ni de dépendance injustifiés.
- **Tests** : présents, pertinents, ils échoueraient si le code était faux.
- **Lisibilité** : noms clairs, fonctions courtes, pas de code mort ni de commentaires obsolètes.
- **Périmètre** : la PR ne fait que ce que dit le ticket ; une PR trop grosse est à signaler.

## Format de sortie
- **Bloquant** : à corriger avant merge (fichier:ligne, problème, correction proposée).
- **Non bloquant** : suggestions.
- **Verdict** : « prêt à merger » ou « changements demandés ».
