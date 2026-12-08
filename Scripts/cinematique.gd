extends Node2D
## Une cinématique : les personnages parlent chacun leur tour,
## puis on passe au niveau suivant.
##
## Comment ça marche :
##   - Les répliques sont dans la liste "dialogues", dans l'Inspecteur
##     (clique sur le nœud tout en haut de la scène pour la voir).
##   - Chaque réplique s'écrit "Nom : ce qu'il dit", par exemple "Gilbert : Salut !".
##   - Le "Nom" doit être EXACTEMENT le nom d'un nœud rangé dans "Personnages" :
##     celui qui parle sautille, les autres deviennent un peu plus sombres.
##     (Si aucun personnage ne porte ce nom, par exemple "Narrateur", personne ne sautille.)
##
## Les touches :
##   - Espace, Entrée ou clic gauche : réplique suivante
##   - Échap : passer toute la cinématique


# =========================================================================
# 1. LES RÉGLAGES
# =========================================================================

# @export = réglable dans l'Inspecteur
@export_file("*.tscn") var niveau_suivant = ""   # le niveau qui commence après la cinématique
@export var bruit_du_debut = "BADABOUM !"         # le gros mot de BD au début (laisse vide pour ne rien afficher)
@export var dialogues: Array[String] = []         # les répliques, dans l'ordre

const DUREE_BRUIT = 1.5             # secondes pendant lesquelles le "BADABOUM !" reste à l'écran
const FORCE_TREMBLEMENT = 14.0      # de combien de pixels l'écran tremble pendant le bruit
const LETTRES_PAR_SECONDE = 45.0    # le texte s'écrit petit à petit, comme une machine à écrire
const HAUTEUR_SAUTILLEMENT = 10.0   # de combien de pixels saute le personnage qui parle
const VITESSE_SAUTILLEMENT = 14.0   # plus c'est grand, plus il sautille vite
const COULEUR_QUI_ECOUTE = Color(0.6, 0.6, 0.6)   # ceux qui ne parlent pas sont plus sombres


# =========================================================================
# 2. LES VARIABLES QUI CHANGENT PENDANT LA CINÉMATIQUE
# =========================================================================

var numero_replique = 0             # la réplique affichée en ce moment (0 = la première)
var nom_de_celui_qui_parle = ""
var lettres_affichees = 0.0         # combien de lettres de la réplique sont déjà écrites
var temps_bruit = 0.0               # depuis combien de secondes le "BADABOUM !" est affiché
var temps = 0.0                     # le temps total, pour faire sautiller le personnage
var hauteur_de_depart = {}          # la position y de chaque personnage au début (pour qu'il y revienne)


# =========================================================================
# 3. AU DÉBUT ET À CHAQUE IMAGE
# =========================================================================

func _ready():
	# On note où chaque personnage se tient, pour qu'il retombe toujours au même endroit
	for personnage in $Personnages.get_children():
		hauteur_de_depart[personnage.name] = personnage.position.y

	# Pas de bruit au début ? On saute directement aux dialogues.
	if bruit_du_debut == "":
		temps_bruit = DUREE_BRUIT
	else:
		Sons.jouer("cinematique_bruit")   # le son du "BADABOUM !"
	$Interface/Bruit.text = bruit_du_debut

	# Pas de répliques du tout ? Rien à raconter : on file au niveau suivant.
	if dialogues.size() == 0:
		aller_au_niveau_suivant.call_deferred()   # call_deferred = juste après, quand la scène est prête
		return

	afficher_replique(0)


func _process(delta):
	temps += delta

	# Échap : on passe toute la cinématique
	if Input.is_action_just_pressed("pause"):
		aller_au_niveau_suivant()
		return

	# D'abord le "BADABOUM !" : l'écran tremble et on attend
	if temps_bruit < DUREE_BRUIT:
		temps_bruit += delta
		montrer_le_bruit()
		if temps_bruit >= DUREE_BRUIT and dialogues.size() > 0:
			jouer_la_voix()   # le bruit est fini : la première réplique peut parler
		return

	# Ensuite les dialogues
	if dialogues.size() == 0:
		return
	$Interface/Bruit.visible = false
	$Interface/Boite.visible = true
	$Camera2D.offset = Vector2.ZERO
	ecrire_petit_a_petit(delta)
	faire_sautiller_celui_qui_parle()

	# Le joueur appuie pour continuer
	if Input.is_action_just_pressed("ui_accept") or Input.is_action_just_pressed("shoot_forward"):
		appuyer_pour_continuer()


# =========================================================================
# 4. LE BRUIT DU DÉBUT
# =========================================================================

func montrer_le_bruit():
	$Interface/Bruit.visible = true
	$Interface/Boite.visible = false   # pas de dialogue pendant le bruit

	# L'écran tremble de moins en moins fort (1 au début, 0 à la fin)
	var force = FORCE_TREMBLEMENT * (1.0 - temps_bruit / DUREE_BRUIT)
	$Camera2D.offset = Vector2(randf_range(-force, force), randf_range(-force, force))

	# Le mot grossit un peu, façon bande dessinée
	var grossissement = 1.0 + temps_bruit * 0.3
	$Interface/Bruit.scale = Vector2(grossissement, grossissement)


# =========================================================================
# 5. LES DIALOGUES
# =========================================================================

# Affiche la réplique numéro "numero" dans la boîte de dialogue
func afficher_replique(numero):
	numero_replique = numero
	lettres_affichees = 0.0

	# On coupe "Nom : texte" en deux morceaux, au premier " : "
	var replique = dialogues[numero]
	var morceaux = replique.split(" : ", true, 1)
	if morceaux.size() == 2:
		nom_de_celui_qui_parle = morceaux[0]
		$Interface/Boite/Texte.text = morceaux[1]
	else:
		nom_de_celui_qui_parle = ""          # pas de nom : c'est juste un texte
		$Interface/Boite/Texte.text = replique

	$Interface/Boite/Nom.text = nom_de_celui_qui_parle
	$Interface/Boite/Texte.visible_characters = 0   # au début, aucune lettre n'est visible

	# La voix de celui qui parle (par exemple "voix_gilbert"), sinon un son de réplique commun
	# (Pendant le "BADABOUM !", la première réplique attend : sa voix sera jouée juste après.)
	if temps_bruit >= DUREE_BRUIT:
		jouer_la_voix()


# Joue le son de la voix du personnage qui parle
func jouer_la_voix():
	if nom_de_celui_qui_parle == "":
		Sons.jouer("voix_narrateur", "replique")
	else:
		Sons.jouer(Sons.nom_de_la_voix(nom_de_celui_qui_parle), "replique")


# Les lettres apparaissent une par une
func ecrire_petit_a_petit(delta):
	lettres_affichees += LETTRES_PAR_SECONDE * delta
	$Interface/Boite/Texte.visible_characters = int(lettres_affichees)


# Vrai quand toute la réplique est écrite
func replique_finie():
	return lettres_affichees >= $Interface/Boite/Texte.text.length()


func appuyer_pour_continuer():
	if not replique_finie():
		# Le texte s'écrit encore : on l'affiche en entier d'un coup
		lettres_affichees = $Interface/Boite/Texte.text.length()
	elif numero_replique + 1 < dialogues.size():
		afficher_replique(numero_replique + 1)   # réplique suivante
	else:
		aller_au_niveau_suivant()                # c'était la dernière


# Celui qui parle sautille, les autres restent immobiles et un peu sombres
func faire_sautiller_celui_qui_parle():
	for personnage in $Personnages.get_children():
		var hauteur_normale = hauteur_de_depart[personnage.name]

		if personnage.name == nom_de_celui_qui_parle:
			# abs(sin(...)) fait un rebond qui va de 0 à 1, encore et encore
			var rebond = abs(sin(temps * VITESSE_SAUTILLEMENT))
			personnage.position.y = hauteur_normale - rebond * HAUTEUR_SAUTILLEMENT
			personnage.modulate = Color.WHITE
		elif nom_de_celui_qui_parle == "":
			# Personne ne parle (un texte de narrateur) : tout le monde est normal
			personnage.position.y = hauteur_normale
			personnage.modulate = Color.WHITE
		else:
			personnage.position.y = hauteur_normale
			personnage.modulate = COULEUR_QUI_ECOUTE


# =========================================================================
# 6. LA FIN
# =========================================================================

func aller_au_niveau_suivant():
	if niveau_suivant == "":
		get_tree().reload_current_scene()   # pas de niveau suivant choisi : on revoit la cinématique
	else:
		get_tree().change_scene_to_file(niveau_suivant)
