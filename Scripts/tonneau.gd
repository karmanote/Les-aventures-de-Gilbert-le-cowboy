extends Area2D
## Tonneau de whisky : le gros bonus !
## Quand Gilbert passe dessus, il devient surpuissant pendant toute la musique du bonus :
## il court aussi vite que son poney, ses balles sont énormes, rapides et tuent en un coup,
## et il est invincible. (Tout ça se règle dans player.gd, partie "Bonus du tonneau".)


# Branché sur le signal "body_entered" (dans Tonneau.tscn) : Gilbert passe dessus
func _on_body_entered(body):
	if body.has_method("ramasser_tonneau"):
		body.ramasser_tonneau()
		queue_free()   # le tonneau disparaît du niveau
