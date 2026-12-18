extends Lieu
## Étape 1 : la rivière et le pont cassé. La zone devant le pont lance le tri.

const MINIJEU := "res://scenes/minijeux/minijeu_tri_materiaux.tscn"


func _construire() -> void:
	bloc(Rect2(540, 0, 200, 300))
	bloc(Rect2(540, 420, 200, 300))
	if GameState.a_drapeau("pont_repare"):
		zone(Rect2(1190, 300, 90, 120), func():
			if not Dialogue.actif:
				Transition.aller_vers("res://scenes/lieux/village.tscn"))
	else:
		bloc(Rect2(540, 300, 200, 120))
		zone(Rect2(440, 300, 90, 120), func(): lancer_minijeu(MINIJEU, "tri_materiaux"))
	zone(Rect2(0, 560, 100, 110), func():
		if not Dialogue.actif:
			Transition.aller_vers("res://scenes/carte.tscn"))


func _apres_arrivee() -> void:
	if GameState.a_drapeau("pont_repare") and not GameState.a_drapeau("pont_annonce"):
		await Dialogue.jouer("pont_repare")
		Transition.aller_vers("res://scenes/carte.tscn")


func _objectif() -> String:
	if GameState.a_drapeau("pont_repare"):
		return "Le pont est réparé. Traverse-le ou reviens à la carte."
	return "Approche-toi du pont cassé pour le réparer."


func _draw() -> void:
	var repare := GameState.a_drapeau("pont_repare")
	draw_rect(Rect2(0, 0, 1280, 720), Color("E3CF9B"))
	draw_rect(Rect2(740, 0, 540, 720), Color("8E9A62"))
	draw_rect(Rect2(540, 0, 200, 720), Color("123A63"))
	for y in range(30, 720, 70):
		draw_arc(Vector2(640, y), 50, 0.4, PI - 0.4, 12, Color("3F7FB5"), 4.0)
	# Poteaux et planches (deux de chaque côté tant que le pont est cassé).
	for x in [530, 750]:
		for y in [296, 424]:
			draw_circle(Vector2(x, y), 12, Color("5A3B22"))
	for i in 8:
		var planche := Rect2(542 + i * 25, 305, 21, 110)
		if repare or i < 2 or i > 5:
			draw_rect(planche, Color("A9743F"))
		else:
			draw_rect(planche, Color(1, 1, 1, 0.45), false, 2.0)
	if not repare:
		ecrire("Pont cassé", Vector2(640, 280), 22)
		# Matériaux à proximité : planches, clous, cordes.
		for i in 3:
			draw_rect(Rect2(260, 170 + i * 26, 130, 18), Color("A9743F"))
			draw_line(Vector2(330 + i * 18, 530), Vector2(330 + i * 18, 565), Color("55575E"), 6.0)
		draw_arc(Vector2(230, 500), 30, 0, TAU, 24, Color("8B6B2E"), 8.0)
		ecrire("Matériaux", Vector2(325, 150), 18)
	else:
		ecrire("Village →", Vector2(1190, 280), 22)
	ecrire("← Carte", Vector2(60, 540), 20)
