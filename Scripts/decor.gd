extends Node2D
## Le décor du fond, en plusieurs couches (parallaxe).
## Chaque couche est un Parallax2D : son "Scroll Scale" dit à quelle vitesse elle bouge
## par rapport à Gilbert (0 = ne bouge pas, 1 = comme le niveau, plus de 1 = devant).
##
## "vitesse_train" fait défiler tout le décor tout seul, pour les niveaux sur un train
## qui roule. Mets 0 pour un décor immobile.

@export var vitesse_train = 0.0


func _ready():
	# Chaque couche défile proportionnellement à sa distance :
	# les montagnes au loin passent lentement, les cactus tout près passent vite.
	for couche in get_children():
		if couche is Parallax2D:
			couche.autoscroll = Vector2(-vitesse_train * couche.scroll_scale.x, 0)
