# The Brawl iOS - plan 7 jours, mission de nuit

Objectif : porter la v1 iOS de 2021 au niveau de la web app, par petites étapes sur la branche marvin/brawl-ios-nuit. Marvin prépare et push avec approbation, Rémy compile et teste sur iPhone chaque matin. Rien sur main sans feu vert de Rémy.

- Jour 1, fait cette nuit : audit complet, moteur pur testable BrawlEngine, modèle SwiftUI, tests, règles web 30 PV, bouclier 4, cartes 1 à 12, charge obligatoire, charge cachée.
- Jour 2, solo : écran solo sur le nouveau moteur, 1 à 3 bots adaptatifs à 30 PV, ciblage par toucher une carte, écran de fin, rejouer, retour menu.
- Jour 3, thèmes et interface : Papier par défaut, thèmes web portés en SwiftUI, zéro scroll, vie bouclier charge sur une ligne, réactions, captures iPhone regardées.
- Jour 4, 2 joueurs même téléphone sur le nouveau moteur, haut retourné, noms réglages enfin branchés, tutoriel 9 étapes si le solo tient.
- Jour 5, multi en ligne : réutiliser le serveur Brawl existant, salon avec code, 2 à 6 joueurs, polling, refus serveur charge obligatoire déjà en place côté web.
- Jour 6, scores : classement partagé top 20, barème dégâts x5, éliminations x50, PV restants x2, 100 si victoire, envoi borné et recalculé côté serveur comme la web.
- Jour 7, polish et test réel : animations légères, haptique, accessibilité, icône, partie solo complète et partie multi sur iPhone, corrections, point de semaine.

Limites dites : pas de compilation côté Marvin, pas de publication, pas de fusion sur main sans décision de Rémy. Le point dur attendu est le multi en ligne propre et les tests réels, pas le moteur.
