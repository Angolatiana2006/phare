extends Minijeu
## Minijeu 3 : runner en vue latérale. Le décor défile, Corentin saute.

const DISTANCE := 16000.0
const VITESSE_DEPART := 330.0
const VITESSE_FIN := 580.0
const SOL := 500.0
const X_JOUEUR := 260.0
const IMPULSION := 820.0
const GRAVITE := 2200.0
const INVULNERABILITE := 1.5
## Obstacles [type, largeur, hauteur]. Tous se franchissent d'un saut.
const TYPES := [["racine", 80.0, 32.0], ["rocher", 60.0, 58.0], ["tronc", 72.0, 66.0], ["branche", 56.0, 82.0]]

var vies := 3
var distance := 0.0
var hauteur := 0.0
var _vitesse_saut := 0.0
var _saut_demande := 0.0
var _invulnerable := 0.0
## Chaque obstacle : { "x" (position sur le parcours), "type", "l", "h" }
var obstacles: Array = []


func _ready() -> void:
	_generer()
	presenter("La course dans la forêt", "Corentin court tout seul. Saute par-dessus les obstacles.\n\n"
			+ "Flèche HAUT pour sauter (ou Espace).\n"
			+ "Tu as 3 vies. Atteins l'entrée du phare !")


## Les écarts grandissent avec la vitesse : il reste toujours le temps de réagir.
func _generer() -> void:
	var x := 900.0
	while x < DISTANCE - 700.0:
		var t: Array = TYPES[randi() % TYPES.size()]
		obstacles.append({"x": x, "type": t[0], "l": t[1], "h": t[2]})
		x += vitesse_a(x) * randf_range(1.15, 1.7)


func vitesse_a(d: float) -> float:
	return lerpf(VITESSE_DEPART, VITESSE_FIN, clampf(d / DISTANCE, 0.0, 1.0))


func _unhandled_input(event: InputEvent) -> void:
	if en_jeu and event.is_action_pressed("sauter"):
		# Mémorisé un court instant si on appuie juste avant d'atterrir.
		_saut_demande = 0.12


func _physics_process(delta: float) -> void:
	if en_jeu:
		distance += vitesse_a(distance) * delta
		_invulnerable = maxf(0.0, _invulnerable - delta)
		if _saut_demande > 0.0 and hauteur <= 0.0:
			_vitesse_saut = IMPULSION
			_saut_demande = 0.0
		_saut_demande = maxf(0.0, _saut_demande - delta)
		_vitesse_saut -= GRAVITE * delta
		hauteur = maxf(0.0, hauteur + _vitesse_saut * delta)
		if hauteur <= 0.0:
			_vitesse_saut = 0.0
		_verifier_chocs()
		if en_jeu and distance >= DISTANCE:
			terminer(true, vies)
	queue_redraw()


func _verifier_chocs() -> void:
	if _invulnerable > 0.0:
		return
	for o in obstacles:
		var ecart: float = o["x"] - distance
		if absf(ecart) < o["l"] / 2.0 + 14.0 and hauteur < o["h"] - 8.0:
			vies -= 1
			_invulnerable = INVULNERABILITE
			# Position sûre : sol dégagé devant le joueur, progression conservée.
			hauteur = 0.0
			_vitesse_saut = 0.0
			var limite := distance + vitesse_a(distance) * INVULNERABILITE
			obstacles = obstacles.filter(func(a): return a["x"] < distance - 100.0 or a["x"] > limite)
			if vies <= 0:
				terminer(false, int(100.0 * distance / DISTANCE), "Plus de vies. Le score indique le % parcouru.")
			return


func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color("1B2B22"))
	for i in 12:
		var x := fposmod(i * 150.0 - distance * 0.4, 1800.0) - 200.0
		draw_rect(Rect2(x, 230, 34, SOL - 230), Color("2A3B2A"))
		draw_circle(Vector2(x + 17, 230), 76, Color("22422A"))
	draw_rect(Rect2(0, SOL, 1280, 720 - SOL), Color("4A3A28"))
	for i in 16:
		var x := fposmod(i * 90.0 - distance, 1440.0) - 80.0
		draw_line(Vector2(x, SOL + 40), Vector2(x + 40, SOL + 40), Color("6B5535"), 6.0)
	for o in obstacles:
		var x: float = X_JOUEUR + o["x"] - distance
		if x > -100.0 and x < 1380.0:
			_dessiner_obstacle(o, x)
	# Entrée du phare.
	var arrivee := X_JOUEUR + DISTANCE - distance
	if arrivee < 1400.0:
		draw_rect(Rect2(arrivee, 140, 130, SOL - 140), Color("C9CACD"))
		draw_rect(Rect2(arrivee + 35, SOL - 100, 60, 100), Color("3E2817"))
		ecrire("Phare", Vector2(arrivee + 65, 120), 28)
	if _invulnerable <= 0.0 or int(_invulnerable * 10.0) % 2 == 0:
		var centre := Vector2(X_JOUEUR, SOL - 20 - hauteur)
		draw_circle(centre, 20, Color("76B729"))
		draw_circle(centre + Vector2(8, -5), 3, ENCRE)
		var pas := sin(distance * 0.06) * 9.0
		draw_line(centre + Vector2(-8, 16), centre + Vector2(-8 + pas, 20), ENCRE, 6.0)
		draw_line(centre + Vector2(8, 16), centre + Vector2(8 - pas, 20), ENCRE, 6.0)
	ecrire("Vies : " + "● ".repeat(vies) + "○ ".repeat(3 - vies), Vector2(170, 55), 30, Color("FF8B7E"))
	ecrire("Vitesse : niveau %d" % (1 + int(4.0 * minf(distance / DISTANCE, 0.99))), Vector2(1090, 55), 28)
	barre(Rect2(340, 90, 600, 26), distance / DISTANCE, Color("F5D76E"))
	ecrire("Progression vers le phare : %d %%" % int(100.0 * minf(distance / DISTANCE, 1.0)), Vector2(640, 60), 22)
	ecrire("↑ (ou Espace) : sauter", Vector2(640, 660), 24)


func _dessiner_obstacle(o: Dictionary, x: float) -> void:
	var l: float = o["l"]
	var h: float = o["h"]
	match o["type"]:
		"racine":
			draw_polyline(PackedVector2Array([Vector2(x - l / 2, SOL), Vector2(x - l / 4, SOL - h), Vector2(x, SOL - 8),
					Vector2(x + l / 4, SOL - h), Vector2(x + l / 2, SOL)]), Color("B08250"), 10.0)
		"rocher":
			draw_colored_polygon(PackedVector2Array([Vector2(x - l / 2, SOL), Vector2(x - l / 4, SOL - h),
					Vector2(x + l / 4, SOL - h + 8), Vector2(x + l / 2, SOL)]), Color("9A9CA3"))
		"tronc":
			draw_rect(Rect2(x - l / 2, SOL - h, l, h), Color("8A5A33"))
			draw_circle(Vector2(x, SOL - h / 2), h / 4.0, Color("C99A63"))
		"branche":
			# Branche basse : elle part d'un piquet, à hauteur de poitrine.
			draw_line(Vector2(x + 18, SOL), Vector2(x + 18, SOL - h), Color("6B4A2B"), 12.0)
			draw_line(Vector2(x + 24, SOL - h + 8), Vector2(x - l / 2, SOL - h + 14), Color("A9743F"), 14.0)
			draw_circle(Vector2(x - l / 2, SOL - h + 8), 11, Color("4F9A3C"))
