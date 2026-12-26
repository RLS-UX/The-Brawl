# The Brawl iOS - audit jour 1, nuit du 26 décembre 2026

Branche : marvin/brawl-ios-nuit, depuis main 48ff6b5. Rien n'a été compilé côté Marvin, Rémy compile sur son Mac et teste sur son iPhone.

## État v1 relu en entier

14 fichiers Swift, 1125 lignes, projet Xcode iOS 15.0, Swift 5.0, iPhone et iPad, portrait, une seule cible application, aucune cible de tests.

- The_BrawlApp.swift et ContentView.swift : entrée, écran logo 2 secondes, puis lanceur. CoreData branché mais inutilisé par le jeu.
- Screens/launcherGame.swift : règle tirée au hasard parmi 5, secousse pour en changer, boutons 1 Players et 2 Players, roue dentée réglages.
- Screens/gameViewOneP.swift : solo contre IA simple, timer 0,5 s, boutons Shield, Load, Sabotage, Attack.
- Screens/gameViewTwoP.swift : 2 joueurs même téléphone, haut retourné à 180 degrés, flèche de tour, écran de fin toucher pour recommencer.
- Managers - Data/WoodFight.swift : moteur v1, fonction gameManager avec ordres numérotés 1 à 8, cartes 1 à 12.
- Managers - Data/Data.swift : 5 règles en anglais, noms par défaut.
- Managers - Data/shakeReceive.swift : détection de secousse.
- Screens/Extracted : centerScreen, gamerInfo, myAds, settingModal, topScreen.
- Persistence.swift : gabarit CoreData d'origine, modèle Item timestamp, aucun usage jeu.

## Écarts v1 contre web app actuelle

1. Règle affichée fausse : Data.swift annonce bouclier initial 7, le code démarre à 4, la web aussi à 4. À corriger dans les textes, pas dans le moteur.
2. Attaque égale au bouclier : v1 compte un coup au but à 0 dégât et fait perdre la charge du défenseur. Web : puissance strictement supérieure au bouclier pour blesser, sinon tout est bloqué et la charge du défenseur tient. Le nouveau moteur suit la web.
3. Charge et attaque obligatoire : v1 masque les autres boutons quand on est chargé, mais le moteur n'interdit rien. Web : refus aussi côté serveur. Le nouveau moteur refuse toute action autre qu'attaquer quand le joueur courant est chargé.
4. Valeur de charge : v1 l'écrit dans le journal d'attaque chargée, web la cache aux autres et ne révèle qu'à l'attaque. Le nouveau moteur ne met jamais la valeur dans le message de charge.
5. Noms réglages : settingModal modifie une copie locale, le bouton Save est commenté, les noms ne reviennent ni au lanceur ni aux parties, et gameViewTwoP affiche Player 1 et Player 2 en dur. À brancher jour 2 ou 3 avec un modèle partagé.
6. IA solo : seuils bouclier inférieur à 7 changer, supérieur à 10 charger, sinon hasard 5 à 8, avec un theOrder initial à 7 qui fausse le premier tour. Web : bots adaptatifs, ciblage, 1 à 3 bots. Jour 2.
7. Fin de partie solo : aucun écran de fin dans gameViewOneP, la partie reste figée quand un joueur tombe à 0 ou moins. Deux joueurs a un écran de fin. À corriger jour 2.
8. Santé négative possible v1, pas de borne à 0, pas de score, pas de classement. Nouveau moteur borne à 0 et tient dégâts et éliminations pour le barème web.
9. CoreData et Persistence : gabarit mort, fatalError en cas d'erreur de magasin. À retirer proprement un jour calme, pas cette nuit, pour ne pas casser la compilation de Rémy.
10. Textes anglais, fautes et noms de variables d'époque : oderExe, healtColor, randMildle. On ne renomme pas la v1 en bloc, on remplace écran par écran sur le nouveau moteur.

## Socle ajouté cette nuit, additif

- The Brawl/Managers - Data/BrawlEngine.swift : moteur pur Foundation, 2 à 6 joueurs, modèle partie partagé, actions typées, carte injectée pour tests déterministes, journal d'événements en français, score barème web, ordre de tour qui saute les éliminés.
- The Brawl/Managers - Data/BrawlGameModel.swift : pont ObservableObject pour SwiftUI, tirage de carte, erreurs en français, reset.
- Tests/BrawlEngineTests.swift : 10 tests moteur. Hors cible application, à ajouter à une cible Unit Testing créée dans Xcode.
- project.pbxproj : les deux fichiers moteur ajoutés à la cible application. Aucun écran v1 modifié, aucun comportement visible changé.

## À compiler et tester chez Rémy

1. Ouvrir la branche marvin/brawl-ios-nuit dans Xcode, compiler sur iPhone : la v1 doit se comporter comme avant.
2. Optionnel mais utile : File, New, Target, Unit Testing Bundle, nom The BrawlTests, ajouter Tests/BrawlEngineTests.swift à cette cible, Product, Test. Les 10 tests doivent passer.
3. Signaler toute erreur de compilation telle quelle, capture ou texte, avant le jour 2.

## Prochain jour

Jour 2, solo : brancher gameViewOneP sur BrawlGameModel, bots adaptatifs 1 à 3, écran de fin solo, noms et pseudo, zéro scroll. Le multi en ligne reste pour plus tard dans la semaine.
