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
const FOND = preload("res://assets/images/environments/atelier_ampoules.png")
const AMPOULE_BONNE = preload("res://assets/images/objects/ampoule_bonne.png")
const AMPOULE_CASSEE = preload("res://assets/images/objects/ampoule_cassee.png")
const LUEUR = preload("res://assets/images/effects/lueur.png")

var _bonnes := 0
var _erreurs := 0
var _ecoule := 0.0
var _attente := 0.0
## Chaque ampoule : { "position", "bonne", "age" }
var _ampoules: Array = []
# --- État purement visuel (game feel)
var _bump_panier := -10.0
var _bump_poubelle := -10.0
var _barre := 0.0
var _dernier_tic := -1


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
				AudioManager.jouer("lamp")
				AudioManager.jouer("pop")
				_bump_panier = Time.get_ticks_msec() / 1000.0
				Effets.particules("etincelles", event.position)
				Effets.particules("scintillements", event.position)
				Effets.texte_flottant(event.position + Vector2(0, -40), "+1")
				_bonnes += 1
				if _bonnes >= OBJECTIF:
					terminer(true, _bonnes)
			else:
				AudioManager.jouer("error")
				AudioManager.jouer("verre_casse")
				_bump_poubelle = Time.get_ticks_msec() / 1000.0
				Effets.particules("verre", event.position)
				Effets.secousse(0.5)
				Effets.douleur(0.5)
				Effets.texte_flottant(event.position + Vector2(0, -40), "Cassée !", Color("FF8A7A"))
				_erreurs += 1
				if _erreurs >= ERREURS_MAX:
					terminer(false, _bonnes, "3 ampoules abîmées ramassées.")
			return


func _draw() -> void:
	# Atelier de réparation chaleureux : étagères et établi sont peints dans le fond.
	draw_texture(FOND, Vector2.ZERO)
	ecrire("ATELIER ÉLECTRIQUE  •  CHOISIS LES AMPOULES INTACTES", Vector2(640, 42), 27)
	var reste := DUREE - _ecoule
	if en_jeu and reste <= 5.0:
		if ceili(reste) != _dernier_tic:
			_dernier_tic = ceili(reste)
			AudioManager.jouer("chrono")
		var k := 1.0 + 0.25 * absf(sin(reste * PI))
		draw_set_transform(Vector2(165, 120), 0.0, Vector2(k, k))
		ecrire("Temps : %d s" % ceili(reste), Vector2.ZERO, 25, Color("FF6B5A"))
		draw_set_transform(Vector2.ZERO)
	else:
		ecrire("Temps : %d s" % ceili(reste), Vector2(165, 120), 25)
	ecrire("Ampoules : %d / %d" % [_bonnes, OBJECTIF], Vector2(640, 120), 27)
	ecrire("Erreurs : %d / %d" % [_erreurs, ERREURS_MAX], Vector2(1090, 120), 25, Color("FFD0B8"))
	_barre = lerpf(_barre, float(_bonnes) / OBJECTIF, 0.15)
	barre(Rect2(340, 145, 600, 22), _barre, Color("F4C64E"))
	ecrire("CLIQUE SUR LES AMPOULES JAUNES ET ENTIÈRES !", Vector2(640, 195), 25, Color("FFF0C5"))
	ecrire("Évite les ampoules cassées", Vector2(640, 230), 21, Color("F6D8B5"))
	for ampoule in _ampoules:
		_dessiner_ampoule(ampoule["position"], ampoule["bonne"], ampoule["age"])
	var t := Time.get_ticks_msec() / 1000.0
	var kp := 1.0 + 0.5 * clampf(1.0 - (t - _bump_panier) / 0.35, 0.0, 1.0)
	var kb := 1.0 + 0.5 * clampf(1.0 - (t - _bump_poubelle) / 0.35, 0.0, 1.0)
	ecrire("PANIER : %d" % _bonnes, Vector2(270, 690), int(22 * kp), Color("FFE08A") if kp > 1.0 else Color.WHITE)
	ecrire("POUBELLE : %d" % _erreurs, Vector2(1000, 690), int(22 * kb), Color("FF8A7A") if kb > 1.0 else Color.WHITE)
	if _ecoule > DEBUT_ACCELERATION:
		ecrire("ÇA S'ACCÉLÈRE !", Vector2(640, 485), 23, Color("FFE45C"))


func _dessiner_ampoule(p: Vector2, bonne: bool, age := 1.0) -> void:
	# Le centre du verre de l'image est en (56, 52). Apparition avec rebond, fondu avant de disparaître.
	var e := 1.0
	if age < 0.25:
		e = ease(age / 0.25, 0.4) * 1.15
	elif age < 0.4:
		e = lerpf(1.15, 1.0, (age - 0.25) / 0.15)
	var fin := clampf((DUREE_DE_VIE - age) / 0.45, 0.0, 1.0)
	draw_set_transform(p, sin(age * 12.0) * 0.06 * (1.0 - fin), Vector2(e, e))
	p = Vector2.ZERO
	draw_texture_rect(LUEUR, Rect2(p.x - 50, p.y + 34, 100, 30), false, Color(0, 0, 0, 0.45))
	if bonne:
		var t := Time.get_ticks_msec() / 1000.0
		draw_texture_rect(LUEUR, Rect2(p - Vector2(70, 70), Vector2(140, 140)), false,
				Color(1.0, 0.85, 0.35, (0.35 + 0.08 * sin(t * 6.0)) * fin))
		draw_texture(AMPOULE_BONNE, p - Vector2(56, 52), Color(1, 1, 1, fin))
	else:
		draw_texture(AMPOULE_CASSEE, p - Vector2(56, 52), Color(1, 1, 1, fin))
	draw_set_transform(Vector2.ZERO)
