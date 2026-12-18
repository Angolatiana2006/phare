extends "res://scripts/dessin_mer.gd"
## Scène 0 : la nuit de tempête.


func _ready() -> void:
	tempete = true
	await get_tree().create_timer(1.2).timeout
	while Transition.occupe:
		await get_tree().process_frame
	await Dialogue.jouer("ouverture")
	Transition.aller_vers("res://scenes/lieux/bord_de_mer.tscn", 0.6)


func _draw() -> void:
	super()
	bateau(Vector2(360, 420 + sin(temps * 2.2) * 12.0), Color("8A5A33"), [Color("76B729")])
	var police := ThemeDB.fallback_font
	draw_string(police, Vector2(0, 110), "PHARE DE KERLOUAN", HORIZONTAL_ALIGNMENT_CENTER, 960, 52, Color.WHITE)
