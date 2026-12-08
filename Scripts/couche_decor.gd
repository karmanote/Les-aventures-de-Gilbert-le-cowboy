@tool
extends Node2D
## Une couche de décor provisoire, dessinée avec des formes simples
## (en attendant les vrais dessins à la main).
##
## Elle se place dans un Parallax2D : plus la couche est loin,
## plus son "Scroll Scale" est petit, et moins elle bouge quand Gilbert avance.
## Le Parallax2D répète le dessin tous les "largeur" pixels, à l'infini.
##
## Pour mettre les vrais dessins plus tard : remplace ce nœud par un Sprite2D
## avec ton image (et règle le "Repeat Size" du Parallax2D sur la largeur de l'image).
##
## @tool = ce script tourne aussi dans l'éditeur, pour qu'on voie le décor.

@export_enum("ciel", "montagnes", "mesas", "cactus", "premier_plan", "rails") var motif: String = "montagnes"
@export var largeur = 2400.0       # doit être pareil que le "Repeat Size" x du Parallax2D
@export var hauteur_sol = 560.0    # la ligne d'horizon de la couche
@export var couleur = Color(0.75, 0.6, 0.7)
@export var graine = 1             # change ce nombre pour avoir d'autres formes

const BAS = 3000.0   # on remplit jusque très bas, pour ne jamais voir de trou


func _ready():
	queue_redraw()


func _draw():
	# Le hasard avec une "graine" : on obtient toujours les mêmes formes
	var hasard = RandomNumberGenerator.new()
	hasard.seed = graine

	match motif:
		"ciel": dessiner_ciel()
		"montagnes": dessiner_montagnes(hasard)
		"mesas": dessiner_mesas(hasard)
		"cactus": dessiner_cactus_et_rochers(hasard)
		"premier_plan": dessiner_premier_plan(hasard)
		"rails": dessiner_rails()


# Un dégradé du bleu (en haut) vers l'orangé (à l'horizon), avec un gros soleil
func dessiner_ciel():
	var haut = Color(0.45, 0.7, 0.95)
	var horizon = Color(1.0, 0.82, 0.55)
	draw_polygon(
		PackedVector2Array([Vector2(0, -BAS), Vector2(largeur, -BAS), Vector2(largeur, 0), Vector2(0, 0)]),
		PackedColorArray([haut, haut, haut, haut]))
	draw_polygon(
		PackedVector2Array([Vector2(0, 0), Vector2(largeur, 0), Vector2(largeur, hauteur_sol), Vector2(0, hauteur_sol)]),
		PackedColorArray([haut, haut, horizon, horizon]))
	draw_rect(Rect2(0, hauteur_sol, largeur, BAS), horizon)

	# Le soleil, avec un halo
	var soleil = Vector2(largeur * 0.3, 160)
	draw_circle(soleil, 110, Color(1, 0.95, 0.6, 0.35))
	draw_circle(soleil, 75, Color(1, 0.93, 0.5))


# Des montagnes pointues, très loin et très pâles
func dessiner_montagnes(hasard):
	var points = PackedVector2Array([Vector2(0, hauteur_sol)])
	var x = 0.0
	while x < largeur:
		var pas = hasard.randf_range(120, 260)
		var sommet = hauteur_sol - hasard.randf_range(120, 300)
		points.append(Vector2(min(x + pas / 2, largeur), sommet))
		x = min(x + pas, largeur)
		points.append(Vector2(x, hauteur_sol - hasard.randf_range(20, 60)))
	# Le dernier point retombe à la même hauteur que le premier : la répétition ne se voit pas
	points[points.size() - 1] = Vector2(largeur, hauteur_sol)
	points.append(Vector2(largeur, BAS))
	points.append(Vector2(0, BAS))
	draw_colored_polygon(points, couleur)


# Les "mesas" : les grosses buttes rouges à sommet plat du Far West
func dessiner_mesas(hasard):
	draw_rect(Rect2(0, hauteur_sol, largeur, BAS), couleur)
	var x = hasard.randf_range(50, 200)
	while x < largeur - 350:
		var large = hasard.randf_range(180, 380)
		var haut = hasard.randf_range(90, 220)
		var penche = hasard.randf_range(25, 50)   # les côtés sont en pente
		draw_colored_polygon(PackedVector2Array([
			Vector2(x, hauteur_sol),
			Vector2(x + penche, hauteur_sol - haut),
			Vector2(x + large - penche, hauteur_sol - haut),
			Vector2(x + large, hauteur_sol),
		]), couleur)
		# Une bande plus foncée pour donner du relief
		draw_rect(Rect2(x + penche, hauteur_sol - haut, large - 2 * penche, 12), couleur.darkened(0.2))
		x += large + hasard.randf_range(150, 500)


# Des cactus et des rochers, plus près, donc plus foncés et plus grands
func dessiner_cactus_et_rochers(hasard):
	draw_rect(Rect2(0, hauteur_sol, largeur, BAS), couleur.darkened(0.1))
	var x = hasard.randf_range(50, 150)
	while x < largeur - 150:
		if hasard.randf() < 0.6:
			dessiner_un_cactus(Vector2(x, hauteur_sol), hasard.randf_range(0.7, 1.3), couleur)
		else:
			dessiner_un_rocher(Vector2(x, hauteur_sol), hasard.randf_range(40, 90), couleur.darkened(0.15))
		x += hasard.randf_range(180, 450)


# Le premier plan passe DEVANT Gilbert, comme dans les jeux en 2D "avec de la profondeur".
# On le garde en bas de l'écran et très foncé pour ne pas gêner.
func dessiner_premier_plan(hasard):
	var x = hasard.randf_range(100, 400)
	while x < largeur - 200:
		if hasard.randf() < 0.5:
			dessiner_un_cactus(Vector2(x, hauteur_sol), hasard.randf_range(1.6, 2.2), couleur)
		else:
			dessiner_un_rocher(Vector2(x, hauteur_sol), hasard.randf_range(90, 160), couleur)
		x += hasard.randf_range(700, 1200)
	draw_rect(Rect2(0, hauteur_sol, largeur, BAS), couleur)


# Le sol qui défile sous le train : du gravier et des traverses en bois
func dessiner_rails():
	draw_rect(Rect2(0, hauteur_sol, largeur, BAS), Color(0.55, 0.45, 0.35))
	var x = 0.0
	while x < largeur:
		draw_rect(Rect2(x, hauteur_sol - 6, 30, 14), Color(0.35, 0.22, 0.12))   # une traverse
		x += 60.0
	draw_rect(Rect2(0, hauteur_sol - 10, largeur, 6), Color(0.3, 0.3, 0.33))   # le rail


# Un cactus avec deux bras, posé sur le sol au point "pied"
func dessiner_un_cactus(pied, taille, teinte):
	var tronc = Vector2(26, 140) * taille
	draw_rect(Rect2(pied.x - tronc.x / 2, pied.y - tronc.y, tronc.x, tronc.y), teinte)
	draw_circle(Vector2(pied.x, pied.y - tronc.y), tronc.x / 2, teinte)
	# Bras gauche
	var bras = 18 * taille
	draw_rect(Rect2(pied.x - tronc.x / 2 - 30 * taille, pied.y - 80 * taille, 30 * taille, bras), teinte)
	draw_rect(Rect2(pied.x - tronc.x / 2 - 30 * taille, pied.y - 115 * taille, bras, 50 * taille), teinte)
	# Bras droit
	draw_rect(Rect2(pied.x + tronc.x / 2, pied.y - 60 * taille, 28 * taille, bras), teinte)
	draw_rect(Rect2(pied.x + tronc.x / 2 + 10 * taille, pied.y - 100 * taille, bras, 58 * taille), teinte)


# Un rocher tout rond
func dessiner_un_rocher(pied, taille, teinte):
	draw_colored_polygon(PackedVector2Array([
		Vector2(pied.x - taille, pied.y),
		Vector2(pied.x - taille * 0.7, pied.y - taille * 0.6),
		Vector2(pied.x - taille * 0.1, pied.y - taille * 0.8),
		Vector2(pied.x + taille * 0.6, pied.y - taille * 0.55),
		Vector2(pied.x + taille, pied.y),
	]), teinte)
