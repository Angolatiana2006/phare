extends Lieu
## Scène 1 : la plage après le naufrage. Le chemin mène à la carte.

const ROCHERS := [Vector2(430, 170), Vector2(560, 600), Vector2(820, 130), Vector2(300, 250), Vector2(960, 540)]


func _construire() -> void:
	bloc(Rect2(0, 0, 250, 720))
	for r in ROCHERS:
		bloc(Rect2(r - Vector2(36, 26), Vector2(72, 52)))
	bloc(Rect2(285, 440, 150, 60))
	zone(Rect2(1190, 250, 90, 130), func():
		if not Dialogue.actif:
			Transition.aller_vers("res://scenes/carte.tscn"))


func _objectif() -> String:
	return "Suis le chemin vers l'est, jusqu'au pont."


func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color("E3CF9B"))
	draw_rect(Rect2(940, 0, 340, 720), Color("8E9A62"))
	draw_rect(Rect2(0, 0, 250, 720), Color("123A63"))
	for y in range(30, 720, 60):
		draw_arc(Vector2(130, y), 34, 0.3, PI - 0.3, 12, Color("3F7FB5"), 4.0)
		draw_circle(Vector2(254, y + 20), 14, Color("BFD8E6"))
	draw_polyline(PackedVector2Array([Vector2(470, 400), Vector2(800, 350), Vector2(1280, 315)]), Color("B39264"), 70.0)
	# Bateau brisé en deux.
	draw_colored_polygon(PackedVector2Array([Vector2(280, 450), Vector2(360, 440), Vector2(345, 500), Vector2(300, 495)]), Color("8A5A33"))
	draw_colored_polygon(PackedVector2Array([Vector2(378, 455), Vector2(450, 430), Vector2(430, 495), Vector2(385, 500)]), Color("7A4C2A"))
	draw_line(Vector2(330, 450), Vector2(420, 560), Color("D9C9A3"), 7.0)
	for r in ROCHERS:
		ellipse(r, Vector2(42, 30), Color("77787E"))
	ecrire("Bateau échoué", Vector2(360, 535), 18)
	ecrire("Pont →", Vector2(1210, 240), 24)
