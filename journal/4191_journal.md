Base mini-jeu
- minijeu.gd gere le fonctionnement commun des mini-jeux
- en cas d'echec, le joueur peut recommencer et quitter le defi
- un delai de 0,6 seconde evite les redemarrages accidentels

Carte
- carte.gd contient les 4 etapes du jeu
- les boutons changent de couleur selon l'etat
- un chemin pointille relie les differentes etapes


Scene 2 (pont)
- pont.gd bloque le passage tant que le pont n'est pas repare
- apres reparation le joueur peut traverser
- le pont affiche les planches selon son etat
- un message confirme la reparation avant le retour a la carte 

Mini-jeu 1
- minijeu_tri_materiaux.gd gere le tri des materiaux
- les materiaux apparaissent de maniere aleatoire, sans repetition   immediate 
- une erreur termine le mini-jeu et indique le mauvais objet
-


Difficultes rencontrees
- distinguer les etapes disponibles et celles en cours
- dessiner les materiaux avec des formes differentes sans image
- eviter les redemarrages accidentels du mini-jeu