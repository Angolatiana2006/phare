extends Minijeu

const Art = preload("res://scripts/art.gd")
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
const CIEL = preload("res://assets/images/environments/runner_ciel.png")
const ARBRES_LOIN = preload("res://assets/images/environments/runner_arbres_loin.png")
const ARBRES_PRES = preload("res://assets/images/environments/runner_arbres_pres.png")
const SOL_IMG = preload("res://assets/images/environments/runner_sol.png")
const PHARE_IMG = preload("res://assets/images/environments/runner_phare.png")
const LUEUR = preload("res://assets/images/effects/lueur.png")
const LUCIOLE = preload("res://assets/images/effects/luciole.png")
const SOUS_BOIS = preload("res://assets/images/environments/runner_sous_bois.png")
const OBSCURITE = preload("res://assets/images/effects/obscurite.png")
## Images des obstacles : leur emprise est la taille de collision, avec 20 px de marge autour.
const OBSTACLES_IMG := {
	"racine": preload("res://assets/images/objects/obstacle_racine.png"),
	"rocher": preload("res://assets/images/objects/obstacle_rocher.png"),
	"tronc": preload("res://assets/images/objects/obstacle_tronc.png"),
	"branche": preload("res://assets/images/objects/obstacle_branche.png"),
}

var vies := 3
var distance := 0.0
var hauteur := 0.0
var _vitesse_saut := 0.0
var _saut_demande := 0.0
var _invulnerable := 0.0
## Chaque obstacle : { "x" (position sur le parcours), "type", "l", "h" }
var obstacles: Array = []
# --- État purement visuel (game feel)
var _en_l_air := false
var _ecrase := -10.0
var _coeur_perdu := -10.0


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
			AudioManager.jouer("jump")
			Effets.particules("poussiere", Vector2(X_JOUEUR, SOL))
			_vitesse_saut = IMPULSION
			_saut_demande = 0.0
		_saut_demande = maxf(0.0, _saut_demande - delta)
		if hauteur <= 0.0 and _saut_demande <= 0.0:
			AudioManager.pas()
		_vitesse_saut -= GRAVITE * delta
		hauteur = maxf(0.0, hauteur + _vitesse_saut * delta)
		if hauteur <= 0.0:
			_vitesse_saut = 0.0
		if _en_l_air and hauteur <= 0.0:
			_atterrir()
		_en_l_air = hauteur > 0.0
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
			AudioManager.jouer("error")
			_retour_choc(o)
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


func _atterrir() -> void:
	_ecrase = Time.get_ticks_msec() / 1000.0
	AudioManager.jouer("atterrissage")
	Effets.particules("poussiere", Vector2(X_JOUEUR, SOL), 10)


## Heurt d'un obstacle : tout le corps du jeu réagit (son, image figée, secousse, éclats, cœur perdu).
func _retour_choc(o: Dictionary) -> void:
	var pos := Vector2(X_JOUEUR + o["x"] - distance, SOL - o["h"] * 0.6)
	AudioManager.jouer("choc")
	Effets.ralenti(0.09)
	Effets.secousse(0.75)
	Effets.douleur(0.75)
	Effets.particules("debris" if o["type"] in ["rocher", "racine"] else "bois", pos)
	Effets.particules("poussiere", Vector2(X_JOUEUR, SOL))
	Effets.texte_flottant(Vector2(X_JOUEUR, SOL - 120), "Aïe !", Color("FF8A7A"))
	_coeur_perdu = Time.get_ticks_msec() / 1000.0


func _draw() -> void:
	draw_texture(CIEL, Vector2.ZERO)
	# Parallaxe : arbres lointains lents, arbres proches plus rapides, sol à la vitesse du joueur.
	_defiler(ARBRES_LOIN, distance * 0.18, 70.0)
	# Rayon lunaire traversant la canopée et lucioles.
	draw_colored_polygon(PackedVector2Array([Vector2(720, 0), Vector2(940, 0),
			Vector2(1120, 500), Vector2(530, 500)]), Color(0.62, 0.75, 0.92, 0.06))
	_defiler(SOUS_BOIS, distance * 0.3, 150.0)
	_defiler(ARBRES_PRES, distance * 0.4, 150.0)
	var t := Time.get_ticks_msec() / 1000.0
	for i in 12:
		var lx := fposmod(float(i * 113) - distance * 0.35, 1240.0) + 20.0
		var ly := 300.0 + float((i * 47) % 180) + sin(t * 1.3 + i) * 6.0
		draw_texture_rect(LUEUR, Rect2(lx - 16, ly - 16, 32, 32), false, Color(0.95, 0.82, 0.42, 0.28))
		draw_texture_rect(LUCIOLE, Rect2(lx - 4, ly - 4, 8, 8), false)
	_defiler(SOL_IMG, distance, SOL - 20.0)
	for o in obstacles:
		var x: float = X_JOUEUR + o["x"] - distance
		if x > -100.0 and x < 1380.0:
			_dessiner_obstacle(o, x)
	# Entrée du phare.
	var arrivee := X_JOUEUR + DISTANCE - distance
	if arrivee < 1400.0:
		draw_texture(PHARE_IMG, Vector2(arrivee, SOL - 400))
		ecrire("Phare", Vector2(arrivee + 65, 120), 28)
	var maintenant := Time.get_ticks_msec() / 1000.0
	var centre := Vector2(X_JOUEUR, SOL - 20 - hauteur)
	if _invulnerable <= 0.0 or int(_invulnerable * 10.0) % 2 == 0:
		# Écrasement à l'atterrissage, étirement en l'air.
		var k := clampf(1.0 - (maintenant - _ecrase) / 0.18, 0.0, 1.0)
		var etire := clampf(absf(_vitesse_saut) / IMPULSION, 0.0, 1.0) * 0.12 if hauteur > 0.0 else 0.0
		var sx := 1.0 + 0.25 * k - etire * 0.5
		var sy := 1.0 - 0.22 * k + etire
		Art.perso(self, centre + Vector2(0, -4), "Corentin", true, 1.0, 1.0, Vector2(sx, sy))
	# --- Obscurité : seul le halo de la lanterne de Corentin éclaire le sentier devant lui.
	var vacille := 1.0 + 0.03 * sin(maintenant * 13.0) + 0.02 * sin(maintenant * 29.0)
	var lumiere := Vector2(X_JOUEUR + 230.0, SOL - 70.0 - hauteur * 0.3)
	draw_set_transform(lumiere, 0.0, Vector2(vacille, vacille))
	draw_texture(OBSCURITE, -OBSCURITE.get_size() / 2.0)
	draw_set_transform(Vector2.ZERO)
	var lanterne := centre + Vector2(13, -6)
	# Flaque de lumière chaude sur le sentier et halo qui enveloppe Corentin.
	draw_texture_rect(LUEUR, Rect2(Vector2(X_JOUEUR + 120, SOL + 10) - Vector2(330, 70) * vacille, Vector2(660, 140) * vacille),
			false, Color(1.0, 0.7, 0.35, 0.28))
	draw_texture_rect(LUEUR, Rect2(lumiere - Vector2(420, 300), Vector2(840, 600)), false, Color(1.0, 0.78, 0.45, 0.10))
	draw_texture_rect(LUEUR, Rect2(lanterne - Vector2(190, 190) * vacille, Vector2(380, 380) * vacille), false,
			Color(1.0, 0.72, 0.32, 0.55))
	draw_texture_rect(LUEUR, Rect2(lanterne - Vector2(12, 12), Vector2(24, 24)), false, Color(1.0, 0.95, 0.7, 0.95))
	# Le phare se devine au loin et sa lumière grandit à mesure qu'on approche.
	var approche := clampf(distance / DISTANCE, 0.0, 1.0)
	var phare_x := minf(X_JOUEUR + DISTANCE - distance + 65.0, 1400.0)
	draw_texture_rect(LUEUR, Rect2(Vector2(phare_x, 180) - Vector2(300, 300) * (0.4 + approche),
			Vector2(600, 600) * (0.4 + approche)), false, Color(1.0, 0.85, 0.5, 0.15 + 0.35 * approche * approche))
	var choc := clampf(1.0 - (maintenant - _coeur_perdu) / 0.5, 0.0, 1.0)
	draw_set_transform(Vector2(170, 55) + Vector2(sin(maintenant * 80.0), 0) * 6.0 * choc, 0.0, Vector2.ONE * (1.0 + 0.35 * choc))
	ecrire("VIES : " + "♥ ".repeat(vies) + "♡ ".repeat(3 - vies), Vector2.ZERO, 30, Color("FF4A3A") if choc > 0.0 else Color("D9534F"))
	draw_set_transform(Vector2.ZERO)
	ecrire("Vitesse : niveau %d" % (1 + int(4.0 * minf(distance / DISTANCE, 0.99))), Vector2(1090, 55), 28)
	barre(Rect2(340, 90, 600, 26), distance / DISTANCE, Color("F4B942"))
	ecrire("Progression vers le phare : %d %%" % int(100.0 * minf(distance / DISTANCE, 1.0)), Vector2(640, 60), 22)
	ecrire("↑  /  ESPACE : SAUTER", Vector2(640, 660), 24, Color("FFF3D7"))


## Dessine une bande raccordable de 1280 px qui défile vers la gauche.
func _defiler(tex: Texture2D, decalage: float, y: float) -> void:
	var x := -fposmod(decalage, 1280.0)
	draw_texture(tex, Vector2(x, y))
	draw_texture(tex, Vector2(x + 1280.0, y))


func _dessiner_obstacle(o: Dictionary, x: float) -> void:
	var l: float = o["l"]
	var h: float = o["h"]
	draw_texture_rect(LUEUR, Rect2(x - l * 0.7, SOL - 8, l * 1.4, 16), false, Color(0, 0, 0, 0.5))
	draw_texture(OBSTACLES_IMG[o["type"]], Vector2(x - l / 2.0 - 20.0, SOL - h - 20.0))
