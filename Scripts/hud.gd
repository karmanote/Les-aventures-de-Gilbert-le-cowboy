extends CanvasLayer
## Affiche l'aura de Gilbert (sa confiance en lui, donc sa vie) et le whisky de Gilbert en haut de l'écran.

# On retrouve Gilbert grâce au groupe "Player" (réglé sur Gilbert dans l'onglet Nœud > Groupes).
# @onready = on le cherche au moment où le HUD est prêt, pas avant.
@onready var gilbert = get_tree().get_first_node_in_group("Player")


# À chaque image, on réécrit le texte avec les valeurs du moment.
# (_delta commence par "_" parce qu'on ne s'en sert pas ici)
func _process(_delta):
	$Stats.text = "Aura : " + str(gilbert.vie) + " / " + str(gilbert.VIE_MAX)
	$Stats.text += "\nWhisky : " + str(gilbert.bouteilles)

	# Le barillet : combien de balles il reste, ou "Rechargement..." pendant qu'il recharge
	if gilbert.temps_rechargement > 0:
		$Stats.text += "\nBalles : rechargement..."
	else:
		$Stats.text += "\nBalles : " + str(gilbert.balles_dans_barillet) + " / " + str(gilbert.TAILLE_BARILLET)

	if gilbert.etat == "mort":
		$Message.text = "Gilbert a mordu la poussière..."
