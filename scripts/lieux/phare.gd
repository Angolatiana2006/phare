extends Lieu
## Scène finale : Robert devant le phare, la porte, puis la lampe à l'intérieur.

var _dedans := false
var _allume := false
var _murs_exterieurs: Array[StaticBody2D] = []


func _construire() -> void:
	_murs_exterieurs = [bloc(Rect2(0, 0, 230, 720)), bloc(Rect2(800, 60, 160, 400))]
	$Porte.active.connect(_ouvrir_porte)
	$Lampe.active.connect(_installer_ampoule)
	_activer($Lampe, false)


func _apres_arrivee() -> void:
	if not GameState.a_drapeau("cle_phare_obtenue"):
		await Dialogue.jouer("robert_rencontre")


func _ouvrir_porte() -> void:
	var manque: Array[String] = []
	for objet in ["Ampoule du phare", "Clé du phare"]:
		if not GameState.a_objet(objet):
			manque.append(objet)
	if not manque.is_empty():
		Dialogue.dire("", "La porte reste fermée. Il te manque : " + ", ".join(manque) + ".")
		return
	await Dialogue.jouer("porte_ouverte")
	_entrer()


func _entrer() -> void:
	_dedans = true
	for mur in _murs_exterieurs:
		mur.queue_free()
	_murs_exterieurs.clear()
	bloc(Rect2(0, 0, 340, 720))
	bloc(Rect2(940, 0, 340, 720))
	bloc(Rect2(340, 0, 600, 90))
	bloc(Rect2(600, 190, 80, 70))
	_activer($Robert, false)
	_activer($Porte, false)
	_activer($Lampe, true)
	$Joueur.position = Vector2(640, 440)
	_maj_hud()
	queue_redraw()


func _installer_ampoule() -> void:
	if _allume or not GameState.a_objet("Ampoule du phare") or not GameState.a_objet("Clé du phare"):
		return
	_allume = true
	await Dialogue.jouer("ampoule_posee")
	# Fondu blanc, puis le phare apparaît allumé vu de l'extérieur.
	var couche := CanvasLayer.new()
	couche.layer = 5
	add_child(couche)
	var eclair := ColorRect.new()
	eclair.color = Color("FFF6C2")
	eclair.modulate.a = 0.0
	couche.add_child(eclair)
	eclair.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var fondu := create_tween()
	fondu.tween_property(eclair, "modulate:a", 1.0, 0.8)
	await fondu.finished
	GameState.poser_drapeau("phare_allume")
	_dedans = false
	$Joueur.visible = false
	$Lampe.visible = false
	$Robert.visible = true
	_maj_hud()
	queue_redraw()
	var retour := create_tween()
	retour.tween_property(eclair, "modulate:a", 0.0, 1.0)
	await retour.finished
	await Dialogue.jouer("phare_allume")
	Transition.aller_vers("res://scenes/lieux/fin.tscn", 0.8)


func _activer(noeud: Area2D, actif: bool) -> void:
	noeud.visible = actif
	noeud.monitorable = actif


func _objectif() -> String:
	if GameState.a_drapeau("phare_allume"):
		return "Le phare est allumé !"
	if _dedans:
		return "Installe l'ampoule dans la lampe (E)."
	return "Ouvre la porte du phare avec la clé (E)."


func _draw() -> void:
	if _dedans:
		draw_rect(Rect2(0, 0, 1280, 720), Color("2A2B30"))
		draw_rect(Rect2(340, 90, 600, 630), Color("9A9CA3"))
		for i in 8:
			draw_rect(Rect2(360, 640 - i * 62, 90, 40), Color("77787E"))
		draw_circle(Vector2(640, 220), 70, Color("55575E"))
		draw_circle(Vector2(640, 220), 36, Color("33353C"))
		ecrire("Lampe du phare", Vector2(640, 120), 20)
		return
	var allume := GameState.a_drapeau("phare_allume")
	draw_rect(Rect2(0, 0, 1280, 720), Color("17264D") if allume else Color("5E6470"))
	draw_rect(Rect2(230, 440, 1050, 280), Color("8B8C90"))
	draw_rect(Rect2(0, 300, 230, 420), Color("123A63"))
	for p in [Vector2(300, 580), Vector2(420, 660), Vector2(1100, 560), Vector2(1200, 640), Vector2(250, 420)]:
		ellipse(p, Vector2(55, 34), Color("5C5E64"))
	if allume:
		draw_colored_polygon(PackedVector2Array([Vector2(830, 95), Vector2(0, 110), Vector2(0, 330)]), Color(1.0, 0.92, 0.45, 0.45))
		draw_circle(Vector2(880, 95), 110, Color(1.0, 0.92, 0.45, 0.4))
	draw_colored_polygon(PackedVector2Array([Vector2(800, 460), Vector2(835, 120), Vector2(925, 120),
			Vector2(960, 460)]), Color("F4F4F4") if allume else Color("C9CACD"))
	for y in [200, 310]:
		draw_rect(Rect2(826, y, 108, 40), Color("77787E"))
	draw_rect(Rect2(843, 72, 74, 48), Color("FFE45C") if allume else Color("33353C"))
	draw_colored_polygon(PackedVector2Array([Vector2(830, 72), Vector2(880, 34), Vector2(930, 72)]), Color("55575E"))
	draw_rect(Rect2(852, 386, 56, 74), Color("3E2817"))
