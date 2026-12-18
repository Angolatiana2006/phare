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
	bateau(Vector2(360, 420 + sin(temps * 2.2) * 12.0), Color("8A5A33"), ["Corentin"])
	var police := Art.POLICE_TITRE
	draw_string_outline(police, Vector2(0, 110), "PHARE DE KERLOUAN", HORIZONTAL_ALIGNMENT_CENTER, 960, 56, 10,
			Color(0.02, 0.03, 0.06, 0.8))
	draw_string(police, Vector2(0, 110), "PHARE DE KERLOUAN", HORIZONTAL_ALIGNMENT_CENTER, 960, 56, Color("F3E9D2"))
