extends Area2D
## Balle en plastique tirée par Gilbert. Elle va tout droit.

const VITESSE = 600.0     # balles en plastique, assez lentes
const DEGATS = 10
const RECUL = Vector2(150, -100)   # la petite poussée donnée à ce qu'elle touche (vers l'avant et vers le haut)

var direction = 1         # 1 = devant (droite), -1 = derrière (gauche)
var duree_de_vie = 1.5    # secondes avant de disparaître si elle ne touche rien


# Appelée à chaque image : la balle avance, et disparaît au bout d'un moment
func _physics_process(delta):
	position.x += direction * VITESSE * delta

	duree_de_vie -= delta
	if duree_de_vie <= 0:
		queue_free()


# Branché dans l'éditeur sur le signal "body_entered" : la balle touche quelque chose
func _on_body_entered(body):
	if body.has_method("prendre_degats"):
		body.prendre_degats(DEGATS, Vector2(direction * RECUL.x, RECUL.y))
	else:
		Sons.jouer("balle_mur")   # elle a touché un mur ou le sol
	queue_free()   # la balle disparaît, qu'elle ait touché un ennemi ou un mur
