# Guide du code de Gilbert le Cowboy

Ce fichier explique où se trouve quoi, pour s'y retrouver quand on débute.

## Les dossiers

- **Scenes/** : les niveaux et les cinématiques. Ouvre-en un et appuie sur **F6** pour le lancer.
  - `Train.tscn` : niveau 1, sur le train.
  - `CinematiqueTrainDesert.tscn` : la cinématique après le crash du train (Gilbert, Ferdinand, Jacqueline, Jack Daniel et El Salvador Destructor discutent).
  - `Desert.tscn` : niveau 2, la traversée du désert jusqu'au village.
  - `Test.tscn` : un niveau pour essayer des choses.
- **Prefabs/** : les morceaux qu'on pose dans les niveaux (Gilbert, un bandit, une bouteille, un wagon...).
- **Scripts/** : le code. Chaque prefab a son script, avec le même nom.
- **Assets/Sons/** : tous les sons et les musiques. Pour en ajouter ou en changer un, dépose un fichier avec le bon nom : la liste complète est dans `Assets/Sons/LISEZ-MOI.md`.

## Les scripts, du plus simple au plus long

| Script | Ce qu'il fait |
|---|---|
| `partie.gd` | Garde les bouteilles de Gilbert d'un niveau à l'autre. |
| `sons.gd` | Joue tous les bruitages et la musique de chaque niveau. |
| `kill_zone.gd` | Le vide sous le niveau : ce qui tombe dedans est puni. |
| `bouteille.gd` | Une bouteille de whisky à ramasser. |
| `tonneau.gd` | Un tonneau de whisky : le gros bonus. |
| `bonus_geant.gd` | La boîte XXL : Gilbert devient géant. |
| `onomatopee.gd` | Les « PAN ! » et « PAF ! » qui montent et s'effacent. |
| `cactus.gd` | Un cactus du désert : il pique l'aura de Gilbert. |
| `hud.gd` | Le texte en haut de l'écran (aura, whisky et balles dans le barillet). |
| `menu_pause.gd` | Le menu pause (touche Échap). |
| `fin_du_niveau.gd` | Le panneau de fin : on passe au niveau suivant. |
| `personnage.gd` | Dessine un personnage de cinématique (couleurs, chapeau, accessoire). |
| `cinematique.gd` | Une cinématique : les personnages parlent chacun leur tour. |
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
- Le poney appelle `monter_sur_poney(poney)` sur Gilbert. Ensuite Gilbert lui parle avec `partir_tout_seul(...)`, `etre_abandonne()`, `changer_de_place()` et `bruler_les_ennemis(...)`.
- N'importe quel script fait du bruit avec `Sons.jouer("nom")`, et change la musique avec `Sons.changer_musique("nom")`.
- Gilbert appelle `recevoir_glissade(...)` et `recevoir_coup_de_pied(...)` sur les ennemis, et `$Camera2D.secouer(force, attenuation)` pour faire trembler l'écran.

## L'aura (la vie de Gilbert)

La vie de Gilbert, c'est son **aura** : sa confiance en lui. Il en a **100** au maximum (`VIE_MAX` dans `player.gd`).

| Ce qui arrive | Aura | Où le changer |
|---|---|---|
| Toucher un bandit | −20 | `DEGATS_CONTACT` dans `bandit.gd` |
| Toucher un cactus | −10 | `DEGATS` dans `cactus.gd` |
| Tomber dans le vide | −20 | `DEGATS_CHUTE` dans `player.gd` |
| Boire une bouteille de whisky | +40 | `SOIN_WHISKY` dans `player.gd` |

## El Salvador Destructor (le poney)

Quand Gilbert touche son poney, il monte dessus et va deux fois plus vite. Ensuite :

| Touche | Ce qui se passe |
|---|---|
| **V** (roulade) ou **Ctrl** (glissade) | Catastrophe : Gilbert tombe en arrière. Le poney continue tout seul, passe de l'autre côté, puis l'attend. Il suffit de le retoucher pour remonter. |
| **X** | Gilbert descend et abandonne son poney sur place (il peut revenir le chercher). |
| **R** | Le « swap » : Gilbert porte le poney sur sa tête. Il court à vitesse normale, et le **tir de devant** (clic gauche) fait cracher du feu au poney : ça brûle les ennemis devant, avec autant de dégâts par seconde que le revolver. Le tir de derrière reste le revolver. R encore une fois pour remonter dessus. |

Les réglages sont en haut de `poney.gd` (vitesse et durée de la course tout seul) et de `player.gd` (partie « Le poney El Salvador Destructor »).

## Le bonus du tonneau de whisky

Un tonneau est posé dans chaque niveau (`Prefabs/Tonneau.tscn` : glisse-le dans un niveau pour en ajouter un).
Quand Gilbert le ramasse, la musique `musique_bonus` se lance et, **tant qu'elle joue** :

- il court aussi vite que sur son poney ;
- ses balles sont énormes, beaucoup plus rapides, et tuent un bandit en un coup ;
- il est invincible (sauf s'il tombe dans le vide) et il devient tout doré.

Tous les réglages sont en haut de `player.gd`, partie « Bonus du tonneau de whisky ».

## Le bonus géant (la boîte XXL)

Une boîte XXL est posée dans chaque niveau (`Prefabs/BonusGeant.tscn`), loin après le tonneau pour que les deux bonus ne se chevauchent jamais.
Quand Gilbert la ramasse, la musique `musique_geant` se lance et, **tant qu'elle joue** :

- Gilbert est 3 fois plus grand, et la caméra recule pour qu'on le voie en entier ;
- il écrase tous les bandits qu'il touche ;
- il casse les murs sous lesquels il fallait glisser ;
- il est invincible (sauf s'il tombe dans le vide).

Un mur devient cassable quand on le met dans le groupe **MurCassable** (onglet **Nœud > Groupes** dans Godot).
Tous les réglages sont en haut de `player.gd`, partie « Bonus géant ».

## Écrire ou changer une cinématique

1. Ouvre `CinematiqueTrainDesert.tscn` et clique sur le nœud tout en haut.
2. Dans l'**Inspecteur**, la liste **Dialogues** contient les répliques, dans l'ordre.
3. Chaque réplique s'écrit `Nom : ce qu'il dit`. Le nom doit être exactement celui d'un nœud rangé dans **Personnages** (par exemple `Jack Daniel`) : c'est lui qui sautillera pendant qu'il parle.
4. **Niveau Suivant** dit quel niveau commence après la cinématique.

Pour faire une nouvelle cinématique, duplique la scène (clic droit > Dupliquer), change les personnages, les répliques et le niveau suivant.

## L'enchaînement des niveaux

Train → cinématique → Désert → (le village, niveau 3, pas encore fait : pour l'instant le Désert recommence).
C'est le réglage **Niveau Suivant** du panneau de fin (`FinDuNiveau`) de chaque niveau qui choisit la suite.

## Les sons (tout est un meme !)

Tous les sons passent par `Scripts/sons.gd`, un « autoload » comme `partie.gd` (il existe tout le temps, dans tous les niveaux).

- Un script fait du bruit avec une seule ligne : `Sons.jouer("saut")`. Godot cherche alors `Assets/Sons/saut.wav`, `.ogg` ou `.mp3`.
- Si le fichier n'existe pas, rien ne plante : on n'entend rien, et la console écrit le nom du fichier qui manque.
- `Sons.jouer("tir_derriere", "tir")` : le deuxième nom est un son de secours, joué si le premier n'existe pas.
- La musique de chaque niveau se règle dans `MUSIQUE_DE_CHAQUE_SCENE`, en haut de `sons.gd`.
- La liste de tous les noms de fichiers, avec une idée de meme pour chacun, est dans `Assets/Sons/LISEZ-MOI.md`.
