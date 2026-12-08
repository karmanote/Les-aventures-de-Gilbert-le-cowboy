@tool
extends StaticBody2D
## Un wagon du train (provisoire, dessiné avec des formes simples).
## Gilbert marche sur le toit. Change "taille" et "modele" dans l'Inspecteur :
## le dessin et la collision suivent.
## @tool = ce script tourne aussi dans l'éditeur, pour qu'on voie le wagon.

@export var taille = Vector2(1000, 140)
@export_enum("voyageurs", "bestiaux", "charbon", "locomotive") var modele: String = "voyageurs"
@export var couleur = Color(0.6, 0.2, 0.15)

var forme = RectangleShape2D.new()


func _ready():
	# Le wagon fabrique sa propre collision, à sa taille
	var collision = CollisionShape2D.new()
	collision.shape = forme
	add_child(collision)
	forme.size = taille


func _process(_delta):
	forme.size = taille   # la collision suit la taille
	queue_redraw()        # on redessine le wagon


func _draw():
	var gauche = -taille.x / 2
	var haut = -taille.y / 2
	var bas = taille.y / 2

	# Les roues (sous le wagon, elles ne font pas partie de la collision)
	var x = gauche + 80
	while x < taille.x / 2 - 40:
		draw_circle(Vector2(x, bas + 10), 22, Color(0.15, 0.15, 0.17))
		draw_circle(Vector2(x, bas + 10), 8, Color(0.5, 0.5, 0.5))
		x += 140

	# La caisse du wagon
	draw_rect(Rect2(gauche, haut, taille.x, taille.y), couleur)
	# Le toit : une bande plus foncée sur le dessus (c'est là que Gilbert marche)
	draw_rect(Rect2(gauche - 10, haut, taille.x + 20, 14), couleur.darkened(0.4))

	match modele:
		"voyageurs":
			# Des fenêtres
			x = gauche + 40
			while x < taille.x / 2 - 80:
				draw_rect(Rect2(x, haut + 35, 60, 45), Color(1, 0.9, 0.55))
				x += 110
		"bestiaux":
			# Des planches avec des trous entre elles
			x = gauche + 20
			while x < taille.x / 2 - 20:
				draw_rect(Rect2(x, haut + 30, 40, taille.y - 50), couleur.lightened(0.15))
				x += 60
		"charbon":
			# Le charbon qui dépasse un peu sur le dessus
			draw_rect(Rect2(gauche + 10, haut + 14, taille.x - 20, 30), Color(0.12, 0.12, 0.12))
		"locomotive":
			# La cheminée (juste pour faire joli : on passe à travers)
			var cheminee = taille.x / 2 - 150
			draw_rect(Rect2(cheminee, haut - 90, 60, 90), Color(0.15, 0.15, 0.17))
			draw_rect(Rect2(cheminee - 15, haut - 110, 90, 25), Color(0.15, 0.15, 0.17))
			# La cabine du conducteur, avec sa fenêtre
			draw_rect(Rect2(gauche + 40, haut + 30, 80, 50), Color(1, 0.9, 0.55))
			# Le chasse-buffles à l'avant
			draw_colored_polygon(PackedVector2Array([
				Vector2(taille.x / 2, haut + 60),
				Vector2(taille.x / 2 + 70, bas + 30),
				Vector2(taille.x / 2, bas + 30),
			]), Color(0.7, 0.15, 0.1))
