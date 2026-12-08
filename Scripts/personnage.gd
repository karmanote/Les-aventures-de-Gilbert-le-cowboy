@tool
extends Node2D
## Un personnage dessiné avec des formes simples (en attendant les vrais dessins à la main).
## On s'en sert dans les cinématiques : Gilbert, Ferdinand, Jacqueline, Jack Daniel...
##
## Le point (0, 0) du personnage, c'est ses PIEDS : pose-le directement sur le sol.
## Change les couleurs et l'accessoire dans l'Inspecteur : le dessin suit.
##
## Pour mettre les vrais dessins plus tard : remplace ce nœud par un Sprite2D
## avec ton image, en gardant le même nom (la cinématique retrouve les personnages par leur nom).
##
## @tool = ce script tourne aussi dans l'éditeur, pour qu'on voie le personnage.

@export var couleur_corps = Color(0.8, 0.55, 0.3)
@export var couleur_peau = Color(1.0, 0.82, 0.65)
@export var couleur_chapeau = Color(0.45, 0.28, 0.12)
@export var a_un_chapeau = true
@export var porte_une_robe = false   # vrai = le corps est un triangle (une robe)
@export var taille = 1.0             # 1 = taille normale, 1.2 = un peu plus grand...
@export var regarde_a_gauche = false # vrai = le personnage regarde vers la gauche

# L'accessoire qui aide à reconnaître le personnage
@export_enum("rien", "etoile_de_sherif", "moustache", "noeud_dans_les_cheveux", "ceinture_rideau") var accessoire: String = "rien"


func _process(_delta):
	queue_redraw()   # on redessine à chaque image, pour voir tout de suite les changements dans l'éditeur


func _draw():
	# Toutes les mesures sont multipliées par "taille" : le personnage grandit d'un bloc
	var t = taille

	# Regarder à gauche = dessiner à l'envers (comme dans un miroir)
	var sens = 1
	if regarde_a_gauche:
		sens = -1

	# Les jambes
	var couleur_jambes = couleur_corps.darkened(0.4)
	draw_rect(Rect2(-14 * t, -36 * t, 10 * t, 36 * t), couleur_jambes)
	draw_rect(Rect2(4 * t, -36 * t, 10 * t, 36 * t), couleur_jambes)

	# Le corps : une robe (triangle) ou une veste (rectangle)
	if porte_une_robe:
		draw_colored_polygon(PackedVector2Array([
			Vector2(-30 * t, -20 * t),
			Vector2(30 * t, -20 * t),
			Vector2(12 * t, -90 * t),
			Vector2(-12 * t, -90 * t),
		]), couleur_corps)
	else:
		draw_rect(Rect2(-20 * t, -90 * t, 40 * t, 56 * t), couleur_corps)

	# La tête et l'œil (l'œil est du côté où il regarde)
	var centre_tete = Vector2(0, -110 * t)
	draw_circle(centre_tete, 20 * t, couleur_peau)
	draw_circle(centre_tete + Vector2(8 * t * sens, -4 * t), 3.5 * t, Color.BLACK)

	# Le chapeau
	if a_un_chapeau:
		draw_rect(Rect2(-32 * t, -126 * t, 64 * t, 7 * t), couleur_chapeau)   # le bord
		draw_rect(Rect2(-16 * t, -148 * t, 32 * t, 24 * t), couleur_chapeau)  # le haut

	dessiner_accessoire(t, sens)


func dessiner_accessoire(t, sens):
	match accessoire:
		"etoile_de_sherif":
			# Une étoile dorée sur la poitrine (un losange par-dessus un autre, ça suffit !)
			var centre = Vector2(-8 * t * sens, -70 * t)
			var dore = Color(1.0, 0.85, 0.2)
			draw_colored_polygon(PackedVector2Array([
				centre + Vector2(0, -9 * t), centre + Vector2(4 * t, 0),
				centre + Vector2(0, 9 * t), centre + Vector2(-4 * t, 0)]), dore)
			draw_colored_polygon(PackedVector2Array([
				centre + Vector2(-9 * t, 0), centre + Vector2(0, -4 * t),
				centre + Vector2(9 * t, 0), centre + Vector2(0, 4 * t)]), dore)

		"moustache":
			# Une grosse moustache sous le nez
			draw_rect(Rect2(-6 * t + 6 * t * sens, -102 * t, 18 * t, 5 * t), Color(0.25, 0.15, 0.08))

		"noeud_dans_les_cheveux":
			# Un nœud rose sur le côté de la tête
			var centre = Vector2(-14 * t * sens, -128 * t)
			var rose = Color(1.0, 0.45, 0.65)
			draw_circle(centre + Vector2(-6 * t, 0), 6 * t, rose)
			draw_circle(centre + Vector2(6 * t, 0), 6 * t, rose)

		"ceinture_rideau":
			# La ceinture de Gilbert : un bout de rideau qu'il a cousu lui-même (mal)
			draw_rect(Rect2(-22 * t, -48 * t, 44 * t, 10 * t), Color(0.85, 0.2, 0.35))
			draw_rect(Rect2(-22 * t, -45 * t, 44 * t, 3 * t), Color(1.0, 0.85, 0.3))   # la frange dorée
