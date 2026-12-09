extends Node2D
## El Salvador Destructor : le poney de Gilbert.
##
## Le poney est toujours dans UN "état" à la fois :
##   "attend"         : il attend tout seul. Si Gilbert le touche, il monte dessus.
##   "monte"          : Gilbert est assis dessus, le poney reste collé sous lui.
##   "sur_la_tete"    : Gilbert porte le poney sur sa tête (le "swap").
##                      Quand Gilbert tire devant, le poney crache du feu !
##   "court_tout_seul": Gilbert est tombé (roulade ou glissade à cheval) :
##                      le poney continue tout seul un moment, puis il l'attend.

# --- Réglages : change les nombres pour tester ! ---
const VITESSE_COURSE_SEULE = 900.0   # la même vitesse que Gilbert à cheval
const DUREE_COURSE_SEULE = 0.6       # 0,6 s à 900 = environ 540 pixels : assez pour passer l'obstacle
const HAUTEUR_SUR_LA_TETE = -86      # le poney posé au-dessus du chapeau de Gilbert
const POUSSEE_FEU = Vector2(80, -40) # le feu pousse un tout petit peu les ennemis
const DEBUT_SON_FEU = 1.4            # on saute le début du fichier (1,4 s) pour que le bruit colle au clic

# --- Variables qui changent pendant le jeu ---
var etat = "attend"
var gilbert = null          # Gilbert, quand il est dessus ou qu'il le porte (null = personne)
var direction_course = 1    # 1 = il court vers la droite, -1 = vers la gauche
var temps_course = 0.0      # depuis combien de temps il court tout seul

# Le son du lance-flammes. Il a son propre lecteur, parce qu'il doit pouvoir
# s'arrêter net dès qu'on lâche le tir (un son joué avec Sons.jouer, lui, va toujours jusqu'au bout).
var son_du_feu = AudioStreamPlayer.new()


# Appelée une fois, quand le poney apparaît dans le niveau
func _ready():
	son_du_feu.stream = Sons.trouver_son("feu_poney")   # Assets/Sons/feu_poney.mp3 (null s'il n'existe pas)
	if son_du_feu.stream != null:
		Sons.mettre_en_boucle(son_du_feu.stream)   # si on reste appuyé longtemps, le son recommence...
		if "loop_offset" in son_du_feu.stream:
			son_du_feu.stream.loop_offset = DEBUT_SON_FEU   # ...à 1,4 s, et pas au tout début du fichier
	son_du_feu.volume_db = Sons.VOLUME_BRUITAGES
	add_child(son_du_feu)


# Appelée à chaque image
func _process(delta):
	match etat:
		"monte":
			# Le poney reste collé sous Gilbert
			global_position = gilbert.global_position
		"sur_la_tete":
			# Le poney reste posé sur la tête de Gilbert
			global_position = gilbert.global_position + Vector2(0, HAUTEUR_SUR_LA_TETE)
		"court_tout_seul":
			courir_tout_seul(delta)


# Le poney avance tout seul, puis s'arrête pour attendre Gilbert
func courir_tout_seul(delta):
	position.x += direction_course * VITESSE_COURSE_SEULE * delta
	temps_course += delta
	if temps_course >= DUREE_COURSE_SEULE:
		etat = "attend"
		$Nom.visible = true   # on remontre son nom : « Je suis là, Gilbert ! »


# Branché dans l'éditeur sur le signal "body_entered" de la ZoneMonture.
# On ne peut monter dessus que s'il attend (pas pendant qu'il court tout seul).
func _on_zone_monture_body_entered(body):
	if etat == "attend" and body.has_method("monter_sur_poney"):
		gilbert = body
		etat = "monte"
		$Nom.visible = false   # on cache son nom au-dessus de lui
		gilbert.monter_sur_poney(self)   # "self" = ce poney-ci : Gilbert le retient


# Appelée par Gilbert quand il tombe en arrière (roulade ou glissade à cheval) :
# le poney ne s'arrête pas et continue dans la même direction.
func partir_tout_seul(direction):
	descendre_au_sol()
	etat = "court_tout_seul"
	direction_course = direction
	temps_course = 0.0


# Appelée par Gilbert quand il descend pour l'abandonner : le poney reste là
func etre_abandonne():
	descendre_au_sol()
	etat = "attend"
	$Nom.visible = true


# Appelée par Gilbert pour le "swap" : sur le dos du poney <-> poney sur la tête
func changer_de_place():
	if etat == "monte":
		etat = "sur_la_tete"
	elif etat == "sur_la_tete":
		etat = "monte"
		cracher_du_feu(false)   # de retour sous Gilbert : il arrête de cracher du feu


# Si le poney était sur la tête de Gilbert, on le repose par terre, à ses pieds
func descendre_au_sol():
	global_position = gilbert.global_position
	cracher_du_feu(false)
	gilbert = null


# Montre (ou cache) la flamme devant la bouche du poney
# (Gilbert l'appelle à chaque image : allume = vrai tant qu'on reste appuyé sur le tir)
func cracher_du_feu(allume):
	$Feu.visible = allume
	if allume:
		# La flamme grossit et rétrécit au hasard : ça fait un feu qui bouge
		$Feu.scale = Vector2(randf_range(0.8, 1.2), randf_range(0.8, 1.2))

	# Le son : il démarre dès que le feu s'allume, et il se coupe net dès que le feu s'éteint.
	# play(1.4) = on le joue à partir de 1,4 s dans le fichier : le début du fichier est
	# trop calme, et sans ça le vrai bruit du lance-flammes arrivait après le clic.
	if allume and not son_du_feu.playing and son_du_feu.stream != null:
		son_du_feu.play(DEBUT_SON_FEU)
	elif not allume and son_du_feu.playing:
		son_du_feu.stop()


# Le feu brûle tous les ennemis qui sont dans la zone devant le poney.
# Gilbert l'appelle au même rythme que ses tirs : le feu fait donc autant de dégâts que le revolver.
func bruler_les_ennemis(degats):
	for corps in $ZoneFeu.get_overlapping_bodies():
		if corps.has_method("prendre_degats"):
			corps.prendre_degats(degats, POUSSEE_FEU)
