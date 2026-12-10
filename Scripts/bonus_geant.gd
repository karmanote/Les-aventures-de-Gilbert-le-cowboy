extends Area2D
## Bonus géant : une boîte de protéines XXL.
## Quand Gilbert passe dessus, il devient immense pendant toute la musique du bonus :
## il écrase tous les ennemis qu'il touche, casse les murs sous lesquels il fallait glisser,
## et il est invincible. (Tout ça se règle dans player.gd, partie "Bonus géant".)


# Branché sur le signal "body_entered" (dans BonusGeant.tscn) : Gilbert passe dessus
func _on_body_entered(body):
	if body.has_method("ramasser_bonus_geant"):
		body.ramasser_bonus_geant()
		queue_free()   # la boîte disparaît du niveau
