extends Minijeu
## Minijeu 1 : trier les matériaux. 10 bons classements en 30 s, aucune erreur.

const OBJECTIF := 10
const DUREE := 30.0
## [nom, forme, est un bon matériau]
const TYPES := [["Planche", "planche", true], ["Clous", "clous", true], ["Corde", "corde", true],
		["Feuille", "feuille", false], ["Pierre", "pierre", false], ["Branche pourrie", "branche", false]]
const PANIER_BON := Rect2(90, 440, 360, 200)
const FOND = preload("res://assets/images/environments/atelier_pont.png")
const LUEUR = preload("res://assets/images/effects/lueur.png")
const OBJETS := {
	"planche": preload("res://assets/images/objects/planche.png"),
	"clous": preload("res://assets/images/objects/clous.png"),
	"corde": preload("res://assets/images/objects/corde.png"),
	"feuille": preload("res://assets/images/objects/feuille.png"),
	"pierre": preload("res://assets/images/objects/pierre.png"),
	"branche": preload("res://assets/images/objects/branche.png"),
}
const PANIER_MAUVAIS := Rect2(830, 440, 360, 200)

var _score := 0
var _temps := DUREE
## Objet courant (indice 0) suivi des objets à venir.
var _file: Array = []
var _sac: Array = []
# --- État purement visuel (game feel)
var _vols: Array = []            # objets qui volent vers une caisse
var _eclat_caisse := [-10.0, -10.0]
var _apparition := 0.0
var _barre := 0.0
var _erreur_t := -10.0
var _dernier_tic := -1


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
		AudioManager.jouer("error")
		_retour_erreur(panier_des_bons)
		var bonne := "bon" if objet[2] else "mauvais"
		terminer(false, _score, "Erreur : « %s » est un %s matériau." % [objet[0], bonne])
		return
	AudioManager.jouer("correct")
	_retour_succes(objet, panier_des_bons)
	_score += 1
	_file.pop_front()
	_file.append(_tirer())
	if _score >= OBJECTIF:
		terminer(true, _score)


func _maintenant() -> float:
	return Time.get_ticks_msec() / 1000.0


func _retour_succes(objet: Array, gauche: bool) -> void:
	var cible := Vector2(302, 560) if gauche else Vector2(977, 560)
	_vols.append({"forme": objet[1], "cible": cible, "t": _maintenant()})
	_eclat_caisse[0 if gauche else 1] = _maintenant() + 0.32
	_apparition = _maintenant()
	get_tree().create_timer(0.32).timeout.connect(func():
		Effets.particules("bois", cible + Vector2(0, -60))
		Effets.particules("etincelles", cible + Vector2(0, -60), 14)
		Effets.texte_flottant(cible + Vector2(0, -90), "+1"))
	Effets.secousse(0.12)


func _retour_erreur(gauche: bool) -> void:
	_erreur_t = _maintenant()
	var cible := Vector2(302, 560) if gauche else Vector2(977, 560)
	Effets.particules("debris", cible + Vector2(0, -60))
	Effets.texte_flottant(Vector2(640, 300), "Mauvaise caisse !", Color("FF8A7A"), 38)


func _draw() -> void:
	# Atelier éclairé à la lanterne : caisses et établi sont peints dans le fond.
	draw_texture(FOND, Vector2.ZERO)
	ecrire("ATELIER DU PHARE  •  TRI DES MATÉRIAUX", Vector2(640, 42), 30)
	_dessiner_chrono(Vector2(175, 125))
	ecrire("Bien classés : %d / %d" % [_score, OBJECTIF], Vector2(1080, 125), 26, Color("F0E5D0"))
	var t := Time.get_ticks_msec() / 1000.0
	_barre = lerpf(_barre, float(_score) / OBJECTIF, 0.15)
	barre(Rect2(340, 150, 600, 22), _barre, Color("68A85A"))
	# Éclat des caisses quand un objet y tombe.
	for i in 2:
		var e := clampf(1.0 - (t - _eclat_caisse[i]) / 0.45, 0.0, 1.0)
		if e > 0.0 and t >= _eclat_caisse[i]:
			draw_texture_rect(LUEUR, Rect2(Vector2(65 + i * 675, 420), Vector2(475, 280)), false,
					Color(0.6, 1.0, 0.6, 0.5 * e) if i == 0 else Color(1.0, 0.6, 0.5, 0.5 * e))
	draw_texture_rect(LUEUR, Rect2(470, 190, 340, 260), false, Color(1.0, 0.75, 0.4, 0.22 + 0.03 * sin(t * 3.0)))
	ecrire("OBJET À TRIER", Vector2(640, 225), 22, Color("D7B982"))
	var pop := clampf((t - _apparition) / 0.3, 0.0, 1.0)
	var tremble := Vector2(sin(t * 90.0) * 10.0, 0) * clampf(1.0 - (t - _erreur_t) / 0.5, 0.0, 1.0)
	_dessiner_objet(_file[0][1], Vector2(640, 320 + sin(t * 2.0) * 3.0) + tremble, 0.9 * ease(pop, -2.2) if pop < 1.0 else 0.9)
	# Objets en vol vers leur caisse (arc + rotation + rétrécissement).
	for v in _vols.duplicate():
		var k: float = (t - v["t"]) / 0.32
		if k >= 1.0:
			_vols.erase(v)
			continue
		var p: Vector2 = Vector2(640, 320).lerp(v["cible"] + Vector2(0, -60), k) + Vector2(0, -160.0 * sin(k * PI))
		draw_set_transform(p, k * TAU * 0.6, Vector2.ONE * lerpf(0.9, 0.45, k))
		var tex: Texture2D = OBJETS[v["forme"]]
		draw_texture(tex, -tex.get_size() / 2.0)
		draw_set_transform(Vector2.ZERO)
	ecrire(_file[0][0], Vector2(640, 415), 27, Color("F0E5D0"))
	ecrire("BOIS • CLOUS • CORDES", Vector2(302, 540), 25)
	ecrire("←  GAUCHE  /  TOUCHE Q", Vector2(302, 600), 22)
	ecrire("FEUILLES • PIERRES", Vector2(977, 540), 25)
	ecrire("BRANCHES POURRIES", Vector2(977, 570), 22)
	ecrire("DROITE  /  TOUCHE D  →", Vector2(977, 615), 22)
	ecrire("Choisis la bonne caisse pour réparer le pont !", Vector2(640, 690), 22, Color("D7B982"))


## Chrono : passe au rouge et pulse dans les 5 dernières secondes, avec un tic par seconde.
func _dessiner_chrono(pos: Vector2) -> void:
	var reste := ceili(_temps)
	if en_jeu and _temps <= 5.0:
		if reste != _dernier_tic:
			_dernier_tic = reste
			AudioManager.jouer("chrono")
		var k := 1.0 + 0.25 * absf(sin(_temps * PI))
		draw_set_transform(pos, 0.0, Vector2(k, k))
		ecrire("Temps : %d s" % reste, Vector2.ZERO, 26, Color("FF6B5A"))
		draw_set_transform(Vector2.ZERO)
	else:
		ecrire("Temps : %d s" % reste, pos, 26, Color("F0E5D0"))


func _dessiner_objet(forme: String, c: Vector2, e: float) -> void:
	var tex: Texture2D = OBJETS[forme]
	var taille := tex.get_size() * e * 1.45
	draw_texture_rect(tex, Rect2(c - taille / 2.0 + Vector2(-6, 8), taille), false, Color(0, 0, 0, 0.35))
	draw_texture_rect(tex, Rect2(c - taille / 2.0, taille), false)
