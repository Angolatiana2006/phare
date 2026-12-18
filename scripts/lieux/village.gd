extends Lieu
## Étape 2 : le village côtier. Margueritte, sa maison et le tri des ampoules.

const MINIJEU := "res://scenes/minijeux/minijeu_tri_ampoules.tscn"
const MAISONS := [Rect2(130, 130, 200, 150), Rect2(520, 120, 200, 150), Rect2(980, 100, 240, 170)]
const DEVANT_MAISON := Vector2(990, 330)


func _construire() -> void:
	for maison in MAISONS:
		bloc(maison)
	bloc(Rect2(615, 500, 50, 40))
	$PorteMargueritte.active.connect(_frapper)
	if GameState.a_drapeau("margueritte_parlee"):
		$Margueritte.position = DEVANT_MAISON
	GameState.drapeau_pose.connect(func(nom: String):
		if nom == "margueritte_parlee":
			create_tween().tween_property($Margueritte, "position", DEVANT_MAISON, 1.8))
	zone(Rect2(0, 600, 100, 100), func():
		if not Dialogue.actif:
			Transition.aller_vers("res://scenes/carte.tscn"))


func _apres_arrivee() -> void:
	if GameState.a_drapeau("ampoules_triees") and not GameState.a_drapeau("ampoule_obtenue"):
		await Dialogue.jouer("margueritte_merci")
		Transition.aller_vers("res://scenes/carte.tscn")


func _frapper() -> void:
	if GameState.a_drapeau("ampoules_triees"):
		Dialogue.dire("", "Les ampoules sont déjà triées.")
	elif not GameState.a_drapeau("margueritte_parlee"):
		Dialogue.dire("", "La porte de Margueritte. Parle-lui d'abord.")
	else:
		lancer_minijeu(MINIJEU, "tri_ampoules", "", "DevantMaison")


func _objectif() -> String:
	if GameState.a_drapeau("ampoule_obtenue"):
		return "Reviens à la carte : direction la forêt."
	if GameState.a_drapeau("margueritte_parlee"):
		return "Rejoins la porte de la maison de Margueritte (E)."
	return "Parle à Margueritte, en violet (E)."


func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color("A98F6B"))
	draw_rect(Rect2(0, 360, 1280, 100), Color("C9B48C"))
	draw_rect(Rect2(1070, 270, 80, 90), Color("C9B48C"))
	for i in MAISONS.size():
		var m: Rect2 = MAISONS[i]
		draw_rect(m, Color("8A5A33"))
		draw_colored_polygon(PackedVector2Array([m.position + Vector2(-15, 45), m.position + Vector2(m.size.x / 2.0, -30),
				m.position + Vector2(m.size.x + 15, 45)]), Color("6E2F22"))
		draw_rect(Rect2(m.position.x + m.size.x / 2.0 - 24, m.end.y - 66, 48, 66), Color("3E2817"))
		for x in [24.0, m.size.x - 64.0]:
			draw_rect(Rect2(m.position + Vector2(x, 70), Vector2(40, 36)), Color("F5D76E"))
	ecrire("Maison de Margueritte", Vector2(1100, 62), 18)
	# Feu de camp.
	draw_line(Vector2(615, 535), Vector2(665, 505), Color("4A2E1A"), 10.0)
	draw_line(Vector2(615, 505), Vector2(665, 535), Color("4A2E1A"), 10.0)
	draw_colored_polygon(PackedVector2Array([Vector2(620, 522), Vector2(640, 472), Vector2(660, 522)]), Color("E4572E"))
	draw_colored_polygon(PackedVector2Array([Vector2(630, 522), Vector2(640, 495), Vector2(650, 522)]), Color("F5B700"))
	# Décor : tonneaux, filets, buissons.
	for p in [Vector2(380, 280), Vector2(410, 265), Vector2(850, 610)]:
		draw_circle(p, 20, Color("6B4A2B"))
	for i in 5:
		draw_line(Vector2(180 + i * 22, 570), Vector2(180 + i * 22, 650), Color("6B6450"), 2.0)
		draw_line(Vector2(180, 570 + i * 20), Vector2(268, 570 + i * 20), Color("6B6450"), 2.0)
	for p in [Vector2(80, 300), Vector2(790, 290), Vector2(1200, 600), Vector2(450, 660)]:
		draw_circle(p, 30, Color("4F6B3A"))
	ecrire("← Carte", Vector2(60, 590), 20)
