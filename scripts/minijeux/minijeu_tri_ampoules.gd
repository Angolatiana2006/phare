extends Minijeu
## Minijeu 2 : cliquer sur 10 ampoules neuves en 30 s. 3 ampoules abîmées = perdu.
## Les apparitions accélèrent à partir de la 10e seconde.

const OBJECTIF := 10
const ERREURS_MAX := 3
const DUREE := 30.0
const DEBUT_ACCELERATION := 10.0
const INTERVALLE_LENT := 0.9
const INTERVALLE_RAPIDE := 0.35
const DUREE_DE_VIE := 2.8
const RAYON := 46.0

var _bonnes := 0
var _erreurs := 0
var _ecoule := 0.0
var _attente := 0.0
## Chaque ampoule : { "position", "bonne", "age" }
var _ampoules: Array = []


func _ready() -> void:
	presenter("Les ampoules de Margueritte", "Margueritte : « Les bonnes dans le panier, les cassées à la poubelle. »\n\n"
			+ "Clic gauche UNIQUEMENT sur les ampoules neuves (jaunes et entières).\n"
			+ "Objectif : 10 bonnes ampoules en 30 secondes.\n"
			+ "Au bout de 3 ampoules abîmées, c'est perdu.")


## Délai entre deux apparitions selon le temps écoulé.
func intervalle(t: float) -> float:
	var avancee := clampf((t - DEBUT_ACCELERATION) / (DUREE - DEBUT_ACCELERATION), 0.0, 1.0)
	return lerpf(INTERVALLE_LENT, INTERVALLE_RAPIDE, avancee)


func _process(delta: float) -> void:
	if en_jeu:
		_ecoule += delta
		_attente -= delta
		for ampoule in _ampoules:
			ampoule["age"] += delta
		_ampoules = _ampoules.filter(func(a): return a["age"] < DUREE_DE_VIE)
		if _attente <= 0.0:
			_attente = intervalle(_ecoule)
			_faire_apparaitre()
		if _ecoule >= DUREE:
			_ecoule = DUREE
			terminer(false, _bonnes, "Le temps est écoulé.")
	queue_redraw()


func _faire_apparaitre() -> void:
	for essai in 30:
		var p := Vector2(randf_range(80, 1200), randf_range(200, 500))
		if _ampoules.all(func(a): return a["position"].distance_to(p) > RAYON * 2.4):
			_ampoules.append({"position": p, "bonne": randf() < 0.62, "age": 0.0})
			return


func _unhandled_input(event: InputEvent) -> void:
	if not en_jeu or not (event is InputEventMouseButton):
		return
	if not event.pressed or event.button_index != MOUSE_BUTTON_LEFT:
		return
	for i in range(_ampoules.size() - 1, -1, -1):
		if _ampoules[i]["position"].distance_to(event.position) <= RAYON + 8.0:
			var bonne: bool = _ampoules[i]["bonne"]
			_ampoules.remove_at(i)
			if bonne:
				_bonnes += 1
				if _bonnes >= OBJECTIF:
					terminer(true, _bonnes)
			else:
				_erreurs += 1
				if _erreurs >= ERREURS_MAX:
					terminer(false, _bonnes, "3 ampoules abîmées ramassées.")
			return


func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color("3A3550"))
	ecrire("Temps : %d s" % ceili(DUREE - _ecoule), Vector2(160, 55), 32)
	ecrire("Bonnes : %d / %d" % [_bonnes, OBJECTIF], Vector2(640, 55), 32)
	ecrire("Erreurs : %d / %d" % [_erreurs, ERREURS_MAX], Vector2(1100, 55), 32, Color("FF8B7E"))
	barre(Rect2(340, 90, 600, 26), float(_bonnes) / OBJECTIF, Color("F5B700"))
	if _ecoule > DEBUT_ACCELERATION:
		ecrire("Ça s'accélère !", Vector2(640, 150), 22, Color("F5D76E"))
	for ampoule in _ampoules:
		_dessiner_ampoule(ampoule["position"], ampoule["bonne"])
	# Panier (bonnes) et poubelle (abîmées).
	draw_rect(Rect2(170, 600, 220, 90), Color("8A5A33"))
	ecrire("Panier : %d" % _bonnes, Vector2(280, 655), 24)
	draw_rect(Rect2(890, 600, 220, 90), Color("55575E"))
	draw_rect(Rect2(875, 586, 250, 16), Color("77787E"))
	ecrire("Poubelle", Vector2(1000, 655), 24)


func _dessiner_ampoule(p: Vector2, bonne: bool) -> void:
	draw_rect(Rect2(p.x - 16, p.y + 26, 32, 24), Color("9A9CA3"))
	if bonne:
		draw_circle(p, 34, Color("FFE45C"))
		draw_arc(p, 42, 0, TAU, 32, Color(1.0, 0.9, 0.4, 0.5), 4.0)
		draw_polyline(PackedVector2Array([p + Vector2(-10, 24), p + Vector2(-8, -6), p + Vector2(0, 4),
				p + Vector2(8, -6), p + Vector2(10, 24)]), Color("B8860B"), 3.0)
	else:
		# Verre gris, sommet brisé et fêlure noire.
		draw_colored_polygon(PackedVector2Array([p + Vector2(-32, -6), p + Vector2(-20, -26), p + Vector2(-8, -8),
				p + Vector2(4, -34), p + Vector2(14, -12), p + Vector2(30, -20), p + Vector2(32, 8),
				p + Vector2(16, 30), p + Vector2(-16, 30), p + Vector2(-32, 10)]), Color("8B8C90"))
		draw_polyline(PackedVector2Array([p + Vector2(-4, -8), p + Vector2(8, 4), p + Vector2(-6, 14),
				p + Vector2(4, 28)]), Color("101830"), 4.0)
