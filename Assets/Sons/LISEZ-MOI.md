# Les sons de Gilbert : déposer un fichier = il joue

Chaque bruit du jeu a un **nom**. Pour l'entendre, dépose dans ce dossier (`Assets/Sons`) un fichier
qui porte **exactement ce nom**, en `.wav`, `.ogg` ou `.mp3`. Par exemple : `chute.mp3`.

- Un fichier qui manque ne fait **pas planter** le jeu : on n'entend juste rien.
  La console de Godot (en bas) écrit le nom du fichier qui manque, une seule fois.
- Les noms s'écrivent **en minuscules, sans accent, avec des `_` à la place des espaces**.
- Si tu remplaces un son par un autre format (par exemple `tir.wav` par `tir.mp3`),
  **supprime l'ancien** : s'il y a les deux, c'est le `.wav` qui gagne.
- Après avoir déposé un fichier, reviens dans Godot : il le prépare tout seul en quelques secondes.
- Tout le code des sons est dans `Scripts/sons.gd`.

La colonne « Idée de meme » n'est qu'une proposition : mets ce qui te fait rire !
(Les memes appartiennent à leurs auteurs : c'est parfait pour jouer entre potes, mais si un jour
le jeu est vendu ou publié, il faudra des sons libres de droits.)

## Gilbert

| Fichier | Quand ça joue | Idée de meme |
|---|---|---|
| `tir` | Gilbert tire devant | ✅ déjà là (ton revolver) |
| `tir_derriere` | Il tire derrière lui à l'aveuglette (sinon : `tir`) | Erreur de Windows XP |
| `rechargement` | Il recharge son barillet (tout seul quand il est vide, ou avec la touche T) | Le « clic clic » d'un revolver de western |
| `saut` | Il saute | « Yippee » (la petite créature) |
| `saut_avec_elan` | Il saute juste après un dash (sinon : `saut`) | « I believe I can fly » |
| `atterrissage` | Il retombe par terre | Vine boom |
| `dash` | Il fait un dash | « Gotta go fast » |
| `glissade` | Il glisse | Le début de *Tokyo Drift* |
| `roulade` | Il fait une roulade | « Do a barrel roll! » |
| `coup_de_pied` | Son coup de pied touche un bandit | ✅ déjà là — ou « This is Sparta! » |
| `coup_de_pied_rate` | Son coup de pied ne touche personne | « Bruh » |
| `boire` | Il boit du whisky | ✅ déjà là (glouglou + rot) |
| `aura_remontee` | Il a fini de boire : +40 d'aura | Le bruitage « rizz » |
| `bouteille` | Il ramasse une bouteille | ✅ déjà là (ding) — ou la pièce de Mario |
| `aie` | Un bandit le touche | ✅ déjà là (boing) — ou « Oof » de Roblox |
| `aie_cactus` | Un cactus le pique (sinon : `aie`) | La chèvre qui hurle |
| `chute` | Il tombe dans le vide | Le cri de Dingo (*Goofy holler*) |
| `poney` | Il monte sur El Salvador Destructor | « Yeehaw! » |
| `chute_du_poney` | Il tombe en arrière en faisant une roulade ou une glissade à cheval (sinon : `aie`) | Le « Bonk » |
| `swap_poney` | Il met le poney sur sa tête, ou remonte dessus (sinon : `poney`) | « It's free real estate » |
| `feu_poney` | Le poney sur la tête crache du feu : le son tourne tant qu'on reste appuyé, se coupe net quand on lâche et repart du début au prochain jet | ✅ déjà là (lance-flammes, de 12 s à 16 s du fichier d'origine) |
| `geant` | Il ramasse la boîte XXL (il devient géant) | « AND HIS NAME IS... » |
| `ecrase` | Gilbert géant écrase un bandit | Le « bonk » |
| `mur_casse` | Gilbert géant casse un mur sous lequel il fallait glisser | Le verre qui se brise |
| `tonneau` | Il ramasse un tonneau de whisky (le bonus commence) | « Skrrrah, pap pap » |

## Les ennemis et les balles

| Fichier | Quand ça joue | Idée de meme |
|---|---|---|
| `bandit_touche` | Une balle touche un bandit | Hitmarker (MLG) |
| `bandit_mort` | Un bandit est vaincu | « Emotional damage » |
| `bandit_chute` | Un bandit tombe dans le vide (sinon : `bandit_mort`) | Le cri Wilhelm |
| `balle_mur` | Une balle touche un mur ou le sol | La barre de métal qui tombe (*metal pipe*) |

## Les cinématiques

| Fichier | Quand ça joue | Idée de meme |
|---|---|---|
| `cinematique_bruit` | Le gros « BADABOUM ! » du début | L'explosion qui sature |
| `voix_gilbert` | Chaque réplique de Gilbert | 2 secondes de « Can You Feel My Heart » (Gigachad) |
| `voix_ferdinand` | Chaque réplique de Ferdinand | « Bruh » |
| `voix_jacqueline` | Chaque réplique de Jacqueline | « Oh no, no, no, no, no » |
| `voix_jack_daniel` | Chaque réplique de Jack Daniel | Le « Hmm » du villageois de Minecraft |
| `voix_el_salvador_destructor` | Chaque réplique du poney | Le cheval qui hurle |
| `voix_narrateur` | Un texte sans nom de personnage | « Quelques instants plus tard... » (Bob l'éponge) |
| `replique` | Une réplique d'un personnage qui n'a pas sa voix | « Huh? » (le chat) |

Un nouveau personnage dans une cinématique ? Sa voix s'appelle `voix_` + son nom :
« Billy le Kid » → `voix_billy_le_kid`.

## Les niveaux et le menu

| Fichier | Quand ça joue | Idée de meme |
|---|---|---|
| `fin_du_niveau` | Gilbert arrive au panneau de fin (la musique se coupe) | « Mission passed, respect+ » (GTA San Andreas) |
| `pause` | On met le jeu en pause | « Wait a minute, who are you? » |
| `reprendre` | On reprend le jeu | « Let's go! » |

## Les musiques (elles tournent en boucle)

| Fichier | Quand ça joue | Idée de meme |
|---|---|---|
| `musique_train` | Niveau 1, le train (uniquement) | ✅ déjà là (*La Chevauchée des Walkyries*, à partir de 23 s) |
| `musique_cinematique` | La cinématique après le train | *Yakety Sax* (Benny Hill) |
| `musique_desert` | Niveau 2, le désert | Le sifflement du *Bon, la Brute et le Truand* |
| `musique_poney` | Dès que Gilbert monte sur son poney | *Old Town Road* |
| `musique_mort` | Gilbert meurt : coupe la musique du niveau et joue le fichier de 2,5 s à 5 s (`DEBUT_MUSIQUE_MORT` et `FIN_MUSIQUE_MORT` en haut de `sons.gd`) | Le son de Windows XP (à déposer) |
| `musique_geant` | Le bonus géant : **le bonus dure exactement le temps de ce fichier** | ✅ déjà là (thème de John Cena, 12 s à partir de 9,8 s, avec 2 s de fondu à la fin) |
| `musique_bonus` | Le bonus du tonneau de whisky : **le bonus dure exactement le temps de ce fichier** | ✅ déjà là (*Man's Not Hot*, 15 s à partir de 1:40, le son baisse doucement sur les 4 dernières secondes) |
| `musique_pause` | Pendant la pause (sinon la musique du niveau continue) | Musique d'ascenseur / Wii Shop |

Quand Gilbert meurt, la musique du niveau s'arrête pour laisser place à `musique_mort`, puis repart du début quand il réapparaît.
Pour donner une musique à un nouveau niveau, ajoute une ligne dans `MUSIQUE_DE_CHAQUE_SCENE`,
en haut de `Scripts/sons.gd`.

## Petits conseils

- Pour la musique, prends du `.mp3` ou du `.ogg` : c'est beaucoup plus léger que le `.wav`.
- Un meme beaucoup trop fort ou pas assez ? Ajoute-le dans `VOLUME_DE_CHAQUE_SON`, en haut de
  `Scripts/sons.gd` (par exemple `"tir": -10.0` : -6 = deux fois moins fort, +6 = deux fois plus fort).
  `VOLUME_BRUITAGES` et `VOLUME_MUSIQUE` règlent tous les bruitages et toute la musique d'un coup.
- Gilbert reste immobile **1,6 seconde** quand il boit (`DUREE_BOIRE` dans `Scripts/player.gd`).
  Si ton nouveau son `boire` est plus long ou plus court, change ce nombre aussi.
