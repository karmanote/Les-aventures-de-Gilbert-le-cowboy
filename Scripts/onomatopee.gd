extends Label
## Onomatopée façon bande dessinée ("PAN !", "PAF !") qui monte puis s'efface.


const VITESSE_MONTEE = 80   # pixels par seconde
const VITESSE_EFFACEMENT = 2  # 2 = elle disparaît en une demi-seconde


# Appelée à chaque image
func _process(delta):
	position.y -= VITESSE_MONTEE * delta       # elle monte
	modulate.a -= VITESSE_EFFACEMENT * delta   # elle s'efface ("modulate.a" = l'opacité : 1 = visible, 0 = invisible)
	if modulate.a <= 0:
		queue_free()   # complètement effacée : on la supprime
