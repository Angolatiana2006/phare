tache : gray box 

scene 1 : bord de la mer
scripts/lieu.gd : readaptation du version de depart pour notre projet , bloc(), zone(), ecrire(), ellipse()
bord_de_mer.gd : etape : construction de la mer, rochers, zone du chemin chemin, draw la page / bateau brise
difficulte : se deplacer librement, affichages de la carte apres le dialogue, pour l adapter j ai laisse le joueur explorer et s est apres qu on affiche la carte 


scene 4 : foret
rajout dans scenes/lieux : foret.tscn 
rajout dans scripts/lieux : foret.gd
rajout dans dialogues.json : les nouvelles dialogues utiliser pour la partie foret  "foret_arrive"

mini-jeu 3 (runner):
creer la scene miniJeux runner 
configurer le nom_miniJeux = "runner"
creer les obstacles (racine, rocher, tranche, branche)
creer une fonction qui permet de sauter 
creer une fonction qui permet de compter le nombre de vie restant (lors d une collision le vie diminuera)
creer une autre fonction qui permet de savoir la distance entre le phare et la position actuelle ( la progression du jouer de sa position actuelle vers le phare)
creer une fonction partie_terminer(echec) raison si la vie < 0
ajouter les decors
ajout des effets sonores pour le saut, choc , atterissage
ajout du pop up a l ecran pour presenter le jeux 
integration avec la carte apres jeu reussi retour vers la carte pour aller au phare

en cours 
reglage de la difficulte de la vitesse , obstacles ( saut)

difficulte
creer la fonction qui permet qu a chaque fois qu on touche une obstacles une vie parmis les 3 diminue 
faire le dessin du decore
integration du jeu avec la carte 