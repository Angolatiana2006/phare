extends Lieu
## Étape 3 : la forêt. Chemins étroits, ronces dangereuses, puis le runner.

const MINIJEU := "res://scenes/minijeux/minijeu_runner.tscn"
const PHARE := "res://scenes/lieux/phare.tscn"
## Massifs d'arbres infranchissables (les vides forment le chemin).
const MASSIFS := [Rect2(0, 0, 430, 560), Rect2(430, 0, 680, 140), Rect2(560, 270, 230, 450),
		Rect2(790, 540, 490, 180), Rect2(920, 140, 190, 280), Rect2(1240, 0, 40, 540),
		Rect2(1110, 0, 130, 80), Rect2(0, 690, 560, 30), Rect2(0, 560, 30, 130)]
const RONCES := [Rect2(505, 380, 55, 60), Rect2(660, 140, 60, 50), Rect2(980, 490, 60, 50)]


func _construire() -> void:
	for massif in MASSIFS:
		bloc(massif)
	for ronce in RONCES:
		zone(ronce, _piquer)
	zone(Rect2(30, 580, 60, 100), func():
		if not Dialogue.actif:
			Transition.aller_vers("res://scenes/carte.tscn"))
	zone(Rect2(1110, 80, 130, 90), _bout_du_chemin)


func _piquer() -> void:
	$Joueur.position = $Depart.position
	Dialogue.dire("Corentin", "Aïe, des ronces ! Je dois faire attention.")


func _bout_du_chemin() -> void:
	if GameState.a_drapeau("runner_termine"):
		Transition.aller_vers(PHARE)
	else:
		lancer_minijeu(MINIJEU, "runner", PHARE)


func _objectif() -> String:
	return "Suis le chemin jusqu'au fond de la forêt, sans toucher les ronces (en rouge)."


func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color("3B4A2C"))
	var alea := RandomNumberGenerator.new()
	alea.seed = 7
	# Racines et branches au sol (sans collision).
	for i in 45:
		var p := Vector2(alea.randf_range(0, 1280), alea.randf_range(0, 720))
		draw_line(p, p + Vector2(alea.randf_range(-28, 28), alea.randf_range(-12, 12)), Color("5C4326"), 4.0)
	for massif: Rect2 in MASSIFS:
		draw_rect(massif, Color("16261A"))
		var y := massif.position.y + 26.0
		while y < massif.end.y - 10.0:
			var x := massif.position.x + 26.0
			while x < massif.end.x - 10.0:
				var p := Vector2(x, y) + Vector2(alea.randf_range(-7, 7), alea.randf_range(-7, 7))
				draw_circle(p, 24, Color("1F3D24").lightened(alea.randf_range(0.0, 0.12)))
				draw_circle(p, 5, Color("4A3220"))
				x += 52.0
			y += 52.0
	for ronce: Rect2 in RONCES:
		draw_rect(ronce, Color("7A2320"))
		for i in 3:
			var base := ronce.position + Vector2(6 + i * ronce.size.x / 3.0, ronce.size.y - 8)
			draw_colored_polygon(PackedVector2Array([base, base + Vector2(7, -30), base + Vector2(14, 0)]), Color("D6604D"))
	for p in [Vector2(470, 160), Vector2(900, 440), Vector2(250, 580)]:
		ellipse(p, Vector2(18, 12), Color("77787E"))
	draw_rect(Rect2(1140, 80, 70, 40), Color("F5D76E"))
	ecrire("Vers le phare", Vector2(1175, 190), 18)
	ecrire("← Carte", Vector2(90, 545), 20)
