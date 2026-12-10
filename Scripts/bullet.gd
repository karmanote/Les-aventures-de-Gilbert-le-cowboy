extends Area2D
## Balle en plastique tirée par Gilbert. Elle va tout droit.

const VITESSE = 1200.0    # balles en plastique, mais elles filent vite (avant : 600)
const DEGATS = 10
const RECUL = Vector2(150, -100)   # la petite poussée donnée à ce qu'elle touche (vers l'avant et vers le haut)

var direction = 1         # 1 = devant (droite), -1 = derrière (gauche)
var vitesse = VITESSE     # Gilbert peut la changer (le bonus du tonneau tire des balles plus rapides)
var degats = DEGATS       # pareil : avec le bonus, une balle tue un bandit d'un coup
var duree_de_vie = 1.0    # secondes avant de disparaître si elle ne touche rien


# Appelée à chaque image : la balle avance, et disparaît au bout d'un moment
func _physics_process(delta):
	position.x += direction * vitesse * delta

	duree_de_vie -= delta
	if duree_de_vie <= 0:
		queue_free()


# Branché dans l'éditeur sur le signal "body_entered" : la balle touche quelque chose
func _on_body_entered(body):
	if body.has_method("prendre_degats"):
		body.prendre_degats(degats, Vector2(direction * RECUL.x, RECUL.y))
	else:
		Sons.jouer("balle_mur")   # elle a touché un mur ou le sol
	queue_free()   # la balle disparaît, qu'elle ait touché un ennemi ou un mur
