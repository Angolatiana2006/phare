extends Lieu
const FOND = preload("res://assets/images/backgrounds/village.png")
const LUEUR = preload("res://assets/images/effects/lueur.png")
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
	draw_texture(FOND, Vector2.ZERO)
	# Légères lueurs animées des lanternes et du feu de camp, sans assombrir le décor.
	var t := Time.get_ticks_msec() / 1000.0
	var pulse := 0.92 + 0.08 * sin(t * 1.7)
	for p in [Vector2(925, 490), Vector2(1010, 500), Vector2(1140, 520)]:
		var r := 46.0 * pulse
		draw_texture_rect(LUEUR, Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), false, Color(1.0, 0.78, 0.40, 0.22))
	var flamme := 0.8 + 0.12 * sin(t * 9.0) + 0.08 * sin(t * 23.0)
	draw_texture_rect(LUEUR, Rect2(Vector2(720, 612) - Vector2(90, 90) * flamme, Vector2(180, 180) * flamme), false,
			Color(1.0, 0.62, 0.25, 0.30))
	ecrire("Maison de Margueritte", Vector2(1100, 62), 18)


## Rafraîchit l'affichage à chaque image (lumières et reflets animés). Aucune logique de jeu.
func _process(_delta: float) -> void:
	queue_redraw()
