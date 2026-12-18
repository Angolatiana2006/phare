extends Lieu
const FOND = preload("res://assets/images/backgrounds/plage.png")
const LUEUR = preload("res://assets/images/effects/lueur.png")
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
	draw_texture(FOND, Vector2.ZERO)
	# Scintillements de lune sur l'eau et respiration de l'écume.
	var t := Time.get_ticks_msec() / 1000.0
	for i in 14:
		var y := 40.0 + i * 49.0
		var x := 30.0 + fposmod(t * 9.0 + i * 113.0, 190.0)
		var a := 0.5 + 0.5 * sin(t * 1.7 + i * 2.1)
		draw_texture_rect(LUEUR, Rect2(x - 14, y - 3, 28, 6), false, Color(0.75, 0.86, 1.0, 0.35 * a))
	var ressac := 0.5 + 0.5 * sin(t * 0.9)
	draw_texture_rect(LUEUR, Rect2(200, -40, 70, 800), false, Color(0.85, 0.92, 1.0, 0.10 * ressac))
	ecrire("Bateau échoué", Vector2(360, 545), 18)
	ecrire("Pont →", Vector2(1210, 240), 24)


## Rafraîchit l'affichage à chaque image (lumières et reflets animés). Aucune logique de jeu.
func _process(_delta: float) -> void:
	queue_redraw()
