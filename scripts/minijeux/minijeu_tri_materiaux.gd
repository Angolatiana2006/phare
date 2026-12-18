extends Minijeu
## Minijeu 1 : trier les matériaux. 10 bons classements en 30 s, aucune erreur.

const OBJECTIF := 10
const DUREE := 30.0
## [nom, forme, est un bon matériau]
const TYPES := [["Planche", "planche", true], ["Clous", "clous", true], ["Corde", "corde", true],
		["Feuille", "feuille", false], ["Pierre", "pierre", false], ["Branche pourrie", "branche", false]]
const PANIER_BON := Rect2(90, 440, 360, 200)
const PANIER_MAUVAIS := Rect2(830, 440, 360, 200)

var _score := 0
var _temps := DUREE
## Objet courant (indice 0) suivi des objets à venir.
var _file: Array = []
var _sac: Array = []


func _ready() -> void:
	for i in 4:
		_file.append(_tirer())
	presenter("Réparer le pont", "Range 10 objets dans le bon panier en 30 secondes.\n"
			+ "BONS : planches, clous, cordes.   MAUVAIS : feuilles, pierres, branches pourries.\n"
			+ "Flèche gauche (Q) ou clic à gauche : bons.   Flèche droite (D) ou clic à droite : mauvais.\n"
			+ "Attention : une seule erreur et le défi est perdu !")


## Tirage « sans remise » : tous les types reviennent régulièrement.
func _tirer() -> Array:
	if _sac.is_empty():
		_sac = TYPES.duplicate()
		_sac.shuffle()
	return _sac.pop_back()


func _process(delta: float) -> void:
	if en_jeu:
		_temps -= delta
		if _temps <= 0.0:
			_temps = 0.0
			terminer(false, _score, "Le temps est écoulé.")
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not en_jeu:
		return
	if event.is_action_pressed("gauche"):
		_trier(true)
	elif event.is_action_pressed("droite"):
		_trier(false)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if PANIER_BON.has_point(event.position):
			_trier(true)
		elif PANIER_MAUVAIS.has_point(event.position):
			_trier(false)


func _trier(panier_des_bons: bool) -> void:
	var objet: Array = _file[0]
	if panier_des_bons != objet[2]:
		var bonne := "bon" if objet[2] else "mauvais"
		terminer(false, _score, "Erreur : « %s » est un %s matériau." % [objet[0], bonne])
		return
	_score += 1
	_file.pop_front()
	_file.append(_tirer())
	if _score >= OBJECTIF:
		terminer(true, _score)


func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color("4A4034"))
	ecrire("Temps : %d s" % ceili(_temps), Vector2(180, 55), 32)
	ecrire("Bien classés : %d / %d" % [_score, OBJECTIF], Vector2(1080, 55), 32)
	barre(Rect2(340, 90, 600, 26), float(_score) / OBJECTIF, Color("76B729"))
	ecrire("À trier", Vector2(640, 170), 22)
	draw_circle(Vector2(640, 280), 95, Color("EFE7D2"))
	_dessiner_objet(_file[0][1], Vector2(640, 280), 1.0)
	ecrire(_file[0][0], Vector2(640, 415), 30)
	ecrire("Ensuite :", Vector2(850, 230), 18)
	for i in range(1, _file.size()):
		var p := Vector2(790 + i * 100, 285)
		draw_circle(p, 42, Color("BFB6A0"))
		_dessiner_objet(_file[i][1], p, 0.45)
	draw_rect(PANIER_BON, Color("3E7D45"))
	draw_rect(PANIER_MAUVAIS, Color("9B3B32"))
	ecrire("← BONS matériaux", PANIER_BON.get_center(), 30)
	ecrire("MAUVAIS matériaux →", PANIER_MAUVAIS.get_center(), 30)


func _dessiner_objet(forme: String, c: Vector2, e: float) -> void:
	draw_set_transform(c, 0.0, Vector2(e, e))
	match forme:
		"planche":
			draw_rect(Rect2(-70, -20, 140, 40), Color("A9743F"))
			draw_line(Vector2(-55, -6), Vector2(55, -6), Color("7A4C2A"), 3.0)
			draw_line(Vector2(-40, 8), Vector2(60, 8), Color("7A4C2A"), 3.0)
		"clous":
			for x in [-34.0, 0.0, 34.0]:
				draw_rect(Rect2(x - 12, -48, 24, 10), Color("55575E"))
				draw_colored_polygon(PackedVector2Array([Vector2(x - 6, -38), Vector2(x + 6, -38), Vector2(x, 48)]), Color("77787E"))
		"corde":
			for rayon in [55.0, 38.0, 21.0]:
				draw_arc(Vector2.ZERO, rayon, 0, TAU, 32, Color("B8892F"), 9.0)
		"feuille":
			draw_colored_polygon(PackedVector2Array([Vector2(-62, 0), Vector2(-20, -36), Vector2(34, -26),
					Vector2(64, 0), Vector2(34, 26), Vector2(-20, 36)]), Color("4F9A3C"))
			draw_line(Vector2(-70, 0), Vector2(55, 0), Color("2F6B25"), 4.0)
		"pierre":
			draw_colored_polygon(PackedVector2Array([Vector2(-55, 25), Vector2(-40, -28), Vector2(8, -46),
					Vector2(52, -16), Vector2(48, 32), Vector2(-8, 44)]), Color("8B8C90"))
		"branche":
			draw_line(Vector2(-60, 30), Vector2(55, -30), Color("4A3A2A"), 12.0)
			draw_line(Vector2(-12, 5), Vector2(-25, -38), Color("4A3A2A"), 8.0)
			draw_line(Vector2(18, -11), Vector2(46, 18), Color("4A3A2A"), 7.0)
			draw_circle(Vector2(8, -6), 9, Color("7D8F4E"))
	draw_set_transform(Vector2.ZERO)
