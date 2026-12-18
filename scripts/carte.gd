extends Node2D
## Carte de progression : quatre étapes reliées, débloquées par les drapeaux.

## drapeau_requis ouvre l'étape, drapeau_fini la marque terminée.
const ETAPES := [
	{"nom": "1. Le pont", "scene": "res://scenes/lieux/pont.tscn", "position": Vector2(230, 430),
		"drapeau_requis": "", "drapeau_fini": "pont_repare", "visite": "vu_pont"},
	{"nom": "2. Le village", "scene": "res://scenes/lieux/village.tscn", "position": Vector2(490, 250),
		"drapeau_requis": "pont_repare", "drapeau_fini": "ampoule_obtenue", "visite": "vu_village"},
	{"nom": "3. La forêt", "scene": "res://scenes/lieux/foret.tscn", "position": Vector2(790, 400),
		"drapeau_requis": "ampoule_obtenue", "drapeau_fini": "runner_termine", "visite": "vu_foret"},
	{"nom": "4. Le phare", "scene": "res://scenes/lieux/phare.tscn", "position": Vector2(1050, 210),
		"drapeau_requis": "runner_termine", "drapeau_fini": "phare_allume", "visite": "vu_phare"},
]
const COULEURS := {"verrouillée": Color("8C8279"), "disponible": Color("F4B942"),
		"en cours": Color("2A527A"), "terminée": Color("5CB85C")}

var _boutons: Array[Button] = []


func _ready() -> void:
	for etape in ETAPES:
		_creer_bouton(etape)
	await get_tree().process_frame
	while Transition.occupe:
		await get_tree().process_frame
	if not GameState.a_drapeau("vu_carte"):
		GameState.poser_drapeau("vu_carte")
		await Dialogue.jouer("carte_intro")
	# La première étape jouable reçoit le focus (flèches + Entrée).
	for i in ETAPES.size():
		if not _boutons[i].disabled and etat(ETAPES[i]) != "terminée":
			_boutons[i].grab_focus()
			return


## « verrouillée », « disponible », « en cours » ou « terminée ».
func etat(etape: Dictionary) -> String:
	if GameState.a_drapeau(etape["drapeau_fini"]):
		return "terminée"
	if etape["drapeau_requis"] != "" and not GameState.a_drapeau(etape["drapeau_requis"]):
		return "verrouillée"
	return "en cours" if GameState.a_drapeau(etape["visite"]) else "disponible"


func _creer_bouton(etape: Dictionary) -> void:
	var situation := etat(etape)
	var bouton := Button.new()
	bouton.text = "%s\n%s" % [etape["nom"], situation.to_upper()]
	bouton.size = Vector2(200, 90)
	bouton.position = etape["position"] - bouton.size / 2.0
	bouton.disabled = situation == "verrouillée"
	bouton.add_theme_font_size_override("font_size", 22)
	for nom_style in ["normal", "hover", "pressed", "disabled", "focus"]:
		var style := StyleBoxFlat.new()
		style.bg_color = COULEURS[situation]
		if nom_style == "hover":
			style.bg_color = style.bg_color.lightened(0.15)
		style.set_corner_radius_all(18)
		style.set_border_width_all(6 if nom_style == "focus" else 2)
		style.border_color = Color.WHITE
		style.draw_center = nom_style != "focus"
		bouton.add_theme_stylebox_override(nom_style, style)
	bouton.pressed.connect(func():
		if not Dialogue.actif:
			Transition.aller_vers(etape["scene"]))
	add_child(bouton)
	_boutons.append(bouton)


func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color("123A63"))
	draw_colored_polygon(PackedVector2Array([Vector2(90, 420), Vector2(220, 220), Vector2(520, 120),
			Vector2(820, 190), Vector2(1100, 90), Vector2(1230, 260), Vector2(1100, 500),
			Vector2(760, 600), Vector2(330, 620), Vector2(140, 540)]), Color("B9A878"))
	for i in ETAPES.size() - 1:
		var ouvert := GameState.a_drapeau(ETAPES[i]["drapeau_fini"])
		draw_dashed_line(ETAPES[i]["position"], ETAPES[i + 1]["position"],
				Color.WHITE if ouvert else Color("6B5F45"), 8.0, 22.0)
	var police := ThemeDB.fallback_font
	draw_string(police, Vector2(0, 60), "Carte de l'île", HORIZONTAL_ALIGNMENT_CENTER, 1280, 36, Color.WHITE)
	draw_string(police, Vector2(0, 660), "Clique sur une étape, ou choisis avec les flèches puis Entrée.",
			HORIZONTAL_ALIGNMENT_CENTER, 1280, 22, Color.WHITE)
	var x := 300.0
	for nom in COULEURS:
		draw_rect(Rect2(x, 682, 20, 20), COULEURS[nom])
		draw_string(police, Vector2(x + 28, 699), nom, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)
		x += 180.0
