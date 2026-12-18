extends Node2D
const FOND = preload("res://assets/images/backgrounds/carte.png")
const Art = preload("res://scripts/art.gd")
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
		var teinte: Color = COULEURS[situation]
		if nom_style == "hover":
			teinte = teinte.lightened(0.15)
		var style: StyleBox
		if nom_style == "focus":
			var cadre := StyleBoxFlat.new()
			cadre.draw_center = false
			cadre.set_corner_radius_all(18)
			cadre.set_border_width_all(5)
			cadre.border_color = Color.WHITE
			cadre.set_expand_margin_all(3)
			style = cadre
		else:
			style = Art.panneau(Art.UI_BOUTON_NEUTRE, 16.0, 10.0, teinte)
		bouton.add_theme_stylebox_override(nom_style, style)
	for nom_couleur in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_disabled_color"]:
		bouton.add_theme_color_override(nom_couleur, Color.WHITE)
	bouton.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.08, 0.9))
	bouton.add_theme_constant_override("outline_size", 6)
	bouton.add_theme_font_override("font", Art.POLICE_GRASSE)
	for signal_survol in [bouton.mouse_entered, bouton.focus_entered]:
		signal_survol.connect(func():
			bouton.pivot_offset = bouton.size / 2.0
			bouton.create_tween().tween_property(bouton, "scale", Vector2(1.08, 1.08), 0.15).set_trans(Tween.TRANS_BACK)
			AudioManager.jouer("ui", -12.0))
	for signal_sortie in [bouton.mouse_exited, bouton.focus_exited]:
		signal_sortie.connect(func():
			bouton.create_tween().tween_property(bouton, "scale", Vector2.ONE, 0.15))
	bouton.pressed.connect(func():
		if not Dialogue.actif:
			Transition.aller_vers(etape["scene"]))
	add_child(bouton)
	_boutons.append(bouton)


func _draw() -> void:
	draw_texture(FOND, Vector2.ZERO)
	var police := ThemeDB.fallback_font
	draw_string_outline(Art.POLICE_TITRE, Vector2(0, 62), "Carte de l'île", HORIZONTAL_ALIGNMENT_CENTER, 1280, 40, 8,
			Color(0.02, 0.03, 0.06, 0.7))
	draw_string(Art.POLICE_TITRE, Vector2(0, 62), "Carte de l'île", HORIZONTAL_ALIGNMENT_CENTER, 1280, 40, Color("#FFF2D8"))
	draw_string(police, Vector2(0, 660), "Choisis une étape pour continuer ton aventure.",
			HORIZONTAL_ALIGNMENT_CENTER, 1280, 22, Color("#F7EBD8"))
