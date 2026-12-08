extends Area2D
## Fin du niveau : Gilbert garde ses bouteilles et on passe au niveau suivant.

@export_file("*.tscn") var niveau_suivant = ""   # à choisir dans l'Inspecteur (vide = on recommence)
@export var message = "Niveau terminé !"         # le texte qui s'affiche quand Gilbert arrive

const ATTENTE_AVANT_NIVEAU_SUIVANT = 1.5   # secondes pour lire le message


# Branché dans l'éditeur sur le signal "body_entered" : Gilbert arrive au panneau
func _on_body_entered(body):
	if body.is_in_group("Player"):
		Partie.bouteilles = body.bouteilles   # on garde les bouteilles pour le niveau suivant
		$Bravo.text = message
		$Bravo.visible = true
		Sons.changer_musique("")     # on coupe la musique...
		Sons.jouer("fin_du_niveau")  # ...pour bien entendre la fanfare de victoire

		# "await" = on attend ici sans bloquer le jeu (false = le chrono s'arrête pendant la pause)...
		await get_tree().create_timer(ATTENTE_AVANT_NIVEAU_SUIVANT, false).timeout
		if niveau_suivant == "":
			get_tree().reload_current_scene()             # ...pas encore de niveau suivant : on recommence
		else:
			get_tree().change_scene_to_file(niveau_suivant)  # ...ou on passe au niveau suivant
