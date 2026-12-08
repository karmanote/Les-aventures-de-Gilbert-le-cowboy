extends Camera2D
## La caméra qui suit Gilbert. Elle est rangée DANS Gilbert (c'est son enfant),
## donc elle le suit toute seule. Ce script ajoute trois petits effets :
##
##   1. Regarder devant : quand Gilbert court, la caméra se décale vers là où il va,
##      pour qu'on voie mieux ce qui arrive.
##   2. Regarder en haut / en bas : si Gilbert est immobile et qu'on reste appuyé
##      sur haut ou bas, la caméra monte ou descend un peu.
##   3. Les secousses : d'autres scripts appellent secouer() pour faire trembler l'écran
##      (un tir, un coup de pied, un coup reçu...).
##
## Le "offset" d'une Camera2D, c'est son décalage par rapport à Gilbert.
## À la fin de chaque image, on calcule ce décalage = regard + secousse.


# --- Réglages (modifiables aussi dans l'Inspecteur) ---

# Regarder devant
@export var distance_regard_devant: float = 350.0  # de combien de pixels la caméra se décale devant Gilbert
@export var vitesse_regard_devant: float = 1.0     # plus c'est grand, plus elle se décale vite

# Regarder en haut / en bas
@export var distance_regard_vertical: float = 200.0  # de combien de pixels la caméra monte ou descend
@export var vitesse_regard_vertical: float = 2.0     # plus c'est grand, plus elle bouge vite
@export var attente_avant_regard: float = 0.2        # secondes à rester appuyé avant que la caméra bouge

# Position normale : un peu au-dessus de Gilbert (négatif = vers le haut),
# pour qu'il soit dans le bas de l'écran et qu'on voie le ciel.
@export var decalage_vertical_normal: float = -75.0

# En dessous de cette vitesse, on considère que Gilbert ne bouge pas
const VITESSE_IMMOBILE = 10


# --- Variables qui changent pendant le jeu ---

@onready var gilbert: CharacterBody2D = get_parent()  # la caméra est rangée dans Gilbert

var temps_appui_vertical: float = 0.0   # depuis combien de temps on reste appuyé sur haut ou bas
var regard_x: float = 0.0               # décalage actuel vers l'avant (sans la secousse)
var regard_y: float = 0.0               # décalage actuel vers le haut/bas (sans la secousse)

# Les secousses
var force_secousse: float = 0.0         # la force du tremblement en ce moment (0 = pas de secousse)
var attenuation_secousse: float = 5.0   # à quelle vitesse le tremblement se calme
var bruit: FastNoiseLite = FastNoiseLite.new()  # fabrique des nombres au hasard, mais qui changent en douceur
var avancee_bruit: float = 0.0          # où on en est dans le bruit (avance à chaque image)

# Le zoom en cours (voir zoomer_vers tout en bas)
var animation_zoom: Tween = null


func _ready() -> void:
	# On prépare le "bruit" qui sert aux secousses :
	# un tremblement doux et naturel, plutôt que des sauts complètement au hasard.
	bruit.seed = randi()
	bruit.frequency = 0.05   # plus c'est haut, plus le tremblement est rapide
	regard_y = decalage_vertical_normal


func _process(delta: float) -> void:
	if not gilbert:
		return

	calculer_regard_devant(delta)
	calculer_regard_vertical(delta)
	var secousse = calculer_secousse(delta)

	# On additionne le regard et la secousse : c'est le décalage final de la caméra
	offset.x = regard_x + secousse.x
	offset.y = regard_y + secousse.y


# 1. Regarder devant : la caméra se décale du côté où Gilbert court
func calculer_regard_devant(delta):
	var cible_x: float = 0.0   # immobile : la caméra revient au centre
	if gilbert.velocity.x > VITESSE_IMMOBILE:
		cible_x = distance_regard_devant    # il va à droite
	elif gilbert.velocity.x < -VITESSE_IMMOBILE:
		cible_x = -distance_regard_devant   # il va à gauche

	# lerp = on avance un petit peu vers la cible à chaque image, pour un mouvement doux
	regard_x = lerp(regard_x, cible_x, vitesse_regard_devant * delta)


# 2. Regarder en haut / en bas : seulement si Gilbert est immobile au sol
func calculer_regard_vertical(delta):
	var cible_y: float = decalage_vertical_normal   # par défaut, on revient à la position normale

	var est_immobile: bool = abs(gilbert.velocity.x) < VITESSE_IMMOBILE and gilbert.is_on_floor()

	if est_immobile:
		if Input.is_action_pressed("ui_up"):
			temps_appui_vertical += delta
			if temps_appui_vertical >= attente_avant_regard:
				cible_y = decalage_vertical_normal - distance_regard_vertical   # la caméra monte
		elif Input.is_action_pressed("ui_down"):
			temps_appui_vertical += delta
			if temps_appui_vertical >= attente_avant_regard:
				cible_y = decalage_vertical_normal + distance_regard_vertical   # la caméra descend
		else:
			temps_appui_vertical = 0.0   # on a lâché la touche : on recommence à compter
	else:
		temps_appui_vertical = 0.0       # Gilbert bouge ou saute : on recommence à compter

	regard_y = lerp(regard_y, cible_y, vitesse_regard_vertical * delta)


# 3. La secousse : renvoie de combien de pixels l'écran tremble à cette image
func calculer_secousse(delta):
	# Le tremblement se calme petit à petit, jusqu'à 0
	force_secousse = move_toward(force_secousse, 0.0, attenuation_secousse * delta)

	var secousse = Vector2.ZERO
	if force_secousse > 0:
		avancee_bruit += delta * 100.0
		# get_noise_2d donne un nombre entre -1 et 1, qu'on multiplie par la force
		secousse.x = bruit.get_noise_2d(avancee_bruit, 0) * force_secousse
		secousse.y = bruit.get_noise_2d(0, avancee_bruit) * force_secousse
	return secousse


# =========================================================================
# À APPELER DEPUIS LES AUTRES SCRIPTS
# =========================================================================

# Fait trembler l'écran.
#   force       : de combien de pixels l'écran peut bouger (2 = à peine, 12 = gros choc)
#   attenuation : à quelle vitesse ça se calme (grand nombre = secousse très courte)
# Exemple depuis Gilbert : $Camera2D.secouer(12.0, 40.0)
func secouer(force: float, attenuation: float = 5.0) -> void:
	force_secousse = force
	attenuation_secousse = attenuation


# Zoom doux vers une valeur (pas encore utilisé dans le jeu, mais prêt à servir).
#   zoom_cible : plus grand que 1 = on voit de plus près, plus petit que 1 = on voit de plus loin
#   duree      : en secondes
func zoomer_vers(zoom_cible: float, duree: float = 1.5) -> void:
	# S'il y a déjà un zoom en cours, on l'arrête avant d'en lancer un nouveau
	if animation_zoom != null and animation_zoom.is_valid():
		animation_zoom.kill()

	# Un Tween fait changer une valeur petit à petit, tout seul, pendant "duree" secondes
	animation_zoom = create_tween()
	animation_zoom.set_trans(Tween.TRANS_SINE)     # ...en douceur
	animation_zoom.set_ease(Tween.EASE_IN_OUT)     # ...lent au début et à la fin
	animation_zoom.tween_property(self, "zoom", Vector2.ONE * zoom_cible, duree)
