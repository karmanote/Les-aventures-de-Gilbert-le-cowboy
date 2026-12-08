extends Node
## Le gestionnaire de TOUS les sons du jeu : les bruitages et les musiques.
##
## C'est un "autoload" (comme Partie) : Godot le charge tout seul au lancement
## et il ne disparaît jamais, même quand on change de niveau.
## Du coup, n'importe quel script peut faire du bruit avec une seule ligne :
##
##     Sons.jouer("tir")
##
## Comment ça marche :
##   - Le son "tir" est le fichier Assets/Sons/tir.wav (ou tir.ogg, ou tir.mp3).
##   - Pour changer un son : dépose ton fichier dans Assets/Sons avec le bon nom. C'est tout !
##   - Si le fichier n'existe pas, le jeu NE PLANTE PAS : il ne joue rien,
##     et il écrit une fois dans la console (en bas de Godot) le nom du fichier qui manque.
##
## La liste de tous les noms de fichiers est dans Assets/Sons/LISEZ-MOI.md


# =========================================================================
# 1. LES RÉGLAGES
# =========================================================================

const DOSSIER = "res://Assets/Sons/"

# Les formats qu'on accepte, dans l'ordre où on les cherche
const FORMATS = ["wav", "ogg", "mp3"]

# Le volume, en décibels : 0 = normal, -6 = deux fois moins fort, +6 = deux fois plus fort
const VOLUME_BRUITAGES = 0.0
const VOLUME_MUSIQUE = 0.0    # la musique à fond (mets un nombre négatif pour la baisser)

# Le volume d'un son en particulier, en plus du volume des bruitages.
# Un son qui n'est pas dans la liste = volume normal (0).
const VOLUME_DE_CHAQUE_SON = {
	"tir": -10.0,           # le revolver était trop fort
	"tir_derriere": -10.0,
}

# La musique de mort (en secondes)
const DEBUT_MUSIQUE_MORT = 0.5     # on saute le tout début du fichier : elle démarre à 0,5 s
const DUREE_MINIMUM_MORT = 8.0     # elle s'entend au moins 8 s en tout, fondu compris
const DUREE_FONDU_MORT = 3.0       # le fondu (la baisse du volume) dure 3 s, à la fin

# La musique de chaque scène. À gauche : le nom du fichier de la scène (sans ".tscn").
# À droite : le nom du fichier de musique à jouer (dans Assets/Sons).
# Une scène qui n'est pas dans la liste = pas de musique.
# Pour un nouveau niveau, ajoute simplement une ligne ici !
const MUSIQUE_DE_CHAQUE_SCENE = {
	"Train": "musique_train",
	"CinematiqueTrainDesert": "musique_cinematique",
	"Desert": "musique_desert",
	"Test": "musique_train",
}


# =========================================================================
# 2. LES VARIABLES QUI CHANGENT PENDANT LE JEU
# =========================================================================

var lecteur_musique = AudioStreamPlayer.new()   # un seul lecteur pour la musique (une musique à la fois)
var lecteur_mort = AudioStreamPlayer.new()      # un lecteur à part pour la musique de mort (elle continue après le niveau)
var fondu_mort = null            # le fondu en cours de la musique de mort (null = aucun)
var moment_de_la_mort = 0        # l'heure (en millisecondes) où la musique de mort a commencé
var musique_en_cours = ""        # le nom de la musique qu'on entend en ce moment ("" = aucune)
var musique_avant_pause = ""     # la musique qu'on entendait avant la pause, pour y revenir après
var derniere_scene = null        # pour remarquer quand on change de scène
var sons_deja_signales = {}      # les fichiers manquants déjà écrits dans la console (pour ne pas le répéter 100 fois)


# =========================================================================
# 3. AU DÉBUT ET À CHAQUE IMAGE
# =========================================================================

func _ready():
	# Les sons continuent même quand le jeu est en pause (pour la musique et le menu pause)
	process_mode = Node.PROCESS_MODE_ALWAYS
	lecteur_musique.volume_db = VOLUME_MUSIQUE
	add_child(lecteur_musique)
	add_child(lecteur_mort)


# À chaque image, on regarde si on a changé de scène.
# Si oui, on lance la musique de la nouvelle scène.
func _process(_delta):
	var scene = get_tree().current_scene
	if scene != derniere_scene and scene != null:
		derniere_scene = scene
		var nom_de_la_scene = scene.scene_file_path.get_file().get_basename()   # "res://Scenes/Train.tscn" -> "Train"
		changer_musique(MUSIQUE_DE_CHAQUE_SCENE.get(nom_de_la_scene, ""))   # "" = pas de musique pour cette scène
		baisser_la_musique_de_mort()   # si Gilbert vient de mourir, sa musique s'efface doucement


# =========================================================================
# 4. LES BRUITAGES
# =========================================================================

# Joue un bruitage une fois.
# "nom" = le nom du fichier sans l'extension, par exemple "tir".
# "nom_de_secours" (pas obligatoire) = le son à jouer si le premier n'existe pas.
#   Exemple : Sons.jouer("tir_derriere", "tir") joue tir_derriere s'il existe, sinon tir.
func jouer(nom, nom_de_secours = ""):
	var son = trouver_son(nom)
	if son == null and nom_de_secours != "":
		nom = nom_de_secours   # on joue le son de secours : c'est son volume à lui qui compte
		son = trouver_son(nom)
	if son == null:
		return   # aucun fichier : on ne joue rien, et surtout on ne plante pas

	# On crée un petit lecteur à chaque fois, pour que plusieurs sons
	# puissent se jouer en même temps. Il se supprime tout seul quand le son est fini.
	var lecteur = AudioStreamPlayer.new()
	lecteur.stream = son
	lecteur.volume_db = VOLUME_BRUITAGES + VOLUME_DE_CHAQUE_SON.get(nom, 0.0)
	add_child(lecteur)
	lecteur.play()
	lecteur.finished.connect(lecteur.queue_free)


# Cherche le fichier du son dans Assets/Sons. Renvoie null s'il n'existe pas.
func trouver_son(nom):
	for format in FORMATS:
		var chemin = DOSSIER + nom + "." + format
		if ResourceLoader.exists(chemin):
			return load(chemin)

	# Pas trouvé : on le dit dans la console, mais une seule fois par son
	if not sons_deja_signales.has(nom):
		sons_deja_signales[nom] = true
		print("Son manquant : dépose un fichier '" + nom + ".wav' (ou .ogg, .mp3) dans Assets/Sons pour l'entendre")
	return null


# =========================================================================
# 5. LA MUSIQUE
# =========================================================================

# Lance une musique qui tourne en boucle. changer_musique("") = silence.
# Si c'est déjà cette musique qui joue, on ne la recommence pas
# (comme ça, la musique continue quand Gilbert meurt et que le niveau recommence).
func changer_musique(nom):
	if nom == musique_en_cours:
		return
	musique_en_cours = nom
	lecteur_musique.stop()
	if nom == "":
		return

	var musique = trouver_son(nom)
	if musique == null:
		return
	mettre_en_boucle(musique)
	lecteur_musique.stream = musique
	lecteur_musique.play()


# Dit au fichier de recommencer au début quand il est fini.
# (Les .ogg et .mp3 ont un réglage "loop", les .wav un réglage "loop_mode")
func mettre_en_boucle(musique):
	if musique is AudioStreamWAV:
		musique.loop_mode = AudioStreamWAV.LOOP_FORWARD
		musique.loop_end = int(musique.get_length() * musique.mix_rate)   # boucle sur tout le fichier
	elif "loop" in musique:
		musique.loop = true


# Pendant la pause, on met la musique de pause (si le fichier existe).
# Quand on reprend, on revient à la musique d'avant (celle du niveau, ou celle du poney).
func musique_de_pause(en_pause):
	if trouver_son("musique_pause") == null:
		return   # pas de musique de pause : la musique du niveau continue, tout simplement
	if en_pause:
		musique_avant_pause = musique_en_cours
		changer_musique("musique_pause")
	else:
		changer_musique(musique_avant_pause)


# =========================================================================
# 6. LA MUSIQUE DE MORT
# =========================================================================

# Gilbert meurt : on coupe la musique du niveau et on lance musique_mort depuis le début.
# Elle continue pendant que le niveau recommence, puis baisse doucement (voir plus bas).
func jouer_musique_de_mort():
	changer_musique("")   # silence pour la musique du niveau (elle repartira du début ensuite)
	if fondu_mort != null:
		fondu_mort.kill()   # s'il remeurt pendant le fondu d'avant, on arrête ce fondu
	var musique = trouver_son("musique_mort")
	if musique == null:
		return
	lecteur_mort.stream = musique
	lecteur_mort.volume_db = VOLUME_MUSIQUE
	lecteur_mort.play(DEBUT_MUSIQUE_MORT)   # play(0.5) = on commence à 0,5 s dans le fichier
	moment_de_la_mort = Time.get_ticks_msec()   # le chrono interne de Godot, en millisecondes


# Appelée quand une nouvelle scène commence (donc quand Gilbert réapparaît).
# Un "Tween" fait changer une valeur petit à petit : ici, le volume descend jusqu'au silence.
func baisser_la_musique_de_mort():
	if not lecteur_mort.playing:
		return   # pas de musique de mort en ce moment : rien à faire
	# Combien de temps la musique a déjà joué (on divise par 1000 pour passer en secondes)
	var deja_joue = (Time.get_ticks_msec() - moment_de_la_mort) / 1000.0
	# On la laisse à fond le temps qu'il faut pour arriver à 8 s en tout (fondu compris)...
	# (max(0, ...) = jamais un temps négatif, si elle a déjà joué assez longtemps)
	var attente_avant_fondu = max(0.0, DUREE_MINIMUM_MORT - DUREE_FONDU_MORT - deja_joue)

	fondu_mort = create_tween()
	fondu_mort.tween_interval(attente_avant_fondu)   # ...on attend...
	fondu_mort.tween_property(lecteur_mort, "volume_db", -60.0, DUREE_FONDU_MORT)   # ...puis le volume baisse jusqu'au silence (-60 dB)
	fondu_mort.tween_callback(lecteur_mort.stop)   # à la fin du fondu, on l'arrête pour de bon


# =========================================================================
# 7. LES VOIX DES PERSONNAGES (dans les cinématiques)
# =========================================================================

# Transforme le nom d'un personnage en nom de fichier :
# "Jack Daniel" -> "voix_jack_daniel", "El Salvador Destructor" -> "voix_el_salvador_destructor"
func nom_de_la_voix(personnage):
	return "voix_" + personnage.to_lower().replace(" ", "_")
