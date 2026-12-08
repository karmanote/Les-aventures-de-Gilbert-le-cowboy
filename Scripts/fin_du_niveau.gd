extends Area2D
## Fin du niveau : Gilbert garde ses bouteilles et on passe au niveau suivant.

@export_file("*.tscn") var niveau_suivant = ""   # à choisir dans l'Inspecteur (vide = on recommence)
@export var message = "Niveau terminé !"         # le texte qui s'affiche quand Gilbert arrive


# Branché dans l'éditeur sur le signal "body_entered" : Gilbert arrive au panneau
func _on_body_entered(body):
	if body.is_in_group("Player"):
		Partie.bouteilles = body.bouteilles   # on garde les bouteilles pour le niveau suivant
		$Bravo.text = message
		$Bravo.visible = true

		await get_tree().create_timer(1.5, false).timeout  # on attend 1,5 seconde...
		if niveau_suivant == "":
			get_tree().reload_current_scene()             # ...pas encore de niveau suivant : on recommence
		else:
			get_tree().change_scene_to_file(niveau_suivant)
