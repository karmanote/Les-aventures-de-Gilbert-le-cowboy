extends Node
## Ce qu'on garde d'un niveau à l'autre pendant la partie.
## C'est un "autoload" : Godot le charge tout seul au lancement et il ne disparaît jamais,
## même quand on change de niveau (Projet > Paramètres du projet > Globals).
## On y accède de n'importe quel script avec le mot Partie, par exemple : Partie.bouteilles

var bouteilles = 0   # les bouteilles de whisky de Gilbert, gardées entre les niveaux
