extends Label
## Onomatopée façon bande dessinée ("PAN !", "PAF !") qui monte puis s'efface.


func _process(delta):
	position.y -= 80 * delta   # elle monte
	modulate.a -= 2 * delta    # elle s'efface (disparaît en une demi-seconde)
	if modulate.a <= 0:
		queue_free()
