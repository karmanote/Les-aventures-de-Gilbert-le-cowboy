extends CharacterBody2D
## Bandit : l'ennemi de base.
## Il marche, fait demi-tour contre les murs et au bord du vide,
## et fait mal à Gilbert s'il le touche.

const VITESSE = 120.0
const COEF_GRAVITE = 2
const DUREE_ASSOMME = 1.0    # temps pendant lequel un coup de pied l'assomme

@export var direction = -1   # -1 = il part vers la gauche, 1 = vers la droite

var vie = 30
var temps_assomme = 0.0      # tant que c'est plus grand que 0, il ne bouge plus et ne fait pas mal


func _physics_process(delta):
	if not is_on_floor():
		velocity += get_gravity() * delta * COEF_GRAVITE

	if temps_assomme > 0:
		# Assommé : il glisse un peu puis s'arrête, et il ne fait pas mal
		temps_assomme -= delta
		velocity.x = move_toward(velocity.x, 0, 20)
		$Apparence.modulate = Color(0.5, 0.5, 1)  # bleuté = assommé
	else:
		marcher()
		toucher_gilbert()
		$Apparence.modulate = Color.WHITE

	move_and_slide()


func marcher():
	# Le rayon qui regarde le sol devant ses pieds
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
			# On pousse Gilbert loin du bandit
			var cote = sign(corps.global_position.x - global_position.x)
			corps.prendre_degats(1, Vector2(cote * 350, -350))


# Appelée par les balles de Gilbert : il perd de la vie et recule un tout petit peu
func prendre_degats(degats, poussee):
	vie -= degats
	velocity = poussee
	temps_assomme = 0.2
	if vie <= 0:
		queue_free()


# Appelée par la glissade de Gilbert : il est repoussé, sonné un instant et blessé
func recevoir_glissade(degats, poussee):
	if temps_assomme > 0:
		return  # déjà repoussé : on ne le frappe pas deux fois de suite
	prendre_degats(degats, poussee)
	temps_assomme = 0.5


# Appelée par le coup de pied de Gilbert : pas de dégâts, mais il est repoussé et assommé
func recevoir_coup_de_pied(poussee):
	velocity = poussee
	temps_assomme = DUREE_ASSOMME


# Appelée par le Vide
func tomber_dans_le_vide():
	queue_free()
