---
name: methode-tests
description: Méthode pour écrire et lancer les tests d'un ticket avant le push. À utiliser pour valider une implémentation, ajouter des tests manquants ou analyser un échec.
---
# Méthode de tests

1. **Partir des critères d'acceptation** de l'issue : chacun doit être couvert par au moins un test.
2. **Couvrir, dans cet ordre** :
   - le cas nominal ;
   - les cas limites (vide, zéro, très grand, unicode, doublons) ;
   - les erreurs attendues (entrée invalide, dépendance indisponible, droits insuffisants) ;
   - la non-régression du bug corrigé, s'il y en a un.
3. **Un test = un comportement**, nommé par ce qu'il vérifie, pas par la fonction testée.
4. **Pas de test fragile** : pas de dépendance à l'heure, à l'ordre d'exécution ou au réseau sans le simuler.
5. **Lancer la suite complète**, pas seulement les nouveaux tests.
6. **En cas d'échec** : reproduire, isoler la cause, la décrire (fichier, entrée, attendu, obtenu).
   Ne jamais affaiblir une assertion pour faire passer un test.

Verdict final, en une ligne : « OK pour pousser » ou « KO » suivi de la liste des échecs.
