# Guide du code de Gilbert le Cowboy

Ce fichier explique où se trouve quoi, pour s'y retrouver quand on débute.

## Les dossiers

- **Scenes/** : les niveaux (`Test.tscn`, `Train.tscn`). Ouvre-en un et appuie sur **F6** pour le lancer.
- **Prefabs/** : les morceaux qu'on pose dans les niveaux (Gilbert, un bandit, une bouteille, un wagon...).
- **Scripts/** : le code. Chaque prefab a son script, avec le même nom.
- **Assets/Sons/** : les sons. Pour changer un son, remplace le fichier en gardant le même nom.

## Les scripts, du plus simple au plus long

| Script | Ce qu'il fait |
|---|---|
| `partie.gd` | Garde les bouteilles de Gilbert d'un niveau à l'autre. |
| `kill_zone.gd` | Le vide sous le niveau : ce qui tombe dedans est puni. |
| `bouteille.gd` | Une bouteille de whisky à ramasser. |
| `onomatopee.gd` | Les « PAN ! » et « PAF ! » qui montent et s'effacent. |
| `hud.gd` | Le texte en haut de l'écran (confiance et whisky). |
| `menu_pause.gd` | Le menu pause (touche Échap). |
| `fin_du_niveau.gd` | Le panneau de fin : on passe au niveau suivant. |
| `poney.gd` | El Salvador Destructor, le poney de Gilbert. |
| `bullet.gd` | Une balle en plastique qui va tout droit. |
| `decor.gd` | Fait défiler le décor du fond (le train qui roule). |
| `platform.gd` | Une plateforme provisoire (un simple rectangle). |
| `wagon.gd` | Un wagon du train, dessiné avec des formes simples. |
| `couche_decor.gd` | Dessine les montagnes, les cactus, le ciel... |
| `bandit.gd` | L'ennemi de base. |
| `camera_2d.gd` | La caméra : elle regarde devant et fait trembler l'écran. |
| `player.gd` | Gilbert lui-même : le plus gros script, commence par le haut. |

## Les mots qu'on croise partout

- **`const`** : un réglage qui ne change jamais pendant le jeu. Ils sont tous en haut des scripts, en MAJUSCULES : c'est là qu'on modifie les nombres pour tester.
- **`var`** : une valeur qui change pendant le jeu (la vie, la vitesse...).
- **`@export`** : une variable qu'on peut aussi régler dans l'**Inspecteur** de Godot, différemment pour chaque objet posé dans le niveau.
- **`func _ready()`** : appelée une seule fois, quand l'objet apparaît.
- **`func _process(delta)`** et **`func _physics_process(delta)`** : appelées à chaque image (environ 60 fois par seconde). `delta` = le temps écoulé depuis l'image d'avant, en secondes.
- **`$NomDuNoeud`** : un nœud rangé dans la scène, par exemple `$Camera2D` ou `$Apparence`. Si tu renommes un nœud dans Godot, il faut aussi changer son nom dans le script.
- **`velocity`** : la vitesse d'un personnage. `move_and_slide()` le fait avancer selon cette vitesse.
- **`queue_free()`** : supprime l'objet du niveau.
- **`_on_..._body_entered`** : des fonctions branchées dans l'éditeur (onglet **Nœud > Signaux**). Godot les appelle quand quelque chose entre dans une zone. Ne les renomme pas, sinon le branchement casse.
- **`has_method("...")`** : « est-ce que cet objet sait faire ça ? ». Par exemple, une balle ne fait des dégâts qu'aux objets qui ont une fonction `prendre_degats`.

## Comment les objets se parlent

Les objets s'appellent entre eux avec des fonctions aux noms clairs :

- Une balle ou un bandit appelle `prendre_degats(degats, poussee)` sur ce qu'il touche.
- Le vide appelle `tomber_dans_le_vide()`.
- Une bouteille appelle `ramasser_bouteille()` sur Gilbert.
- Le poney appelle `monter_sur_poney()` sur Gilbert.
- Gilbert appelle `recevoir_glissade(...)` et `recevoir_coup_de_pied(...)` sur les ennemis, et `$Camera2D.secouer(force, attenuation)` pour faire trembler l'écran.
