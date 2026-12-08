extends CanvasLayer
## Menu pause : Échap pour mettre le jeu en pause, ou pour reprendre.
## Ce menu continue de marcher pendant la pause, grâce au réglage
## Process > Mode = "Always" dans l'Inspecteur (tout le reste du jeu s'arrête).


func _process(_delta):
	if Input.is_action_just_pressed("pause"):
		mettre_en_pause(not get_tree().paused)


func mettre_en_pause(oui):
	get_tree().paused = oui   # oui = tout le jeu s'arrête (sauf ce menu)
	visible = oui             # on affiche le menu seulement pendant la pause
	if oui:
		Sons.jouer("pause")
	else:
		Sons.jouer("reprendre")
	Sons.musique_de_pause(oui)   # musique d'ascenseur pendant la pause (si le fichier existe)


# Branché dans l'éditeur sur le signal "pressed" du bouton Reprendre
func _on_bouton_reprendre_pressed():
	mettre_en_pause(false)


# Branché dans l'éditeur sur le signal "pressed" du bouton Quitter
func _on_bouton_quitter_pressed():
	get_tree().quit()
