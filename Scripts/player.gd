extends CharacterBody2D
## Gilbert le cowboy.
##
## Règle d'or : Gilbert ne se retourne JAMAIS.
## Devant = toujours à droite, derrière = toujours à gauche.
## Il peut reculer (moonwalk) et tirer derrière lui à l'aveuglette.
##
## Gilbert est toujours dans UN "état" à la fois :
## "normal", "dash", "glissade", "roulade", "coup_de_pied", "boire", "touche",
## "tombe_du_poney" ou "mort".
## Selon son état, il ne peut pas faire les mêmes choses.
##
## Comment lire ce fichier :
##   1. Les réglages (les nombres qu'on peut changer pour tester)
##   2. Les variables qui changent pendant le jeu
##   3. _physics_process : ce qui se passe à chaque image
##   4. Les états : une fonction par état
##   5. Les actions : tirer, donner un coup de pied, ramasser une bouteille...
##   6. La vie : prendre des dégâts, tomber, mourir
##   7. L'apparence : comment Gilbert est dessiné selon ce qu'il fait


# =========================================================================
# 1. LES RÉGLAGES : change les nombres pour tester !
# (les vitesses sont en pixels par seconde, les durées en secondes)
# =========================================================================

# Se déplacer
const VITESSE = 450.0
const VITESSE_A_CHEVAL = 900.0  # sur son poney El Salvador Destructor
const VITESSE_SAUT = -900.0     # négatif = vers le haut (dans Godot, y grandit vers le bas). Avant : -800
const COEF_GRAVITE = 2          # 2 = il retombe deux fois plus fort que la gravité normale

# Des petites aides pour que les sauts soient plus faciles à réussir
const DELAI_APRES_LE_BORD = 0.12   # on peut encore sauter pendant 0,12 s après avoir quitté le bord d'une plateforme
const MEMOIRE_DU_SAUT = 0.12       # un appui sur Espace un peu trop tôt (juste avant d'atterrir) est retenu 0,12 s

# Dash
const VITESSE_DASH = 1100.0
const DUREE_DASH = 0.15

# Glissade
const VITESSE_GLISSADE = 700.0
const DUREE_GLISSADE = 0.5
const POUSSEE_GLISSADE = Vector2(500, -200)  # la glissade repousse les ennemis...
const DEGATS_GLISSADE = 10                   # ...et les blesse (mets 0 pour juste repousser)

# Roulade
const VITESSE_ROULADE = 550.0
const DUREE_ROULADE = 0.35

const ATTENTE_ENTRE_ESQUIVES = 0.5  # temps à attendre entre deux dashs ou roulades

# Tir
const ATTENTE_ENTRE_TIRS = 0.5  # temps à attendre entre deux tirs
const HAUTEUR_CANON_A_CHEVAL = -22  # assis sur la selle, il tire de plus haut
const HAUTEUR_CANON_A_PIED = 6      # la hauteur normale du canon (celle de la scène Player)

# Le barillet du revolver : 6 balles, puis il faut recharger (mais les munitions sont illimitées)
const TAILLE_BARILLET = 6       # le nombre de balles dans le barillet
const DUREE_RECHARGEMENT = 1.0  # le temps pour remettre les 6 balles

# Le poney El Salvador Destructor
const POUSSEE_CHUTE_DU_PONEY = Vector2(300, -450)  # roulade ou glissade à cheval : il tombe en arrière
const DUREE_CHUTE_DU_PONEY = 0.7                   # le temps qu'il reste par terre, tout bête
const DEGATS_FEU = 10   # le poney sur la tête crache du feu au même rythme que le revolver
						# (une fois toutes les 0,5 s) et fait les mêmes dégâts qu'une balle (10) :
						# le feu fait donc exactement autant de dégâts par seconde que le revolver

# Coup de pied
const POUSSEE_COUP_DE_PIED = Vector2(600, -300)  # le coup de pied ne fait pas de dégâts : il repousse
const DUREE_COUP_DE_PIED = 0.3

# Bonus du tonneau de whisky : pendant toute la musique du bonus, Gilbert est surpuissant
const DUREE_BONUS_SI_PAS_DE_MUSIQUE = 10.0   # normalement le bonus dure aussi longtemps que musique_bonus
const VITESSE_SUPER_BALLE = 2000.0           # les balles normales vont à 1200
const DEGATS_SUPER_BALLE = 9999              # de quoi tuer n'importe quel bandit en un coup
const TAILLE_SUPER_BALLE = 2.5               # 2.5 = deux fois et demie plus grosse
const COULEUR_BONUS = Color(1, 0.8, 0.2)     # Gilbert devient tout doré

# Bonus géant (la boîte XXL) : pendant toute sa musique, Gilbert devient immense
const TAILLE_GEANT = 3.0                     # 3 = trois fois plus grand
const DUREE_GEANT_SI_PAS_DE_MUSIQUE = 12.0   # normalement le bonus dure aussi longtemps que musique_geant
const ZOOM_GEANT = 0.6                       # la caméra recule pour qu'on voie Gilbert en entier
const DEGATS_ECRASEMENT = 9999               # un bandit écrasé ne se relève pas
const HAUTEUR_GILBERT = 64                   # la taille de sa hitbox debout (voir HitboxDebout dans Player.tscn)

# Vie (l'aura de Gilbert) et whisky
# Sa vie, c'est son "aura" : sa confiance en lui. Il en a 100 au maximum.
const VIE_MAX = 100
const SOIN_WHISKY = 40         # une bouteille redonne 40 d'aura (avant c'était 2 cœurs sur 5 : 2/5 de 100 = 40)
const DEGATS_CHUTE = 20        # l'aura perdue quand Gilbert tombe dans le vide (la honte...)
const DUREE_BOIRE = 1.6        # la durée du son (il boit, puis il rote)
const DUREE_TOUCHE = 0.25      # Gilbert est sonné pendant ce temps après un coup
const DUREE_INVINCIBLE = 1.0   # temps sans prendre de dégâts après un coup
# (Le temps avant de recommencer le niveau = la durée du son de mort, voir mourir() plus bas)

# Les choses que Gilbert fait apparaître dans le niveau (préchargées une fois pour toutes)

const BALLE = preload("res://Prefabs/Bullet.tscn")
const ONOMATOPEE = preload("res://Prefabs/Onomatopee.tscn")

# Les sons : Gilbert les joue avec Sons.jouer("nom"), voir Scripts/sons.gd.
# Pour en changer un, dépose un fichier avec le bon nom dans Assets/Sons
# (la liste complète des noms est dans Assets/Sons/LISEZ-MOI.md).


# =========================================================================
# 2. LES VARIABLES QUI CHANGENT PENDANT LE JEU
# =========================================================================

var etat = "normal"
var temps_dans_etat = 0.0      # depuis combien de secondes on est dans l'état actuel
var direction_action = 1       # sens du dash / de la glissade / de la roulade (1 = droite, -1 = gauche)
var vie = VIE_MAX               # son aura (sa confiance en lui) : c'est sa barre de vie
var bouteilles = 0              # bouteilles de whisky ramassées dans les niveaux
var attente_esquive = 0.0      # tant que c'est plus grand que 0, pas de nouveau dash ni de roulade
var attente_tir = 0.0          # tant que c'est plus grand que 0, le pistolet n'est pas prêt
var temps_bras_arriere = 0.0   # tant que c'est plus grand que 0, Gilbert tend le bras derrière lui
var temps_invincible = 0.0     # tant que c'est plus grand que 0, Gilbert ne prend pas de dégâts
var peut_dasher_en_lair = true # un seul dash en l'air, jusqu'à ce qu'on retouche le sol
var saut_avec_elan = false     # vrai pendant un saut fait juste après un dash : il garde sa vitesse
var temps_depuis_le_sol = 0.0  # depuis combien de secondes Gilbert ne touche plus le sol
var temps_memoire_saut = 0.0   # tant que c'est plus grand que 0, un appui sur Espace attend d'être utilisé
var balles_dans_barillet = TAILLE_BARILLET  # les balles qu'il reste avant de devoir recharger
var temps_rechargement = 0.0   # tant que c'est plus grand que 0, Gilbert recharge (il ne peut pas tirer)
var a_cheval = false           # vrai quand Gilbert est monté sur El Salvador Destructor
var poney_sur_la_tete = false  # vrai quand Gilbert porte son poney sur la tête (le "swap")
var mon_poney = null           # le poney, quand Gilbert est dessus ou le porte (null = pas de poney)
var point_de_depart = Vector2.ZERO  # là où il revient s'il tombe dans le vide
var temps_bonus = 0.0          # tant que c'est plus grand que 0, Gilbert a le bonus du tonneau
var musique_avant_bonus = ""   # la musique à remettre quand le bonus est fini
var temps_geant = 0.0          # tant que c'est plus grand que 0, Gilbert est géant
var musique_avant_geant = ""   # la musique à remettre quand il redevient normal
var zone_geant = null          # la grande zone autour de Gilbert géant : tout ce qui est dedans est écrasé


# =========================================================================
# 3. À CHAQUE IMAGE
# =========================================================================

# _ready est appelée une seule fois, quand Gilbert apparaît dans le niveau
func _ready():
	point_de_depart = global_position
	bouteilles = Partie.bouteilles   # on reprend les bouteilles gardées du niveau d'avant


# _physics_process est appelée à chaque image (environ 60 fois par seconde).
# "delta" = le temps écoulé depuis l'image d'avant, en secondes.
func _physics_process(delta):
	# Les compteurs de temps : certains montent, d'autres descendent vers 0
	temps_dans_etat += delta
	attente_esquive -= delta
	attente_tir -= delta
	temps_bras_arriere -= delta
	temps_invincible -= delta
	compter_le_bonus(delta)
	compter_le_geant(delta)
	gerer_rechargement(delta)

	# La gravité (sauf pendant le dash)
	if not is_on_floor() and etat != "dash":
		velocity += get_gravity() * delta * COEF_GRAVITE

	# Retoucher le sol redonne le droit à un dash en l'air, et termine le saut avec élan
	if is_on_floor():
		peut_dasher_en_lair = true
		saut_avec_elan = false
		temps_depuis_le_sol = 0.0
	else:
		temps_depuis_le_sol += delta

	# On retient l'appui sur Espace pendant un petit moment (voir peut_sauter plus bas)
	temps_memoire_saut -= delta
	if Input.is_action_just_pressed("ui_accept"):
		temps_memoire_saut = MEMOIRE_DU_SAUT

	# Ce que fait Gilbert dépend de son état
	match etat:
		"normal": etat_normal()
		"dash": etat_dash()
		"glissade": etat_glissade()
		"roulade": etat_roulade()
		"coup_de_pied": etat_coup_de_pied()
		"boire": etat_boire()
		"touche": etat_touche()
		"tombe_du_poney": etat_tombe_du_poney()
		"mort": velocity.x = 0

	var etait_en_lair = not is_on_floor()   # on le note AVANT de bouger...
	move_and_slide()   # Godot déplace Gilbert selon "velocity", en tenant compte des murs et du sol
	if etait_en_lair and is_on_floor():
		Sons.jouer("atterrissage")          # ...pour savoir s'il vient de retomber par terre
	mettre_a_jour_apparence()


# Pour changer d'état, on passe toujours par ici : ça remet aussi le chrono de l'état à zéro
func changer_etat(nouvel_etat):
	etat = nouvel_etat
	temps_dans_etat = 0.0


# =========================================================================
# 4. LES ÉTATS
# =========================================================================

# Normal : Gilbert court, saute, tire, et peut lancer une action spéciale
func etat_normal():
	# À cheval, Gilbert va plus vite
	# (avec le bonus du tonneau aussi : il court aussi vite que son poney)
	var vitesse = VITESSE
	if a_cheval or temps_bonus > 0:
		vitesse = VITESSE_A_CHEVAL

	# Courir à gauche ou à droite
	# (sauf pendant un saut avec élan : là, Gilbert garde la vitesse du dash jusqu'à l'atterrissage)
	var direction = Input.get_axis("ui_left", "ui_right")
	if not saut_avec_elan:
		if direction != 0:
			velocity.x = direction * vitesse
		else:
			velocity.x = move_toward(velocity.x, 0, vitesse / 2)   # on lâche : il freine (en 2 images)

	# Sauter
	if peut_sauter():
		sauter()
		Sons.jouer("saut")

	gerer_tir()

	# Les actions spéciales (une seule à la fois : "elif" = "sinon, si...")
	if Input.is_action_just_pressed("dash") and attente_esquive <= 0 and (is_on_floor() or peut_dasher_en_lair):
		changer_etat("dash")
		Sons.jouer("dash")
		direction_action = direction_choisie()
		attente_esquive = ATTENTE_ENTRE_ESQUIVES
		if not is_on_floor():
			peut_dasher_en_lair = false  # le dash en l'air est utilisé

	# Glissade et roulade. Avec le poney, c'est la catastrophe : Gilbert tombe en arrière !
	elif Input.is_action_just_pressed("slide") and is_on_floor():
		if mon_poney != null:
			tomber_du_poney()
		else:
			changer_etat("glissade")
			Sons.jouer("glissade")
			direction_action = direction_choisie()
			se_baisser(true)

	elif Input.is_action_just_pressed("roll") and is_on_floor() and attente_esquive <= 0:
		if mon_poney != null:
			tomber_du_poney()
		else:
			changer_etat("roulade")
			Sons.jouer("roulade")
			direction_action = direction_choisie()
			attente_esquive = ATTENTE_ENTRE_ESQUIVES
			se_baisser(true)

	# Descendre du poney (touche X) : Gilbert l'abandonne là où il est
	elif Input.is_action_just_pressed("descendre_poney") and mon_poney != null and is_on_floor():
		descendre_du_poney()

	# Le "swap" (touche R) : Gilbert passe du dos du poney... à porter le poney sur sa tête !
	elif Input.is_action_just_pressed("swap_poney") and mon_poney != null:
		echanger_avec_le_poney()

	elif Input.is_action_just_pressed("front_kick"):
		changer_etat("coup_de_pied")
		donner_coup_de_pied()

	elif Input.is_action_just_pressed("drink") and bouteilles > 0 and vie < VIE_MAX and is_on_floor():
		changer_etat("boire")
		Sons.jouer("boire")


# Dash : une poussée très rapide, même en l'air
func etat_dash():
	velocity = Vector2(direction_action * VITESSE_DASH, 0)
	gerer_tir()

	# Dash + saut : Gilbert saute en gardant la vitesse du dash, il va beaucoup plus loin !
	if peut_sauter():
		sauter()
		saut_avec_elan = true
		Sons.jouer("saut_avec_elan", "saut")   # s'il n'y a pas de son spécial, on joue le saut normal
		changer_etat("normal")

	elif temps_dans_etat >= DUREE_DASH:
		changer_etat("normal")


# Glissade : Gilbert se couche et glisse. Il peut tirer en même temps !
func etat_glissade():
	velocity.x = direction_action * VITESSE_GLISSADE
	gerer_tir()

	# Les ennemis percutés sont repoussés (et blessés)
	for corps in $ZoneGlissade.get_overlapping_bodies():
		if corps.has_method("recevoir_glissade"):
			corps.recevoir_glissade(DEGATS_GLISSADE, Vector2(direction_action * POUSSEE_GLISSADE.x, POUSSEE_GLISSADE.y))

	# À la fin, on se relève... sauf si on est encore sous un plafond
	if temps_dans_etat >= DUREE_GLISSADE and peut_se_relever():
		se_baisser(false)
		changer_etat("normal")


# Roulade : comme la glissade, mais Gilbert est invincible et ne tire pas
func etat_roulade():
	velocity.x = direction_action * VITESSE_ROULADE
	if temps_dans_etat >= DUREE_ROULADE and peut_se_relever():
		se_baisser(false)
		changer_etat("normal")


# Coup de pied : au sol, Gilbert s'arrête pour frapper.
# En l'air (air kick), on ne touche pas à sa vitesse : il garde sa trajectoire.
func etat_coup_de_pied():
	if is_on_floor():
		velocity.x = move_toward(velocity.x, 0, VITESSE / 2)
	if temps_dans_etat >= DUREE_COUP_DE_PIED:
		changer_etat("normal")


# Boire : Gilbert s'arrête pour boire, et récupère de la vie à la fin
func etat_boire():
	velocity.x = 0
	if temps_dans_etat >= DUREE_BOIRE:
		bouteilles -= 1
		vie = min(vie + SOIN_WHISKY, VIE_MAX)
		Sons.jouer("aura_remontee")   # il se sent de nouveau stylé
		changer_etat("normal")


# Tombé du poney : Gilbert est sur le dos, on ne le contrôle plus pendant un moment
func etat_tombe_du_poney():
	if is_on_floor():
		velocity.x = move_toward(velocity.x, 0, 20)   # il glisse un peu sur le dos, puis s'arrête
	if temps_dans_etat >= DUREE_CHUTE_DU_PONEY and is_on_floor():
		changer_etat("normal")


# Touché : Gilbert est sonné, on ne le contrôle plus pendant un court instant
func etat_touche():
	if temps_dans_etat >= DUREE_TOUCHE:
		se_baisser(false)
		changer_etat("normal")


# =========================================================================
# 5. LES ACTIONS
# =========================================================================

# Le sens des touches, ou devant (droite) si on n'appuie sur rien
func direction_choisie():
	if Input.get_axis("ui_left", "ui_right") < 0:
		return -1
	return 1


# Gilbert peut sauter si on a appuyé sur Espace il y a très peu de temps (la "mémoire du saut")
# ET s'il touche le sol, ou s'il vient juste de quitter le bord (le "délai après le bord").
# Ces deux petites aides rendent les sauts beaucoup plus faciles à réussir.
func peut_sauter():
	var a_appuye_sur_saut = temps_memoire_saut > 0
	var presque_au_sol = temps_depuis_le_sol <= DELAI_APRES_LE_BORD
	return a_appuye_sur_saut and presque_au_sol


# Le saut lui-même : Gilbert part vers le haut
func sauter():
	velocity.y = VITESSE_SAUT
	temps_memoire_saut = 0.0                 # l'appui sur Espace est utilisé : on l'oublie
	temps_depuis_le_sol = DELAI_APRES_LE_BORD + 1.0   # pour ne pas pouvoir re-sauter en l'air juste après


# Clic gauche = tirer devant (à droite), clic droit = tirer derrière (à gauche)
# On peut rester appuyé : Gilbert tire une balle toutes les 0,5 seconde
func gerer_tir():
	if attente_tir > 0:
		return  # le pistolet n'est pas encore prêt

	if Input.is_action_pressed("shoot_forward"):
		if poney_sur_la_tete:
			faire_cracher_le_feu()   # le poney sur la tête remplace le revolver de devant
		elif temps_rechargement <= 0:
			tirer(1, $CanonDevant)
	elif Input.is_action_pressed("shoot_backward") and temps_rechargement <= 0:
		tirer(-1, $CanonDerriere)
	# (pendant le rechargement, le revolver ne tire pas, mais le feu du poney marche toujours)


# Fait apparaître une balle au bout du canon choisi
func tirer(direction, canon):
	attente_tir = ATTENTE_ENTRE_TIRS
	balles_dans_barillet -= 1
	if balles_dans_barillet <= 0:
		commencer_rechargement()   # le barillet est vide : Gilbert recharge tout seul
	var balle = BALLE.instantiate()
	balle.direction = direction
	# Avec le bonus du tonneau : une super balle, énorme, rapide, qui tue en un coup
	if temps_bonus > 0:
		balle.vitesse = VITESSE_SUPER_BALLE
		balle.degats = DEGATS_SUPER_BALLE
		balle.scale = Vector2(TAILLE_SUPER_BALLE, TAILLE_SUPER_BALLE)
	get_tree().current_scene.add_child(balle)
	balle.global_position = canon.global_position
	$Camera2D.secouer(2.0, 8.0)   # toute petite secousse
	afficher_onomatopee("PAN !", canon.global_position + Vector2(-20, -50))

	# Tir derrière : il tend le bras vers l'arrière et tire à l'aveuglette
	if direction == 1:
		Sons.jouer("tir")
	else:
		Sons.jouer("tir_derriere", "tir")   # s'il n'y a pas de son spécial, on joue le tir normal
		temps_bras_arriere = ATTENTE_ENTRE_TIRS + 0.1   # un peu plus que l'attente : le bras reste tendu si on tire en continu


# À chaque image : le rechargement avance. On peut aussi recharger quand on veut avec la touche T.
func gerer_rechargement(delta):
	# Touche T : recharger à la main (inutile si le barillet est déjà plein)
	if Input.is_action_just_pressed("recharger") and etat != "mort" and balles_dans_barillet < TAILLE_BARILLET:
		commencer_rechargement()

	if temps_rechargement <= 0:
		return   # pas de rechargement en cours
	temps_rechargement -= delta
	if temps_rechargement <= 0:
		balles_dans_barillet = TAILLE_BARILLET   # c'est fini : les 6 balles sont de retour


# Gilbert commence à remettre des balles dans son barillet
func commencer_rechargement():
	if temps_rechargement > 0:
		return   # il est déjà en train de recharger
	temps_rechargement = DUREE_RECHARGEMENT
	Sons.jouer("rechargement")   # (s'il n'y a pas de fichier, on n'entend rien)
	afficher_onomatopee("CLIC CLIC...", global_position + Vector2(-40, -90))


# Le poney sur la tête crache du feu et brûle les ennemis devant lui
func faire_cracher_le_feu():
	attente_tir = ATTENTE_ENTRE_TIRS   # même rythme que le revolver
	var degats = DEGATS_FEU
	if temps_bonus > 0:
		degats = DEGATS_SUPER_BALLE    # avec le bonus du tonneau, le feu aussi tue en un coup
	mon_poney.bruler_les_ennemis(degats)
	# (pas de Sons.jouer ici : le son du feu est joué en continu par le poney, voir cracher_du_feu dans poney.gd)
	$Camera2D.secouer(2.0, 8.0)        # toute petite secousse, comme un tir
	afficher_onomatopee("FWOOSH !", mon_poney.global_position + Vector2(120, -40))


# Affiche un mot façon bande dessinée ("PAN !", "PAF !") à un endroit
func afficher_onomatopee(mot, endroit):
	var bulle = ONOMATOPEE.instantiate()
	bulle.text = mot
	get_tree().current_scene.add_child(bulle)
	bulle.global_position = endroit


# Le coup de pied repousse et assomme tous les ennemis dans la zone devant Gilbert
func donner_coup_de_pied():
	var a_touche_quelquun = false
	for corps in $ZoneCoupDePied.get_overlapping_bodies():
		if corps.has_method("recevoir_coup_de_pied"):
			corps.recevoir_coup_de_pied(POUSSEE_COUP_DE_PIED)
			$Camera2D.secouer(8.0, 30.0)   # secousse moyenne
			afficher_onomatopee("PAF !", corps.global_position + Vector2(-30, -80))
			a_touche_quelquun = true

	# Un seul son, même s'il touche plusieurs bandits d'un coup
	if a_touche_quelquun:
		Sons.jouer("coup_de_pied")
	else:
		Sons.jouer("coup_de_pied_rate")   # il a frappé dans le vide : la honte


# Appelée par une bouteille quand Gilbert passe dessus
func ramasser_bouteille():
	bouteilles += 1
	Sons.jouer("bouteille")


# Appelée par un tonneau de whisky quand Gilbert passe dessus : le bonus commence !
func ramasser_tonneau():
	# Le bonus dure exactement le temps de la musique du bonus (si elle existe)
	var musique = Sons.trouver_son("musique_bonus")
	if musique != null:
		temps_bonus = musique.get_length()
	else:
		temps_bonus = DUREE_BONUS_SI_PAS_DE_MUSIQUE

	# On retient la musique d'avant pour la remettre à la fin
	# (sauf si on avait déjà un bonus : alors on garde celle d'avant le premier bonus)
	if Sons.musique_en_cours != "musique_bonus":
		musique_avant_bonus = Sons.musique_en_cours
	Sons.jouer("tonneau")
	Sons.changer_musique("")              # on coupe d'abord, pour que la musique du bonus reparte du début
	Sons.changer_musique("musique_bonus")


# À chaque image : le chrono du bonus descend. Quand il arrive à 0, le bonus est fini.
func compter_le_bonus(delta):
	if temps_bonus <= 0:
		return   # pas de bonus en ce moment
	temps_bonus -= delta
	if temps_bonus <= 0:
		Sons.changer_musique(musique_avant_bonus)   # retour à la musique normale


# =========================================================================
# LE BONUS GÉANT
# =========================================================================

# Appelée par la boîte XXL quand Gilbert passe dessus : il devient immense !
func ramasser_bonus_geant():
	# Le bonus dure exactement le temps de sa musique (si elle existe)
	var musique = Sons.trouver_son("musique_geant")
	if musique != null:
		temps_geant = musique.get_length()
	else:
		temps_geant = DUREE_GEANT_SI_PAS_DE_MUSIQUE

	# On retient la musique d'avant pour la remettre à la fin
	if Sons.musique_en_cours != "musique_geant":
		musique_avant_geant = Sons.musique_en_cours
	Sons.jouer("geant")
	Sons.changer_musique("")              # on coupe d'abord, pour que la musique reparte du début
	Sons.changer_musique("musique_geant")

	creer_zone_geant()
	$Camera2D.zoomer_vers(ZOOM_GEANT)     # la caméra recule
	$Camera2D.secouer(15.0, 20.0)         # BOUM, il grandit


# Fabrique la grande zone qui écrase tout, si elle n'existe pas encore.
# Elle est un peu plus large que Gilbert géant : comme ça, les murs sont cassés
# AVANT qu'il ne se cogne dedans.
func creer_zone_geant():
	if zone_geant != null:
		return   # déjà fabriquée
	zone_geant = Area2D.new()
	zone_geant.collision_layer = 0   # personne ne la "voit"...
	zone_geant.collision_mask = 1 + 4   # ...mais elle voit le Monde (1, les murs) et les Ennemis (4)

	var forme = RectangleShape2D.new()
	var hauteur = HAUTEUR_GILBERT * TAILLE_GEANT
	forme.size = Vector2(hauteur + 100, hauteur)   # 100 = la marge devant et derrière lui
	var collision = CollisionShape2D.new()
	collision.shape = forme
	# Gilbert géant a toujours les pieds au même endroit : la zone monte au-dessus de ses pieds
	collision.position = Vector2(0, HAUTEUR_GILBERT / 2.0 - hauteur / 2.0)
	zone_geant.add_child(collision)
	add_child(zone_geant)


# À chaque image : le chrono du bonus géant descend, et Gilbert écrase tout ce qu'il touche
func compter_le_geant(delta):
	if temps_geant <= 0:
		return   # il n'est pas géant en ce moment
	temps_geant -= delta
	ecraser_tout()
	if temps_geant <= 0:
		# Fin du bonus : il redevient petit
		Sons.changer_musique(musique_avant_geant)
		$Camera2D.zoomer_vers(1.0)


# Tout ce qui est dans la grande zone est écrasé (les ennemis) ou cassé (les murs)
func ecraser_tout():
	for corps in zone_geant.get_overlapping_bodies():
		if corps.is_in_group("MurCassable"):
			# Un mur sous lequel il fallait glisser : CRAC, il n'existe plus
			afficher_onomatopee("CRAC !", corps.global_position + Vector2(0, 300))
			Sons.jouer("mur_casse")
			$Camera2D.secouer(12.0, 30.0)
			corps.queue_free()
		elif corps != self and corps.has_method("prendre_degats"):
			# Un ennemi : il est écrasé comme une crêpe
			afficher_onomatopee("SPLATCH !", corps.global_position + Vector2(-40, -80))
			Sons.jouer("ecrase")
			corps.prendre_degats(DEGATS_ECRASEMENT, Vector2(0, -300))


# Appelée par El Salvador Destructor quand Gilbert le touche.
# "poney" = le poney qui appelle : Gilbert le retient pour pouvoir lui parler ensuite.
func monter_sur_poney(poney):
	mon_poney = poney
	a_cheval = true
	poney_sur_la_tete = false
	Sons.jouer("poney")
	if temps_bonus > 0:
		musique_avant_bonus = "musique_poney"   # le bonus continue : la musique du poney attendra la fin
	else:
		Sons.changer_musique("musique_poney")   # (s'il n'y a pas de fichier, la musique s'arrête juste)
	point_de_depart = global_position   # s'il tombe dans le vide, il revient ici, sur son poney
	changer_hauteur_canons(HAUTEUR_CANON_A_CHEVAL)


# Roulade ou glissade à cheval : Gilbert tombe en arrière,
# et le poney continue tout seul dans la même direction (il l'attendra plus loin)
func tomber_du_poney():
	var direction = direction_choisie()
	mon_poney.partir_tout_seul(direction)
	lacher_le_poney()
	changer_etat("tombe_du_poney")
	# Il part en arrière (à l'opposé du poney) et un peu en l'air
	velocity = Vector2(-direction * POUSSEE_CHUTE_DU_PONEY.x, POUSSEE_CHUTE_DU_PONEY.y)
	Sons.jouer("chute_du_poney", "aie")   # pas de son spécial ? on joue le "aïe" normal
	$Camera2D.secouer(8.0, 30.0)
	afficher_onomatopee("BOUM !", global_position + Vector2(-30, -80))


# Touche X : Gilbert descend et laisse son poney là (il peut revenir le chercher)
func descendre_du_poney():
	mon_poney.etre_abandonne()
	lacher_le_poney()


# Touche R : sur le dos du poney <-> poney sur la tête
func echanger_avec_le_poney():
	mon_poney.changer_de_place()
	poney_sur_la_tete = not poney_sur_la_tete   # "not" = l'inverse : vrai devient faux, faux devient vrai
	a_cheval = not poney_sur_la_tete            # il ne peut pas être dessus ET le porter
	if a_cheval:
		changer_hauteur_canons(HAUTEUR_CANON_A_CHEVAL)
	else:
		changer_hauteur_canons(HAUTEUR_CANON_A_PIED)
	Sons.jouer("swap_poney", "poney")   # pas de son spécial ? on rejoue le "Yeehaw"


# Gilbert n'a plus de poney (il est tombé ou il l'a abandonné)
func lacher_le_poney():
	mon_poney = null
	a_cheval = false
	poney_sur_la_tete = false
	changer_hauteur_canons(HAUTEUR_CANON_A_PIED)


# Les balles partent de plus haut quand Gilbert est assis sur la selle
func changer_hauteur_canons(hauteur):
	$CanonDevant.position.y = hauteur
	$CanonDerriere.position.y = hauteur


# Baissé (glissade, roulade) = petite hitbox, pour passer sous les obstacles
func se_baisser(baisse):
	# set_deferred = on change la collision à la fin de la frame, pas en plein calcul
	$HitboxDebout.set_deferred("disabled", baisse)
	$HitboxBaissee.set_deferred("disabled", not baisse)


# On peut se relever s'il n'y a rien dans la zone au-dessus de la tête
func peut_se_relever():
	return not $ZoneTete.has_overlapping_bodies()


# =========================================================================
# 6. LA VIE
# =========================================================================

# Appelée par les ennemis quand ils touchent Gilbert.
# "son" (pas obligatoire) = le bruit qu'il fait : "aie" par défaut, le cactus envoie "aie_cactus".
func prendre_degats(degats, poussee, son = "aie"):
	if etat == "mort" or etat == "roulade" or temps_invincible > 0 or temps_bonus > 0 or temps_geant > 0:
		return  # pas de dégâts ! (le bonus du tonneau rend invincible)

	vie -= degats
	$Camera2D.secouer(12.0, 40.0)   # grosse secousse
	if vie > 0:
		Sons.jouer(son, "aie")   # (s'il meurt, c'est le son de la mort qui joue à la place)
	if vie <= 0:
		mourir()
	else:
		temps_invincible = DUREE_INVINCIBLE
		velocity = poussee
		changer_etat("touche")


# Appelée par le Vide quand Gilbert tombe dedans
func tomber_dans_le_vide():
	if etat == "mort":
		return

	vie -= DEGATS_CHUTE
	Sons.jouer("chute")
	if vie <= 0:
		mourir()
	else:
		# Retour au point de départ
		global_position = point_de_depart
		velocity = Vector2.ZERO
		temps_invincible = DUREE_INVINCIBLE
		se_baisser(false)
		changer_etat("normal")


func mourir():
	vie = 0
	changer_etat("mort")
	Sons.jouer_musique_de_mort()   # elle joue jusqu'à ce qu'il réapparaisse, puis s'efface doucement
	# "await" = on attend ici sans bloquer le jeu (false = le chrono s'arrête pendant la pause)...
	var duree_du_son_de_mort = Sons.FIN_MUSIQUE_MORT - Sons.DEBUT_MUSIQUE_MORT   # 7 - 2,5 = 4,5 s : il réapparaît pile à la fin du fondu
	await get_tree().create_timer(duree_du_son_de_mort, false).timeout
	get_tree().reload_current_scene()   # ...puis on recommence le niveau


# =========================================================================
# 7. L'APPARENCE (en attendant les vrais sprites)
# On ne touche qu'au nœud "Apparence" (le dessin) : la collision, elle, ne bouge pas.
# =========================================================================

func mettre_a_jour_apparence():
	# Écrasé quand il glisse
	if etat == "glissade":
		$Apparence.scale = Vector2(1.2, 0.5)
		$Apparence.position.y = 16
		$Apparence.rotation_degrees = 0

	# Roulé en boule qui tourne pendant la roulade
	elif etat == "roulade":
		$Apparence.scale = Vector2(0.5, 0.5)
		$Apparence.position.y = 16
		$Apparence.rotation_degrees += direction_action * 17  # il tourne un peu à chaque image

	# Normal
	else:
		$Apparence.scale = Vector2(1, 1)
		$Apparence.position.y = 0
		$Apparence.rotation_degrees = 0
		if a_cheval:
			$Apparence.position.y = -28  # assis sur le dos du poney

	# Allongé quand il est mort
	if etat == "mort":
		$Apparence.rotation_degrees = -90

	# Tombé en arrière, sur le dos (la tête part vers l'arrière, donc vers la gauche)
	if etat == "tombe_du_poney":
		$Apparence.rotation_degrees = -80

	# Le poney sur la tête crache du feu tant qu'on reste appuyé sur le tir de devant
	if poney_sur_la_tete:
		var crache = Input.is_action_pressed("shoot_forward") and (etat == "normal" or etat == "dash")
		mon_poney.cracher_du_feu(crache)

	# Géant : tout le dessin est agrandi. On le remonte pour que ses pieds restent par terre
	# (sinon il grandirait autant vers le bas que vers le haut, et s'enfoncerait dans le sol)
	if temps_geant > 0:
		$Apparence.scale *= TAILLE_GEANT
		$Apparence.position.y = $Apparence.position.y * TAILLE_GEANT - (TAILLE_GEANT - 1) * HAUTEUR_GILBERT / 2.0

	# Tout doré pendant le bonus du tonneau
	if temps_bonus > 0:
		$Apparence.modulate = COULEUR_BONUS
	else:
		$Apparence.modulate = Color.WHITE

	# À moitié transparent quand il est invincible (après un coup)
	if temps_invincible > 0:
		$Apparence.modulate.a = 0.5
	else:
		$Apparence.modulate.a = 1.0

	# "visible = (condition)" : visible si la condition est vraie, caché sinon.
	# Le bras tendu vers l'arrière remplace le pistolet de devant
	$Apparence/BrasArriere.visible = temps_bras_arriere > 0
	$Apparence/Pistolet.visible = not $Apparence/BrasArriere.visible

	# La bouteille et la botte n'apparaissent que pendant leur action
	$Apparence/Bouteille.visible = (etat == "boire")
	$ZoneCoupDePied/Botte.visible = (etat == "coup_de_pied")
