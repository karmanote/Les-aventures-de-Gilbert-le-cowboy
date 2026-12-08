extends CharacterBody2D
## Bandit : l'ennemi de base.
## Il marche, fait demi-tour contre les murs et au bord du vide,
## et fait mal à Gilbert s'il le touche.

# --- Réglages : change les nombres pour tester ! ---
const VITESSE = 120.0
const COEF_GRAVITE = 2
const VIE_DEPART = 30            # une balle enlève 10 : il faut 3 balles
const DEGATS_CONTACT = 20        # l'aura que Gilbert perd quand il touche un bandit (sur 100)
const POUSSEE_CONTACT = 350      # la force avec laquelle Gilbert est repoussé

const FREINAGE_ASSOMME = 20      # assommé, il ralentit de ce nombre à chaque image
const DUREE_ASSOMME = 1.0        # temps pendant lequel un coup de pied l'assomme
const DUREE_SONNE_BALLE = 0.2    # il s'arrête un tout petit instant quand une balle le touche
const DUREE_SONNE_GLISSADE = 0.5 # il est sonné un peu plus longtemps par une glissade

# @export = réglable dans l'Inspecteur, pour chaque bandit posé dans le niveau
@export var direction = -1   # -1 = il part vers la gauche, 1 = vers la droite

# --- Variables qui changent pendant le jeu ---
var vie = VIE_DEPART
var temps_assomme = 0.0      # tant que c'est plus grand que 0, il ne bouge plus et ne fait pas mal


# Appelée à chaque image (environ 60 fois par seconde)
func _physics_process(delta):
	if not is_on_floor():
		velocity += get_gravity() * delta * COEF_GRAVITE

	if temps_assomme > 0:
		# Assommé : il glisse un peu puis s'arrête, et il ne fait pas mal
		temps_assomme -= delta
		velocity.x = move_toward(velocity.x, 0, FREINAGE_ASSOMME)
		$Apparence.modulate = Color(0.5, 0.5, 1)  # bleuté = assommé
	else:
		marcher()
		toucher_gilbert()
		$Apparence.modulate = Color.WHITE

	move_and_slide()


func marcher():
	# Le rayon qui regarde le sol devant ses pieds (un RayCast2D de chaque côté)
	var sol_devant = $SolGauche
	if direction == 1:
		sol_devant = $SolDroite

	# Demi-tour s'il y a un mur devant, ou du vide devant ses pieds
	if is_on_wall() or (is_on_floor() and not sol_devant.is_colliding()):
		direction = -direction

	velocity.x = direction * VITESSE
	$Apparence.scale.x = direction   # il regarde là où il va


# Si Gilbert est dans la zone de contact, il prend des dégâts
func toucher_gilbert():
	for corps in $ZoneContact.get_overlapping_bodies():
		if corps.has_method("prendre_degats"):
			# On pousse Gilbert loin du bandit, et un peu vers le haut.
			# sign() donne 1 si Gilbert est à droite du bandit, -1 s'il est à gauche.
			var cote = sign(corps.global_position.x - global_position.x)
			corps.prendre_degats(DEGATS_CONTACT, Vector2(cote * POUSSEE_CONTACT, -POUSSEE_CONTACT))


# Appelée par les balles de Gilbert : il perd de la vie et recule un tout petit peu.
# (_son n'est pas utilisé ici : il est là pour que le bandit se comprenne avec Gilbert,
#  dont la fonction prendre_degats reçoit aussi un son. "_" devant = on ne s'en sert pas.)
func prendre_degats(degats, poussee, _son = ""):
	vie -= degats
	velocity = poussee
	temps_assomme = DUREE_SONNE_BALLE
	if vie <= 0:
		Sons.jouer("bandit_mort")
		queue_free()   # queue_free = on supprime le bandit du niveau
	else:
		Sons.jouer("bandit_touche")


# Appelée par la glissade de Gilbert : il est repoussé, sonné un instant et blessé
func recevoir_glissade(degats, poussee):
	if temps_assomme > 0:
		return  # déjà repoussé : on ne le frappe pas deux fois de suite
	prendre_degats(degats, poussee)
	temps_assomme = DUREE_SONNE_GLISSADE


# Appelée par le coup de pied de Gilbert : pas de dégâts, mais il est repoussé et assommé
func recevoir_coup_de_pied(poussee):
	velocity = poussee
	temps_assomme = DUREE_ASSOMME


# Appelée par le Vide
func tomber_dans_le_vide():
	Sons.jouer("bandit_chute", "bandit_mort")   # pas de son spécial ? on joue celui de sa mort
	queue_free()
