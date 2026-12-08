extends Node2D
## El Salvador Destructor : le poney de Gilbert.
## Il attend à la fin du niveau. Quand Gilbert le touche, il monte dessus
## et va beaucoup plus vite. Ensuite, le poney suit Gilbert partout.

var gilbert = null   # Gilbert, une fois qu'il est monté dessus (null = personne dessus)


func _process(_delta):
	# Une fois monté, le poney reste collé sous Gilbert
	if gilbert != null:
		global_position = gilbert.global_position


# Branché dans l'éditeur sur le signal "body_entered" de la ZoneMonture
func _on_zone_monture_body_entered(body):
	if gilbert == null and body.has_method("monter_sur_poney"):
		gilbert = body
		gilbert.monter_sur_poney()
		$Nom.visible = false   # on cache son nom au-dessus de lui
