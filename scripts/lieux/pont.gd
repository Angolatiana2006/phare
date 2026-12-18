extends Lieu
const FOND = preload("res://assets/images/backgrounds/pont.png")
const FOND_CASSE = preload("res://assets/images/backgrounds/pont_casse.png")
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
	# Le tablier est visiblement incomplet tant que le mini-jeu n'est pas réussi.
	draw_texture(FOND if repare else FOND_CASSE, Vector2.ZERO)
	if not repare:
		ecrire("Pont cassé", Vector2(640, 260), 22)
		ecrire("Matériaux", Vector2(325, 150), 18)
	else:
		ecrire("Village →", Vector2(1190, 280), 22)
	ecrire("← Carte", Vector2(60, 540), 20)
