extends Lieu
const FOND = preload("res://assets/images/backgrounds/phare.png")
const FOND_ALLUME = preload("res://assets/images/backgrounds/phare_allume.png")
const INTERIEUR = preload("res://assets/images/backgrounds/phare_interieur.png")
const FAISCEAU = preload("res://assets/images/effects/faisceau.png")
const LUEUR = preload("res://assets/images/effects/lueur.png")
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
	var t := Time.get_ticks_msec() / 1000.0
	if _dedans:
		draw_texture(INTERIEUR, Vector2.ZERO)
		var reflet := 0.8 + 0.2 * sin(t * 1.3)
		draw_texture_rect(LUEUR, Rect2(560, 100, 160, 160), false, Color(1.0, 0.84, 0.45, 0.22 * reflet))
		ecrire("Lampe du phare", Vector2(640, 120), 20)
		return
	var allume := GameState.a_drapeau("phare_allume")
	draw_texture(FOND_ALLUME if allume else FOND, Vector2.ZERO)
	if allume:
		# Faisceau qui balaie lentement la lande et la mer.
		var angle := PI + sin(t * 0.5) * 0.22
		draw_set_transform(Vector2(880, 88), angle, Vector2(1.05, 0.9))
		draw_texture(FAISCEAU, Vector2(0, -128), Color(1.0, 0.9, 0.62, 0.42))
		draw_set_transform(Vector2.ZERO)
		draw_texture_rect(LUEUR, Rect2(820, 28, 120, 120), false, Color(1.0, 0.9, 0.6, 0.6))
	ecrire("← Carte", Vector2(90, 590), 20)


## Rafraîchit l'affichage (faisceau et reflets animés) quand c'est utile. Aucune logique de jeu.
func _process(_delta: float) -> void:
	if _dedans or GameState.a_drapeau("phare_allume"):
		queue_redraw()
