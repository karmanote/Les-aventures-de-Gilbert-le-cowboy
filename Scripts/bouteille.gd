extends Area2D
## Bouteille de whisky à ramasser dans le niveau.


# Branché dans l'éditeur sur le signal "body_entered" : Gilbert passe dessus
func _on_body_entered(body):
	if body.has_method("ramasser_bouteille"):
		body.ramasser_bouteille()
		queue_free()   # la bouteille disparaît du niveau
