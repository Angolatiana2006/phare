extends "res://scripts/dessin_mer.gd"
## Conclusion : le bateau de Jean et Yves rejoint le phare, puis écran de fin.

var bateau_position := Vector2(-90, 330)


func _ready() -> void:
	allume = true
	await get_tree().process_frame
	while Transition.occupe:
		await get_tree().process_frame
	var trajet := create_tween()
	trajet.tween_property(self, "bateau_position", Vector2(860, 320), 9.0)
	await get_tree().create_timer(1.0).timeout
	await Dialogue.jouer("fin_bateau")
	if trajet.is_running():
		await trajet.finished
	await Dialogue.jouer("fin_sauve")
	GameState.poser_drapeau("fin_jeu")
	_afficher_fin()


func _afficher_fin() -> void:
	var couche := CanvasLayer.new()
	add_child(couche)
	var boite := VBoxContainer.new()
	boite.add_theme_constant_override("separation", 30)
	couche.add_child(boite)
	boite.position = Vector2(240, 430)
	boite.custom_minimum_size = Vector2(800, 0)
	var titre := Label.new()
	titre.text = "FIN — PHARE DE KERLOUAN"
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre.add_theme_font_size_override("font_size", 56)
	titre.add_theme_font_override("font", preload("res://assets/fonts/CormorantGaramond-Bold.woff2"))
	titre.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.06, 0.85))
	titre.add_theme_constant_override("outline_size", 10)
	boite.add_child(titre)
	var bouton := Button.new()
	bouton.text = "Recommencer"
	bouton.custom_minimum_size = Vector2(300, 64)
	bouton.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	bouton.add_theme_font_size_override("font_size", 28)
	bouton.pressed.connect(func():
		GameState.reinitialiser()
		Transition.aller_vers("res://scenes/ouverture.tscn"))
	boite.add_child(bouton)
	await get_tree().create_timer(0.6).timeout
	bouton.grab_focus()


func _draw() -> void:
	super()
	bateau(bateau_position + Vector2(0, sin(temps * 1.5) * 4.0), Color("C0392B"), ["Jean", "Yves"])
	draw_string(ThemeDB.fallback_font, bateau_position + Vector2(-80, -84), "Jean et Yves",
			HORIZONTAL_ALIGNMENT_CENTER, 160, 18, Color.WHITE)
