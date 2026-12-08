extends Area2D
## Un cactus du désert : ça pique !
## Si Gilbert le touche, il perd un peu d'aura et il est repoussé vers le haut.
## (Les bandits, eux, ne craignent rien : ils ont l'habitude.)

# --- Réglages : change les nombres pour tester ! ---
const DEGATS = 10        # l'aura que Gilbert perd (sur 100) : moins qu'un bandit, c'est juste une épine
const POUSSEE_X = 300    # la force qui l'éloigne du cactus, sur le côté
const POUSSEE_Y = -600   # la force qui le fait sauter en l'air (négatif = vers le haut)


# À chaque image, on regarde si Gilbert est en train de toucher le cactus.
# (On vérifie à chaque image, et pas seulement quand il entre : comme ça,
#  s'il reste dessus, il se fait piquer encore une fois quand son invincibilité est finie.)
func _physics_process(_delta):
	for corps in get_overlapping_bodies():
		if corps.has_method("prendre_degats"):
			# sign() donne 1 si Gilbert est à droite du cactus, -1 s'il est à gauche
			var cote = sign(corps.global_position.x - global_position.x)
			corps.prendre_degats(DEGATS, Vector2(cote * POUSSEE_X, POUSSEE_Y), "aie_cactus")
