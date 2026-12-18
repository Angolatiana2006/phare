extends Lieu
const FOND = preload("res://assets/images/backgrounds/foret.png")
const RONCES_IMG = preload("res://assets/images/objects/ronces.png")
const LUCIOLE = preload("res://assets/images/effects/luciole.png")
const LUEUR = preload("res://assets/images/effects/lueur.png")
## Étape 3 : le sentier forestier. Les barrières invisibles suivent le chemin dessiné.

const MINIJEU := "res://scenes/minijeux/minijeu_runner.tscn"
const PHARE := "res://scenes/lieux/phare.tscn"

# Axe central du sentier, du point de départ jusqu'à la sortie vers le phare.
const CHEMIN := [
	Vector2(560, 660),
	Vector2(625, 555),
	Vector2(735, 475),
	Vector2(755, 370),
	Vector2(810, 265),
	Vector2(890, 150)
]
const DEMI_LARGEUR := 112.0
const EPAISSEUR_MUR := 42.0

# Ronces placées sur le sentier : elles restent les seuls dangers de cette zone.
const RONCES := [
	Rect2(600, 535, 42, 42),
	Rect2(735, 390, 42, 42),
	Rect2(805, 245, 42, 42)
]


func _construire() -> void:
	# Deux barrières suivent les bords du chemin. Elles ne bloquent plus le départ.
	for i in range(CHEMIN.size() - 1):
		var a: Vector2 = CHEMIN[i]
		var b: Vector2 = CHEMIN[i + 1]
		var direction := (b - a).normalized()
		var normale := Vector2(-direction.y, direction.x)
		_mur_segment(a + normale * DEMI_LARGEUR, b + normale * DEMI_LARGEUR)
		_mur_segment(a - normale * DEMI_LARGEUR, b - normale * DEMI_LARGEUR)

	for ronce in RONCES:
		zone(ronce, _piquer)

	# Retour vers la carte, conservé.
	zone(Rect2(30, 580, 60, 100), func():
		if not Dialogue.actif:
			Transition.aller_vers("res://scenes/carte.tscn"))

	# La sortie se trouve exactement au bout du sentier illustré.
	zone(Rect2(845, 105, 105, 105), _bout_du_chemin)


func _mur_segment(a: Vector2, b: Vector2) -> void:
	var corps := StaticBody2D.new()
	var forme := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	var longueur := a.distance_to(b)
	rectangle.size = Vector2(longueur + EPAISSEUR_MUR, EPAISSEUR_MUR)
	forme.shape = rectangle
	corps.add_child(forme)
	corps.position = (a + b) * 0.5
	corps.rotation = (b - a).angle()
	add_child(corps)


func _piquer() -> void:
	# Retour sensoriel (visuel et sonore uniquement).
	Effets.particules("feuilles", $Joueur.global_position)
	Effets.secousse(0.55)
	Effets.douleur(0.6)
	AudioManager.jouer("choc")
	$Joueur.position = $Depart.position
	Dialogue.dire("Corentin", "Aïe, des ronces ! Je dois faire attention.")


func _bout_du_chemin() -> void:
	if GameState.a_drapeau("runner_termine"):
		Transition.aller_vers(PHARE)
	else:
		lancer_minijeu(MINIJEU, "runner", PHARE)


func _objectif() -> String:
	return "Suis le sentier jusqu'au phare. Attention aux ronces !"


func _draw() -> void:
	draw_texture(FOND, Vector2.ZERO)
	var t := Time.get_ticks_msec() / 1000.0
	# Lucioles lentes et discrètes : elles accompagnent le joueur sans gêner la vue.
	for i in 6:
		var x := 440.0 + float((i * 137) % 620) + sin(t * 0.65 + i) * 10.0
		var y := 210.0 + float((i * 79) % 340) + cos(t * 0.8 + i) * 8.0
		var eclat := 0.6 + 0.4 * sin(t * 2.3 + i * 1.7)
		draw_texture_rect(LUEUR, Rect2(x - 18, y - 18, 36, 36), false, Color(1.0, 0.83, 0.45, 0.25 * eclat))
		draw_texture_rect(LUCIOLE, Rect2(x - 5, y - 5, 10, 10), false, Color(1, 1, 1, eclat))

	# Les ronces rouges sont dessinées sur leurs zones de collision réelles.
	for position_ronce: Vector2 in [Vector2(621, 556), Vector2(756, 411), Vector2(826, 266)]:
		_dessiner_ronces(position_ronce)

	ecrire("Vers le phare", Vector2(1175, 190), 18)


func _dessiner_ronces(centre: Vector2) -> void:
	draw_texture(RONCES_IMG, centre - Vector2(36, 30))
	ecrire("← Carte", Vector2(90, 545), 20)


## Rafraîchit l'affichage à chaque image (lumières et reflets animés). Aucune logique de jeu.
func _process(_delta: float) -> void:
	queue_redraw()
